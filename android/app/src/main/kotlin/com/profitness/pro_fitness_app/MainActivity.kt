package com.profitness.pro_fitness_app

import android.content.Intent
import android.net.Uri
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.profitness/whatsapp"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "shareToWhatsApp") {
                val phone = call.argument<String>("phone")
                val text = call.argument<String>("text")
                val imagePath = call.argument<String>("imagePath")
                
                try {
                    val uriBuilder = android.net.Uri.parse("whatsapp://send").buildUpon()
                    if (phone != null && phone.isNotEmpty()) {
                        uriBuilder.appendQueryParameter("phone", phone)
                    }
                    if (text != null) {
                        uriBuilder.appendQueryParameter("text", text)
                    }
                    
                    val intent = Intent(Intent.ACTION_VIEW, uriBuilder.build())
                    intent.setPackage("com.whatsapp")
                    
                    startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("ERROR", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
