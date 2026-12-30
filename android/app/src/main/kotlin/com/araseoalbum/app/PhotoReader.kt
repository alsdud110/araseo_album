package com.araseoalbum.app

import android.Manifest.permission.ACCESS_MEDIA_LOCATION
import android.Manifest.permission.READ_EXTERNAL_STORAGE
import android.Manifest.permission.READ_MEDIA_IMAGES
import android.Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED
import android.content.ContentResolver
import android.content.ContentUris
import android.content.Context
import android.content.pm.PackageManager.PERMISSION_GRANTED
import android.database.Cursor
import android.graphics.Bitmap
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.MediaStore
import android.provider.MediaStore.MediaColumns as M
import android.util.Size
import java.io.ByteArrayOutputStream
import java.security.MessageDigest
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.Callable
import java.util.concurrent.Executors

/** MediaStore 읽기 전용. 쓰기와 삭제는 하지 않는다. DB도 상태도 갖지 않는다. */
class PhotoReader(private val ctx: Context) {
    /** 사진 파일을 동시에 여는 수. 보급형 기기를 고려해 작게 둔다. */
    private val files = Executors.newFixedThreadPool(2)
    fun close() = files.shutdown()

    private fun has(p: String) = ctx.checkSelfPermission(p) == PERMISSION_GRANTED
    fun access() = mapOf("location" to has(ACCESS_MEDIA_LOCATION), "scope" to when {
        Build.VERSION.SDK_INT < 33 -> if (has(READ_EXTERNAL_STORAGE)) "full" else "none"
        has(READ_MEDIA_IMAGES) -> "full"
        Build.VERSION.SDK_INT >= 34 && has(READ_MEDIA_VISUAL_USER_SELECTED) -> "partial"
        else -> "none"
    })
    fun permissions(): Array<String> = when {
        Build.VERSION.SDK_INT >= 34 -> arrayOf(READ_MEDIA_IMAGES, READ_MEDIA_VISUAL_USER_SELECTED, ACCESS_MEDIA_LOCATION)
        Build.VERSION.SDK_INT == 33 -> arrayOf(READ_MEDIA_IMAGES, ACCESS_MEDIA_LOCATION)
        else -> arrayOf(READ_EXTERNAL_STORAGE, ACCESS_MEDIA_LOCATION)
    }
    fun overheated() = ctx.getSystemService(PowerManager::class.java).currentThermalStatus >= PowerManager.THERMAL_STATUS_SEVERE

    fun volumes() = MediaStore.getExternalVolumeNames(ctx).map { mapOf("name" to it, "version" to MediaStore.getVersion(ctx, it), "generation" to MediaStore.getGeneration(ctx, it)) }

    fun entries(volume: String, cursor: String?, since: Long?, limit: Int): Map<String, Any?> {
        val out = ArrayList<Map<String, Any?>>()
        val cols = arrayOf(M._ID, M.DISPLAY_NAME, M.RELATIVE_PATH, M.MIME_TYPE, M.SIZE, M.WIDTH, M.HEIGHT, M.DATE_TAKEN, M.DATE_MODIFIED)
        val next = page(volume, cols, cursor, since, limit) { c ->
            out.add(mapOf("id" to c.getLong(0).toString(), "name" to (c.getString(1) ?: ""), "path" to (c.getString(2) ?: ""), "mime" to (c.getString(3) ?: ""),
                "size" to c.getLong(4), "width" to c.getInt(5), "height" to c.getInt(6), "takenAt" to c.getLong(7).takeIf { it > 0 }, "modifiedAt" to c.getLong(8)))
        }
        return mapOf("items" to out, "next" to next)
    }

    fun ids(volume: String, cursor: String?, limit: Int): Map<String, Any?> {
        val out = ArrayList<String>()
        val next = page(volume, arrayOf(M._ID), cursor, null, limit) { out.add(it.getLong(0).toString()) }
        return mapOf("items" to out, "next" to next)
    }

    /** _ID 순서로 이어 읽는다. OFFSET을 쓰면 도중에 사진이 지워질 때 건너뛴다. */
    private fun page(volume: String, cols: Array<String>, cursor: String?, since: Long?, limit: Int, f: (Cursor) -> Unit): String? {
        val q = Bundle().apply {
            putString(ContentResolver.QUERY_ARG_SQL_SELECTION, "${M._ID}>?" + if (since == null) "" else " AND ${M.GENERATION_MODIFIED}>?")
            putStringArray(ContentResolver.QUERY_ARG_SQL_SELECTION_ARGS, listOfNotNull((cursor?.toLong() ?: -1L).toString(), since?.toString()).toTypedArray())
            putString(ContentResolver.QUERY_ARG_SQL_SORT_ORDER, "${M._ID} ASC")
            putInt(ContentResolver.QUERY_ARG_LIMIT, limit)
        }
        var n = 0; var last = 0L
        ctx.contentResolver.query(MediaStore.Images.Media.getContentUri(volume), cols, q, null)?.use { c -> while (c.moveToNext()) { last = c.getLong(0); n++; f(c) } }
            ?: throw IllegalStateException()
        return if (n < limit) null else last.toString()
    }

