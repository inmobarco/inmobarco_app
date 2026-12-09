package com.example.inmobarco_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.media.MediaScannerConnection
import android.os.StatFs

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.inmobarco.app/media_scanner"
    private val STORAGE_CHANNEL = "com.inmobarco.app/storage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "scanFile") {
                val path = call.argument<String>("path")
                if (path != null) {
                    scanFile(path)
                    result.success(true)
                } else {
                    result.error("INVALID_ARGUMENT", "Path is null", null)
                }
            } else {
                result.notImplemented()
            }
        }

        // Espacio libre del almacenamiento interno, donde la app guarda las
        // fotos de los inventarios. No necesita permisos.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STORAGE_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "freeBytes") {
                try {
                    result.success(StatFs(filesDir.absolutePath).availableBytes)
                } catch (e: Exception) {
                    result.error("STATFS_FAILED", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun scanFile(path: String) {
        MediaScannerConnection.scanFile(
            this,
            arrayOf(path),
            null
        ) { _, _ -> }
    }
}
