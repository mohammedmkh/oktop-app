package com.example.dalel

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.webkit.MimeTypeMap
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

// a FragmentActivity: the fingerprint prompt (local_auth) needs one
class MainActivity : FlutterFragmentActivity() {
    private var pendingSave: Pair<File, MethodChannel.Result>? = null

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
                if (call.method == "saveDownload") {
                    val path = call.argument<String>("path") ?: return@setMethodCallHandler result.success(null)
                    val name = call.argument<String>("name") ?: File(path).name
                    val mime = call.argument<String>("mime") ?: "application/octet-stream"
                    return@setMethodCallHandler saveDownload(File(path), name, mime, result)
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

    // A file the app wrote, kept in the phone's Download folder (Android 10+); older phones get the system's «save as».
    // Answers where it went ("Download/<name>", "picked") or null when it was not saved.
    private fun saveDownload(file: File, name: String, mime: String, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            try {
                val values = ContentValues().apply {
                    put(MediaStore.Downloads.DISPLAY_NAME, name)
                    put(MediaStore.Downloads.MIME_TYPE, mime)
                    put(MediaStore.Downloads.IS_PENDING, 1)
                }
                val uri = contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                    ?: return result.success(null)
                contentResolver.openOutputStream(uri)?.use { out -> file.inputStream().use { it.copyTo(out) } }
                values.clear()
                values.put(MediaStore.Downloads.IS_PENDING, 0)
                contentResolver.update(uri, values, null, null)
                result.success("Download/$name")
            } catch (e: Exception) {
                result.success(null)
            }
            return
        }
        pendingSave = Pair(file, result)
        // the type the phone itself gives the extension: with one it does not know (json before Android 10) a second copy
        // is named `name.json (1)`, which no app opens
        val known = MimeTypeMap.getSingleton().getMimeTypeFromExtension(name.substringAfterLast('.', ""))
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE).setType(known ?: "application/octet-stream").putExtra(Intent.EXTRA_TITLE, name)
        @Suppress("DEPRECATION")
        startActivityForResult(intent, SAVE_REQUEST)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != SAVE_REQUEST) return
        val (file, result) = pendingSave ?: return
        pendingSave = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) return result.success(null)
        try {
            contentResolver.openOutputStream(uri)?.use { out -> file.inputStream().use { it.copyTo(out) } }
            result.success("picked")
        } catch (e: Exception) {
            result.success(null)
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

private const val SAVE_REQUEST = 7301

// Its own class, so it never clashes with the file provider a plugin declares.
class StatementFileProvider : FileProvider()
