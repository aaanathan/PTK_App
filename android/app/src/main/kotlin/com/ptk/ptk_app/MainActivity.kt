package com.ptk.ptk_app

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.ptk.ptk_app/pdf_open"
    private var pendingPdfPath: String? = null
    private var methodChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: io.flutter.embedding.engine.FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            if (call.method == "getPendingPdfPath") {
                result.success(pendingPdfPath)
                pendingPdfPath = null
            } else {
                result.notImplemented()
            }
        }
    }

    private fun handleIntent(intent: Intent?) {
        if (intent == null) return
        
        val action = intent.action
        val type = intent.type
        
        var uri: Uri? = null
        if (Intent.ACTION_VIEW == action && type == "application/pdf") {
            uri = intent.data
        } else if (Intent.ACTION_SEND == action && type == "application/pdf") {
            uri = intent.getParcelableExtra(Intent.EXTRA_STREAM) as? Uri
        }
        
        if (uri != null) {
            val localPath = copyUriToTempFile(uri)
            if (localPath != null) {
                pendingPdfPath = localPath
                // If Flutter is already running, send it immediately
                methodChannel?.invokeMethod("openPdf", localPath)
            }
        }
    }

    private fun copyUriToTempFile(uri: Uri): String? {
        try {
            val contentResolver = contentResolver
            val inputStream = contentResolver.openInputStream(uri) ?: return null
            
            // Get original file name if possible, or fallback to temp.pdf
            var fileName = "shared_temp.pdf"
            contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (nameIndex != -1 && cursor.moveToFirst()) {
                    val displayName = cursor.getString(nameIndex)
                    if (!displayName.isNullOrEmpty() && displayName.endsWith(".pdf", ignoreCase = true)) {
                        fileName = displayName
                    }
                }
            }
            
            val tempDir = File(cacheDir, "ptk_shared")
            if (!tempDir.exists()) {
                tempDir.mkdirs()
            }
            val tempFile = File(tempDir, fileName)
            FileOutputStream(tempFile).use { outputStream ->
                inputStream.copyTo(outputStream)
            }
            return tempFile.absolutePath
        } catch (e: Exception) {
            e.printStackTrace()
            return null
        }
    }
}
