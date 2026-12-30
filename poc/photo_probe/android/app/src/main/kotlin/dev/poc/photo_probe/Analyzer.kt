package dev.poc.photo_probe

import android.Manifest
import android.content.ContentUris
import android.content.Context
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.media.ExifInterface
import android.net.Uri
import android.os.Debug
import android.os.PowerManager
import android.provider.MediaStore
import android.util.Size
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.concurrent.Callable
import java.util.concurrent.Executors

/** 썸네일 1회 디코딩 + EXIF + 간이 해시. AI 추론은 아직 포함하지 않는다(P7). */
class Analyzer(private val ctx: Context, private val s: Store) {
    companion object { const val VERSION = 1; const val BATCH = 50 }
    @Volatile var stop = false
    private class Row(val vol: String, val id: Long)
    private class Res(val r: Row, val hash: Long?, val ll: DoubleArray?, val off: String?, val date: Long?, val err: String?, val decode: Long, val exif: Long)

    private fun one(r: Row, loc: Boolean): Res {
        val uri = ContentUris.withAppendedId(MediaStore.Images.Media.getContentUri(r.vol), r.id)
        val t0 = System.nanoTime()
        return try {
            val bmp = ctx.contentResolver.loadThumbnail(uri, Size(256, 256), null)
            val h = dhash(bmp); bmp.recycle(); val t1 = System.nanoTime()
            var ll: DoubleArray? = null; var off: String? = null; var date: Long? = null
            val src: Uri = if (loc) MediaStore.setRequireOriginal(uri) else uri
            try { ctx.contentResolver.openInputStream(src)?.use { val e = ExifInterface(it); val f = FloatArray(2)
                // 위치 권한이 없으면 OS가 GPS를 (0,0)으로 가려서 준다. 좌표로 저장하면 안 된다.
                if (loc && e.getLatLong(f) && (f[0] != 0f || f[1] != 0f)) ll = doubleArrayOf(f[0].toDouble(), f[1].toDouble()); off = e.getAttribute(ExifInterface.TAG_OFFSET_TIME_ORIGINAL)
                date = e.getAttribute(ExifInterface.TAG_DATETIME_ORIGINAL)?.let { runCatching { SimpleDateFormat("yyyy:MM:dd HH:mm:ss", Locale.US).parse(it)?.time }.getOrNull() } } } catch (_: java.io.IOException) {}
            Res(r, h, ll, off, date, null, t1 - t0, System.nanoTime() - t1)
        } catch (e: Exception) { Res(r, null, null, null, null, e.javaClass.simpleName, System.nanoTime() - t0, 0) }
    }

    private fun dhash(b: Bitmap): Long {
        val m = Bitmap.createScaledBitmap(b, 9, 8, true).let { if (it.config == Bitmap.Config.HARDWARE) it.copy(Bitmap.Config.ARGB_8888, false) else it }
        val p = IntArray(72); m.getPixels(p, 0, 9, 0, 0, 9, 8)
        fun l(c: Int) = 299 * (c shr 16 and 255) + 587 * (c shr 8 and 255) + 114 * (c and 255)
        var h = 0L
        for (y in 0 until 8) for (x in 0 until 8) h = h shl 1 or (if (l(p[y * 9 + x]) > l(p[y * 9 + x + 1])) 1L else 0L)
        return h
    }

    fun run(limit: Int, workers: Int, progress: (Int) -> Unit): Map<String, Any> {
        stop = false
        val loc = ctx.checkSelfPermission(Manifest.permission.ACCESS_MEDIA_LOCATION) == PackageManager.PERMISSION_GRANTED
        val pool = Executors.newFixedThreadPool(workers); val dec = ArrayList<Long>(); val ex = ArrayList<Long>()
        var n = 0; var peak = 0L; var dbNs = 0L; val t0 = System.nanoTime(); val perMin = ArrayList<Int>()
        val pm = ctx.getSystemService(PowerManager::class.java)
        try {
            while (!stop && n < limit) {
                val rows = ArrayList<Row>()
                s.db.rawQuery("SELECT vol,id FROM asset WHERE vis=0 AND st=0 ORDER BY taken DESC LIMIT ${minOf(BATCH, limit - n)}", null).use { while (it.moveToNext()) rows.add(Row(it.getString(0), it.getLong(1))) }
                if (rows.isEmpty()) break
                val res = pool.invokeAll(rows.map { r -> Callable { one(r, loc) } }).map { it.get() }
                val d0 = System.nanoTime()
                s.tx { val u = s.db.compileStatement("UPDATE asset SET st=?,ver=$VERSION,runs=runs+1,hash=?,lat=?,lon=?,off=?,err=?,exifdate=CASE WHEN taken=0 AND ?9>0 THEN 1 ELSE exifdate END,taken=CASE WHEN taken=0 THEN ?9 ELSE taken END,loc=${if (loc) 1 else 0} WHERE vol=?7 AND id=?8")
                    for (x in res) { u.clearBindings(); u.bindLong(1, if (x.err == null) 1 else 2); x.hash?.let { u.bindLong(2, it) }; x.ll?.let { u.bindDouble(3, it[0]); u.bindDouble(4, it[1]) }
                        x.off?.let { u.bindString(5, it) }; x.err?.let { u.bindString(6, it) }; u.bindString(7, x.r.vol); u.bindLong(8, x.r.id); u.bindLong(9, x.date ?: 0L); u.executeUpdateDelete() } }
                dbNs += System.nanoTime() - d0
                for (x in res) if (x.err == null) { dec.add(x.decode); ex.add(x.exif) }
                n += res.size
                val min = ((System.nanoTime() - t0) / 60_000_000_000L).toInt(); while (perMin.size <= min) perMin.add(0); perMin[min] += res.size
                if (n <= BATCH || n % 500 < BATCH) peak = maxOf(peak, Debug.getPss())
                progress(n)
            }
        } finally { pool.shutdown() }
        fun q(l: List<Long>, p: Double) = if (l.isEmpty()) 0.0 else l.sorted()[((l.size - 1) * p).toInt()] / 1e6
        val ms = (System.nanoTime() - t0) / 1_000_000
        if (n > 0) peak = maxOf(peak, Debug.getPss()) // 표본 측정이라 순간 최고치는 놓칠 수 있다
        return mapOf("n" to n, "ms" to ms, "workers" to workers, "location" to loc, "decodeP50" to q(dec, .5), "decodeP95" to q(dec, .95), "exifP50" to q(ex, .5), "exifP95" to q(ex, .95),
            "dbMsPerPhoto" to if (n == 0) 0.0 else dbNs / 1e6 / n, "peakPssMB" to peak / 1024, "perMinute" to perMin, "thermal" to pm.currentThermalStatus)
    }
}