    private fun uri(volume: String, id: String): Uri = ContentUris.withAppendedId(MediaStore.Images.Media.getContentUri(volume), id.toLong())

    fun meta(volume: String, ids: List<String>): List<Map<String, Any?>> {
        val location = has(ACCESS_MEDIA_LOCATION)
        return files.invokeAll(ids.map { id -> Callable { one(uri(volume, id), location) } }).map { it.get() }
    }

    private fun one(uri: Uri, location: Boolean): Map<String, Any?> = try {
        // 원본을 요청해야 GPS가 가려지지 않는다. 권한 없이 요청하면 예외가 난다.
        ctx.contentResolver.openInputStream(if (location) MediaStore.setRequireOriginal(uri) else uri)!!.use {
            val e = ExifInterface(it); val ll = FloatArray(2); val hasGps = e.getLatLong(ll)
            val offset = offsetMinutes(e.getAttribute(ExifInterface.TAG_OFFSET_TIME_ORIGINAL))
            mapOf("latitude" to if (hasGps) ll[0].toDouble() else null, "longitude" to if (hasGps) ll[1].toDouble() else null,
                "takenAt" to time(e.getAttribute(ExifInterface.TAG_DATETIME_ORIGINAL), offset), "offsetMinutes" to offset, "locationRead" to location)
        }
    } catch (e: Exception) { mapOf("error" to e.javaClass.simpleName) } catch (_: OutOfMemoryError) { mapOf("error" to "OutOfMemory") }

    private fun offsetMinutes(s: String?): Int? = Regex("""([+-])(\d{2}):(\d{2})""").matchEntire(s?.trim() ?: "")?.destructured?.let { (g, h, m) -> (h.toInt() * 60 + m.toInt()) * if (g == "-") -1 else 1 }

    /** 시차가 적혀 있지 않으면 지금 기기의 시간대로 본다. */
    private fun time(s: String?, offset: Int?): Long? = s?.let { t ->
        runCatching { SimpleDateFormat("yyyy:MM:dd HH:mm:ss", Locale.US).apply { isLenient = false; if (offset != null) timeZone = TimeZone.getTimeZone("UTC") }.parse(t)?.time?.minus((offset ?: 0) * 60_000L) }.getOrNull()
    }

    fun prints(volume: String, ids: List<String>): List<Map<String, Any?>> = files.invokeAll(ids.map { id -> Callable { fingerprint(uri(volume, id)) } }).map { it.get() }

    /** 작은 사진을 64×64 밝기로 줄이고 또렷함(이웃과의 밝기 차이)을 잰다. */
    private fun fingerprint(uri: Uri): Map<String, Any?> = try {
        val b = ctx.contentResolver.loadThumbnail(uri, Size(512, 512), null)
        val w = b.width; val h = b.height; val px = IntArray(w * h)
        try { b.getPixels(px, 0, w, 0, 0, w, h) } finally { b.recycle() }
        for (i in px.indices) { val p = px[i]; px[i] = ((p shr 16 and 255) * 299 + (p shr 8 and 255) * 587 + (p and 255) * 114) / 1000 }
        val luma = ByteArray(64 * 64)
        for (y in 0 until 64) for (x in 0 until 64) {
            val y0 = y * h / 64; val y1 = maxOf(y0 + 1, (y + 1) * h / 64); val x0 = x * w / 64; val x1 = maxOf(x0 + 1, (x + 1) * w / 64)
            var s = 0
            for (j in y0 until y1) for (i in x0 until x1) s += px[j * w + i]
            luma[y * 64 + x] = (s / ((y1 - y0) * (x1 - x0))).toByte()
        }
        var sum = 0.0
        for (y in 1 until h - 1) for (x in 1 until w - 1) { val i = y * w + x; val d = 4 * px[i] - px[i - 1] - px[i + 1] - px[i - w] - px[i + w]; sum += d * d }
        mapOf("luma" to luma, "sharpness" to sum / maxOf(1, (w - 2) * (h - 2)))
    } catch (e: Exception) { mapOf("error" to e.javaClass.simpleName) } catch (_: OutOfMemoryError) { mapOf("error" to "OutOfMemory") }

    fun digests(volume: String, ids: List<String>): List<String?> {
        val original = has(ACCESS_MEDIA_LOCATION)
        return files.invokeAll(ids.map { id -> Callable { digest(uri(volume, id), original) } }).map { it.get() }
    }

    private fun digest(uri: Uri, original: Boolean): String? = try {
        val md = MessageDigest.getInstance("SHA-256"); val buf = ByteArray(1 shl 16)
        ctx.contentResolver.openInputStream(if (original) MediaStore.setRequireOriginal(uri) else uri)!!.use { s -> while (true) { val n = s.read(buf); if (n < 0) break; md.update(buf, 0, n) } }
        md.digest().joinToString("") { "%02x".format(it) }
    } catch (_: Exception) { null }

    fun thumbnail(volume: String, id: String, size: Int): ByteArray {
        val b = ctx.contentResolver.loadThumbnail(uri(volume, id), Size(size, size), null)
        return try { ByteArrayOutputStream().also { b.compress(Bitmap.CompressFormat.JPEG, 85, it) }.toByteArray() } finally { b.recycle() }
    }
}
