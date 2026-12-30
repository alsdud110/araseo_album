package com.araseoalbum.app

import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Rect
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.FloatBuffer
import java.nio.channels.FileChannel
import kotlin.math.abs
import kotlin.math.roundToInt

/** 이 기기에서 모델을 켤 수 없다. 사진의 잘못이 아니다. */
class ModelException(cause: Throwable) : Exception(cause.javaClass.simpleName)

/**
 * SigLIP 2 B/32-256 이미지 인코더(int8). 사진 한 장을 int8 768개로 바꾼다. 네트워크를 쓰지 않는다.
 * 한 스레드에서만 부른다. 모델은 처음 쓸 때 켜고 [close]로 메모리를 돌려준다.
 */
class ImageEncoder(private val ctx: Context) {
    companion object { const val SIDE = 256; private const val ASSET = "image_encoder.onnx" }

    private var session: OrtSession? = null
    private val pixels = IntArray(SIDE * SIDE)
    private val input: FloatBuffer = ByteBuffer.allocateDirect(3 * SIDE * SIDE * 4).order(ByteOrder.nativeOrder()).asFloatBuffer()
    private val canvas = Bitmap.createBitmap(SIDE, SIDE, Bitmap.Config.ARGB_8888)

    private fun open(): OrtSession = session ?: try {
        // APK 안의 파일을 그대로 메모리에 연결한다. 압축하지 않고 넣었으므로 따로 풀어 복사하지 않는다.
        val model = ctx.assets.openFd(ASSET).use { a -> a.createInputStream().use { it.channel.map(FileChannel.MapMode.READ_ONLY, a.startOffset, a.length) } }
        OrtSession.SessionOptions().use { o ->
            // 코어를 다 쓰면 화면이 끊기고 빨리 뜨거워진다.
            o.setIntraOpNumThreads((Runtime.getRuntime().availableProcessors() / 2).coerceIn(1, 4))
            o.setInterOpNumThreads(1)
            // 쉬는 스레드가 헛돌며 전기를 쓰지 않게 한다.
            o.addConfigEntry("session.intra_op.allow_spinning", "0")
            OrtEnvironment.getEnvironment().createSession(model, o)
        }.also { session = it }
    } catch (e: Exception) { throw ModelException(e) } catch (e: LinkageError) { throw ModelException(e) } catch (e: OutOfMemoryError) { throw ModelException(e) }

    /** 모델을 켤 수 없으면 사진을 열기 전에 알린다. */
    fun ready() { open() }

    fun encode(photo: Bitmap): ByteArray {
        val s = open()
        // 모델은 가로세로 비율을 무시하고 정사각형으로 눌러 학습했다. 투명한 곳은 흰색으로 본다.
        canvas.eraseColor(Color.WHITE)
        Canvas(canvas).drawBitmap(photo, null, Rect(0, 0, SIDE, SIDE), Paint(Paint.FILTER_BITMAP_FLAG))
        canvas.getPixels(pixels, 0, SIDE, 0, 0, SIDE, SIDE)
        input.clear()
        for (shift in intArrayOf(16, 8, 0)) for (p in pixels) input.put((p shr shift and 0xFF) / 127.5f - 1f)
        input.flip()
        OnnxTensor.createTensor(OrtEnvironment.getEnvironment(), input, longArrayOf(1, 3, SIDE.toLong(), SIDE.toLong())).use { t ->
            s.run(mapOf("pixel_values" to t), setOf("pooler_output")).use { r ->
                val v = (r[0] as OnnxTensor).floatBuffer
                return quantize(FloatArray(v.remaining()).also { v.get(it) })
            }
        }
    }

    /** 방향만 쓰므로 가장 큰 값을 127에 맞춘다. */
    private fun quantize(v: FloatArray): ByteArray {
        val top = v.maxOf { abs(it) }
        check(top.isFinite() && top > 0f)
        return ByteArray(v.size) { (v[it] / top * 127f).roundToInt().toByte() }
    }

    fun close() { session?.close(); session = null }
}
