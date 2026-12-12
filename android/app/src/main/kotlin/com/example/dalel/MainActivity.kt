package com.example.dalel

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    // Opens a link with the app that handles it: `tel:` dials, `https://wa.me/...` opens WhatsApp. No package needed.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zadah/open")
            .setMethodCallHandler { call, result ->
                if (call.method == "pdf") {
                    val path = call.argument<String>("path") ?: return@setMethodCallHandler result.success(false)
                    val whatsapp = call.argument<Boolean>("whatsapp") ?: false
                    return@setMethodCallHandler result.success(pdf(File(path), whatsapp))
                }
                if (call.method != "open") return@setMethodCallHandler result.notImplemented()
                val url = call.arguments as? String ?: return@setMethodCallHandler result.success(false)
                val action = if (url.startsWith("tel:")) Intent.ACTION_DIAL else Intent.ACTION_VIEW
                try {
                    startActivity(Intent(action, Uri.parse(url)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
    }

    // A PDF the app wrote: to WhatsApp (or WhatsApp Business), or to a viewer. false = no app took it.
    private fun pdf(file: File, whatsapp: Boolean): Boolean {
        val uri = FileProvider.getUriForFile(this, "$packageName.statements", file)
        val intents = if (whatsapp) {
            listOf("com.whatsapp", "com.whatsapp.w4b").map {
                Intent(Intent.ACTION_SEND).setType("application/pdf").putExtra(Intent.EXTRA_STREAM, uri).setPackage(it)
            }
        } else {
            listOf(Intent(Intent.ACTION_VIEW).setDataAndType(uri, "application/pdf"))
        }
        for (intent in intents) {
            try {
                startActivity(intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION))
                return true
            } catch (e: ActivityNotFoundException) {
                // the next one
            }
        }
        return false
    }
}

// Its own class, so it never clashes with the file provider a plugin declares.
class StatementFileProvider : FileProvider()
