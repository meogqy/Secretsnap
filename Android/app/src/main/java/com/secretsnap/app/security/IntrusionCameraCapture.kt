/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.security

import android.content.Context
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageCapture
import androidx.camera.core.ImageCaptureException
import androidx.camera.core.ImageProxy
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleOwner
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlin.coroutines.resume

object IntrusionCameraCapture {

    suspend fun captureFrontPhotoJPEG(
        context: Context,
        lifecycleOwner: LifecycleOwner,
    ): ByteArray? = suspendCancellableCoroutine { continuation ->
        val cameraProviderFuture = ProcessCameraProvider.getInstance(context)
        cameraProviderFuture.addListener({
            runCatching {
                val cameraProvider = cameraProviderFuture.get()
                val imageCapture = ImageCapture.Builder()
                    .setCaptureMode(ImageCapture.CAPTURE_MODE_MINIMIZE_LATENCY)
                    .build()
                val selector = CameraSelector.Builder()
                    .requireLensFacing(CameraSelector.LENS_FACING_FRONT)
                    .build()

                cameraProvider.unbindAll()
                cameraProvider.bindToLifecycle(lifecycleOwner, selector, imageCapture)

                val finish: (ByteArray?) -> Unit = { bytes ->
                    runCatching { cameraProvider.unbindAll() }
                    if (continuation.isActive) continuation.resume(bytes)
                }

                imageCapture.takePicture(
                    ContextCompat.getMainExecutor(context),
                    object : ImageCapture.OnImageCapturedCallback() {
                        override fun onCaptureSuccess(image: ImageProxy) {
                            val bytes = image.toJpegBytes()
                            image.close()
                            finish(bytes)
                        }

                        override fun onError(exception: ImageCaptureException) {
                            finish(null)
                        }
                    },
                )
            }.onFailure {
                if (continuation.isActive) continuation.resume(null)
            }
        }, ContextCompat.getMainExecutor(context))

        continuation.invokeOnCancellation {
            runCatching {
                ProcessCameraProvider.getInstance(context).get().unbindAll()
            }
        }
    }

    private fun ImageProxy.toJpegBytes(): ByteArray? {
        val plane = planes.firstOrNull() ?: return null
        val buffer = plane.buffer
        val bytes = ByteArray(buffer.remaining())
        buffer.get(bytes)
        return bytes
    }
}
