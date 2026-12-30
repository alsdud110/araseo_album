package com.araseoalbum.app

import android.app.Activity
import android.content.Intent
import android.database.ContentObserver
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.provider.MediaStore
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.RejectedExecutionException

/** Dart의 PhotoLibrary와 [PhotoReader]를 잇는다. 사진 이름, 경로, 좌표를 로그에 남기지 않는다. */
class PhotoLibraryBridge(private val activity: Activity, messenger: BinaryMessenger) : EventChannel.StreamHandler {
    companion object { const val REQUEST = 4101; private const val IDLE_MS = 20_000L }

    private val main = Handler(Looper.getMainLooper())
    private val reader = PhotoReader(activity.applicationContext)
    private val query: ExecutorService = Executors.newSingleThreadExecutor()
    /** 화면에 보일 작은 사진은 분석과 다른 줄에서 만들어, 분석 중에도 스크롤이 밀리지 않게 한다. */
    private val thumbs: ExecutorService = Executors.newFixedThreadPool(3)
    /** 이미지 모델은 한 줄에서만 돌린다. 화면보다 낮은 순위로 둔다. */
    private val ai: ExecutorService = Executors.newSingleThreadExecutor { Thread({ Process.setThreadPriority(Process.THREAD_PRIORITY_BACKGROUND); it.run() }, "image-ai") }
    private val encoder = ImageEncoder(activity.applicationContext)
    /** 한동안 쓰지 않으면 모델을 내려 메모리를 돌려준다. */
    private val unload = Runnable { try { ai.execute { encoder.close() } } catch (_: RejectedExecutionException) {} }
    private val methods = MethodChannel(messenger, "araseo/photo_library")
    private val events = EventChannel(messenger, "araseo/photo_library/changes")
    private var permission: MethodChannel.Result? = null
    private var observer: ContentObserver? = null

    init { methods.setMethodCallHandler(::call); events.setStreamHandler(this) }

    private fun call(m: MethodCall, r: MethodChannel.Result) {
        when (m.method) {
            "access" -> r.success(reader.access())
            "requestAccess" -> if (permission != null) r.error("busy", null, null) else { permission = r; activity.requestPermissions(reader.permissions(), REQUEST) }
            "openSettings" -> { activity.startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", activity.packageName, null))); r.success(null) }
            "dataDirectory" -> r.success(activity.noBackupFilesDir.path)
            "overheated" -> r.success(reader.overheated())
            "volumes" -> work(query, r) { reader.volumes() }
            "entries" -> work(query, r) { reader.entries(m.argument<String>("volume")!!, m.argument<String>("cursor"), m.argument<Number>("since")?.toLong(), m.argument<Int>("limit")!!) }
            "ids" -> work(query, r) { reader.ids(m.argument<String>("volume")!!, m.argument<String>("cursor"), m.argument<Int>("limit")!!) }
            "readMeta" -> work(query, r) { reader.meta(m.argument<String>("volume")!!, m.argument<List<String>>("ids")!!) }
            "embed" -> {
                main.removeCallbacks(unload)
                work(ai, r) { try { reader.embed(encoder, m.argument<String>("volume")!!, m.argument<List<String>>("ids")!!) } finally { main.removeCallbacks(unload); main.postDelayed(unload, IDLE_MS) } }
            }
            "thumbnail" -> work(thumbs, r) { reader.thumbnail(m.argument<String>("volume")!!, m.argument<String>("id")!!, m.argument<Int>("size")!!) }
            else -> r.notImplemented()
        }
    }

    private fun work(on: ExecutorService, r: MethodChannel.Result, f: () -> Any?) {
        try {
            on.execute {
                val x = runCatching(f)
                // 예외 메시지에는 경로가 들어갈 수 있어 종류만 넘긴다.
                main.post { x.fold({ r.success(it) }, { r.error(if (it is ModelException) "model" else "failed", it.javaClass.simpleName, null) }) }
            }
        } catch (_: RejectedExecutionException) { r.error("closed", null, null) }
    }

    fun onPermissionResult() { permission?.success(reader.access()); permission = null }

    override fun onListen(a: Any?, sink: EventChannel.EventSink) {
        onCancel(null)
        observer = object : ContentObserver(main) { override fun onChange(self: Boolean) { sink.success(null) } }
            .also { activity.contentResolver.registerContentObserver(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, true, it) }
    }

    override fun onCancel(a: Any?) { observer?.let { activity.contentResolver.unregisterContentObserver(it) }; observer = null }

    fun close() {
        onCancel(null); methods.setMethodCallHandler(null); events.setStreamHandler(null); permission = null
        main.removeCallbacks(unload)
        ai.execute { encoder.close() }
        query.shutdown(); thumbs.shutdown(); ai.shutdown(); reader.close()
    }
}
