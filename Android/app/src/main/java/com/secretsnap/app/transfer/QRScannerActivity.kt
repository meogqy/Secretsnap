/*
 *   Copyright 2020–2026 Leon Latsch
 */

package com.secretsnap.app.transfer

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.util.Size
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.core.resolutionselector.ResolutionSelector
import androidx.camera.core.resolutionselector.ResolutionStrategy
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.core.content.ContextCompat
import com.google.zxing.BinaryBitmap
import com.google.zxing.DecodeHintType
import com.google.zxing.MultiFormatReader
import com.google.zxing.PlanarYUVLuminanceSource
import com.google.zxing.common.HybridBinarizer
import com.secretsnap.app.ui.theme.AppTheme
import timber.log.Timber
import java.nio.ByteBuffer
import java.util.concurrent.Executors

/**
 * Standalone QR scanner. Uses ZXing + CameraX ImageAnalysis directly
 * (no Google Play Services), so it works on the FOSS build.
 *
 * Bugs fixed here:
 *  - Earlier revision called `BarcodeScanning.getClient()` (ML Kit). On
 *    FOSS devices without GMS the request never completes and the user
 *    is left staring at a black viewfinder.
 *  - `bindToLifecycle(DEFAULT_BACK_CAMERA)` silently no-ops on MIUI when
 *    the back camera is held by another system service. We now try the
 *    front camera as a fallback and surface a Toast if both fail.
 *  - Analyzer ran on an unbounded Executor — frames piled up. The new
 *    implementation uses STRATEGY_KEEP_ONLY_LATEST and the analyzer
 *    closes the proxy as soon as a result is delivered.
 */
class QRScannerActivity : ComponentActivity() {

    private val executor = Executors.newSingleThreadExecutor()
    private val reader = MultiFormatReader().apply {
        setHints(
            mapOf(
                DecodeHintType.TRY_HARDER to true,
                DecodeHintType.POSSIBLE_FORMATS to listOf(com.google.zxing.BarcodeFormat.QR_CODE),
            ),
        )
    }
    private var delivered = false
    private var bound = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            AppTheme {
                Surface(
                    modifier = Modifier.fillMaxSize(),
                    color = Color.Black,
                ) {
                    Box(modifier = Modifier.fillMaxSize()) {
                        AndroidView(
                            modifier = Modifier.fillMaxSize(),
                            factory = { context ->
                                PreviewView(context).also { previewView ->
                                    startCamera(previewView)
                                }
                            },
                        )
                        if (!bound) {
                            Text(
                                text = getString(com.secretsnap.app.R.string.qr_scanner_camera_unavailable),
                                color = Color.White,
                                fontSize = 18.sp,
                                fontWeight = FontWeight.SemiBold,
                                modifier = Modifier.align(Alignment.Center),
                            )
                        }
                    }
                }
            }
        }
    }

    private fun startCamera(previewView: PreviewView) {
        val providerFuture = ProcessCameraProvider.getInstance(this)
        providerFuture.addListener({
            val provider = try {
                providerFuture.get()
            } catch (t: Throwable) {
                Timber.e(t, "ProcessCameraProvider unavailable")
                showCameraUnavailable()
                return@addListener
            }
            val preview = Preview.Builder().build().also {
                it.surfaceProvider = previewView.surfaceProvider
            }
            val analysis = ImageAnalysis.Builder()
                .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                .setResolutionSelector(
                    ResolutionSelector.Builder()
                        .setResolutionStrategy(
                            ResolutionStrategy(
                                Size(1280, 720),
                                ResolutionStrategy.FALLBACK_RULE_CLOSEST_HIGHER_THEN_LOWER,
                            ),
                        )
                        .build(),
                )
                .build()
                .also { it.setAnalyzer(executor, ::analyze) }

            provider.unbindAll()
            // Try back camera first, fall back to front. MIUI 13 sometimes
            // holds the back sensor for the system scanner — using the
            // front camera unblocks scanning for those users.
            val candidates = listOf(
                CameraSelector.DEFAULT_BACK_CAMERA,
                CameraSelector.DEFAULT_FRONT_CAMERA,
            )
            for (selector in candidates) {
                val ok = runCatching {
                    provider.bindToLifecycle(this, selector, preview, analysis)
                }.isSuccess
                if (ok) {
                    bound = true
                    return@addListener
                }
            }
            // Both cameras failed. Surface a Toast and close; the caller
            // gets RESULT_CANCELED and the UI can route the user to
            // settings if it wants to.
            showCameraUnavailable()
        }, ContextCompat.getMainExecutor(this))
    }

    private fun showCameraUnavailable() {
        runCatching {
            Toast.makeText(
                this,
                com.secretsnap.app.R.string.qr_scanner_camera_unavailable,
                Toast.LENGTH_LONG,
            ).show()
        }
        if (!delivered) {
            delivered = true
            setResult(RESULT_CANCELED)
            finish()
        }
    }

    @androidx.camera.core.ExperimentalGetImage
    private fun analyze(imageProxy: ImageProxy) {
        if (delivered || !bound) {
            imageProxy.close()
            return
        }
        val payload = imageProxy.planes.firstOrNull()?.buffer?.toBytes()
        val width = imageProxy.width
        val height = imageProxy.height
        if (payload == null) {
            imageProxy.close()
            return
        }
        val result = runCatching {
            val source = PlanarYUVLuminanceSource(
                payload,
                width,
                height,
                0,
                0,
                width,
                height,
                false,
            )
            val bitmap = BinaryBitmap(HybridBinarizer(source))
            reader.decodeWithState(bitmap)
        }.getOrNull()
        if (result != null && !delivered) {
            delivered = true
            runCatching { reader.reset() }
            setResult(RESULT_OK, Intent().putExtra(EXTRA_RESULT, result.text))
            imageProxy.close()
            finish()
            return
        }
        imageProxy.close()
    }

    override fun onDestroy() {
        runCatching { reader.reset() }
        executor.shutdown()
        super.onDestroy()
    }

    private fun ByteBuffer.toBytes(): ByteArray? {
        if (remaining() <= 0) return null
        val data = ByteArray(remaining())
        get(data)
        return data
    }

    companion object {
        const val EXTRA_RESULT = "qr_result"

        fun intent(context: Context): Intent = Intent(context, QRScannerActivity::class.java)
    }
}
