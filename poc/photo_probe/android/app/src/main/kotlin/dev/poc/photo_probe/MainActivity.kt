package dev.poc.photo_probe

import android.content.ContentValues
import android.content.Intent
import android.graphics.*
import android.media.ExifInterface
import android.os.*
import android.provider.MediaStore
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.io.File
import java.util.Random
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val bg = Executors.newSingleThreadExecutor(); private val ui = Handler(Looper.getMainLooper())
    private lateinit var store: Store; private lateinit var sync: Syncer; private lateinit var an: Analyzer
    private var ch: MethodChannel? = null

    override fun onCreate(b: Bundle?) {
        store = Store(applicationContext); sync = Syncer(applicationContext, store); an = Analyzer(applicationContext, store)
        super.onCreate(b); if (b == null) command(intent) // 화면 재생성 때 명령을 다시 실행하지 않는다
    }
    override fun onNewIntent(i: Intent) { super.onNewIntent(i); command(i) }

    /** adb 자동 시험용. 실제 제품에는 넣지 않는다. */
    private fun command(i: Intent?) { val c = i?.getStringExtra("cmd") ?: return; exec(c, i.getIntExtra("n", Int.MAX_VALUE), i.getIntExtra("workers", 2), i.getStringExtra("tag") ?: "") {} }

    private fun exec(cmd: String, n: Int, workers: Int, tag: String, done: (Result<Map<String, Any>>) -> Unit) {
        if (cmd == "stop") { an.stop = true; return done(Result.success(emptyMap())) }
        bg.execute {
            val r = runCatching {
                when (cmd) {
                    "sync" -> sync.run()
                    "analyze" -> an.run(n, workers) { k -> ui.post { ch?.invokeMethod("progress", k) } }
                    "seed" -> seed(n)
                    "stats" -> store.stats() + mapOf("scope" to sync.scope(), "model" to "${Build.MANUFACTURER} ${Build.MODEL}", "sdk" to Build.VERSION.SDK_INT, "cacheBytes" to cacheDir.walk().filter { it.isFile }.sumOf { it.length() })
                    else -> error("알 수 없는 명령 $cmd")
                }
            }
            // 사진 이름, 좌표, 경로는 기록하지 않는다. 집계값만 남긴다.
            Log.i("PROBE", JSONObject(mapOf("cmd" to cmd, "tag" to tag) + r.getOrElse { mapOf("error" to "$it") }).toString())
            ui.post { done(r) }
        }
    }

    /** 합성 사진 생성(에뮬레이터 전용). 실기기의 사진첩에는 쓰지 않도록 막는다. */
    private fun seed(n: Int): Map<String, Any> {
        check(Build.HARDWARE.contains("ranchu") || Build.HARDWARE.contains("goldfish")) { "seed는 에뮬레이터에서만 실행한다" }
        val t0 = System.nanoTime(); val f = File(cacheDir, "seed.jpg"); val base = System.currentTimeMillis()
        for (i in 0 until n) {
            val rnd = Random(i * 7919L + base); val b = Bitmap.createBitmap(1024, 768, Bitmap.Config.ARGB_8888); val c = Canvas(b); val p = Paint()
            repeat(40) { p.color = 0xff000000.toInt() or rnd.nextInt(0xffffff); c.drawOval(rnd.nextInt(1024).toFloat(), rnd.nextInt(768).toFloat(), rnd.nextInt(1024).toFloat(), rnd.nextInt(768).toFloat(), p) }
            f.outputStream().use { b.compress(Bitmap.CompressFormat.JPEG, 85, it) }; b.recycle()
            val taken = base - i * 3_600_000L; val shot = i % 5 == 4
            if (!shot) ExifInterface(f.path).apply {
                setAttribute(ExifInterface.TAG_DATETIME_ORIGINAL, java.text.SimpleDateFormat("yyyy:MM:dd HH:mm:ss", java.util.Locale.US).format(taken))
                if (i % 5 != 3) { setAttribute(ExifInterface.TAG_GPS_LATITUDE, "37/1,33/1,${i % 60}/1"); setAttribute(ExifInterface.TAG_GPS_LATITUDE_REF, "N"); setAttribute(ExifInterface.TAG_GPS_LONGITUDE, "126/1,58/1,30/1"); setAttribute(ExifInterface.TAG_GPS_LONGITUDE_REF, "E"); setAttribute(ExifInterface.TAG_OFFSET_TIME_ORIGINAL, "+09:00") }
                saveAttributes() }
            val v = ContentValues().apply { put(MediaStore.MediaColumns.DISPLAY_NAME, "seed_${base}_$i.jpg"); put(MediaStore.MediaColumns.MIME_TYPE, "image/jpeg"); put(MediaStore.MediaColumns.RELATIVE_PATH, if (shot) "Pictures/Screenshots" else "DCIM/Camera"); put(MediaStore.MediaColumns.IS_PENDING, 1) }
            val u = contentResolver.insert(MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY), v)!!
            contentResolver.openOutputStream(u)!!.use { o -> f.inputStream().use { it.copyTo(o) } }
            contentResolver.update(u, ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }, null, null)
        }
        return mapOf("n" to n, "ms" to (System.nanoTime() - t0) / 1_000_000)
    }

    override fun configureFlutterEngine(e: FlutterEngine) {
        super.configureFlutterEngine(e)
        ch = MethodChannel(e.dartExecutor.binaryMessenger, "probe").also { c ->
            c.setMethodCallHandler { m, r ->
                when (m.method) {
                    "request" -> { val p = if (Build.VERSION.SDK_INT >= 34) arrayOf(android.Manifest.permission.READ_MEDIA_IMAGES, android.Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED, android.Manifest.permission.ACCESS_MEDIA_LOCATION)
                        else if (Build.VERSION.SDK_INT == 33) arrayOf(android.Manifest.permission.READ_MEDIA_IMAGES, android.Manifest.permission.ACCESS_MEDIA_LOCATION) else arrayOf(android.Manifest.permission.READ_EXTERNAL_STORAGE, android.Manifest.permission.ACCESS_MEDIA_LOCATION)
                        requestPermissions(p, 1); r.success(null) }
                    else -> exec(m.method, m.argument<Int>("n") ?: Int.MAX_VALUE, m.argument<Int>("workers") ?: 2, "ui") { x -> x.fold({ r.success(it) }, { r.error("probe", "$it", null) }) }
                }
            }
        }
    }
}
