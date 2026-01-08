package com.aavak.egs

import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.aavak.egs/app_icons"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getAppIcon") {
                val packageName = call.argument<String>("packageName")
                if (packageName.isNullOrEmpty()) {
                    result.error("INVALID_ARGUMENT", "Package name is required", null)
                } else {
                    val iconBytes = getAppIconBytes(packageName)
                    if (iconBytes != null) {
                        result.success(iconBytes)
                    } else {
                        result.error("NOT_FOUND", "Could not get icon for package: $packageName", null)
                    }
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun getAppIconBytes(packageName: String): ByteArray? {
        return try {
            val pm = packageManager
            val appInfo = pm.getApplicationInfo(packageName, 0)
            val icon = pm.getApplicationIcon(appInfo)
            
            val bitmap = drawableToBitmap(icon)
            val stream = ByteArrayOutputStream()
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
            stream.toByteArray()
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }

    private fun drawableToBitmap(drawable: Drawable): Bitmap {
        if (drawable is BitmapDrawable) {
            return drawable.bitmap
        }

        var width = drawable.intrinsicWidth
        var height = drawable.intrinsicHeight
        
        // Use default size if intrinsic size is not available
        if (width <= 0) width = 96
        if (height <= 0) height = 96

        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, canvas.width, canvas.height)
        drawable.draw(canvas)
        return bitmap
    }
}
