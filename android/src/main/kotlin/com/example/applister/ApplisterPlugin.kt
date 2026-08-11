package com.example.applister

import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.util.Base64
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.io.ByteArrayOutputStream
import java.io.File

/** ApplisterPlugin */
class ApplisterPlugin: FlutterPlugin, MethodCallHandler {
  /// The MethodChannel that will the communication between Flutter and native Android
  ///
  /// This local reference serves to register the plugin with the Flutter Engine and unregister it
  /// when the Flutter Engine is detached from the Activity
  private lateinit var channel : MethodChannel
  private lateinit var context: Context

  override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    channel = MethodChannel(flutterPluginBinding.binaryMessenger, "applister")
    channel.setMethodCallHandler(this)
    context = flutterPluginBinding.applicationContext
  }

  override fun onMethodCall(call: MethodCall, result: Result) {
    when (call.method) {
      "getPlatformVersion" -> {
        result.success("Android ${android.os.Build.VERSION.RELEASE}")
      }
      "getInstalledApps" -> {
        try {
          val includeSystemApps = call.argument<Boolean>("includeSystemApps") ?: false
          val apps = getInstalledApplications(includeSystemApps)
          result.success(apps)
        } catch (e: Exception) {
          result.error("ERROR", "Failed to get installed apps: ${e.message}", null)
        }
      }
      else -> {
        result.notImplemented()
      }
    }
  }

  private fun getInstalledApplications(includeSystemApps: Boolean): List<Map<String, Any?>> {
    val packageManager = context.packageManager
    val packages = packageManager.getInstalledPackages(PackageManager.GET_META_DATA)
    val appsList = mutableListOf<Map<String, Any?>>()

    for (packageInfo in packages) {
      val applicationInfo = packageInfo.applicationInfo ?: continue

      // Skip system apps if not requested
      if (!includeSystemApps && (applicationInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0) {
        continue
      }

      try {
        val appInfo = mutableMapOf<String, Any?>()

        // Basic information
        appInfo["appName"] = packageManager.getApplicationLabel(applicationInfo).toString()
        appInfo["packageName"] = packageInfo.packageName
        appInfo["versionName"] = packageInfo.versionName ?: "Unknown"
        appInfo["versionCode"] = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.P) {
          packageInfo.longVersionCode.toString()
        } else {
          @Suppress("DEPRECATION")
          packageInfo.versionCode.toString()
        }

        // App icon as base64
        try {
          val icon = packageManager.getApplicationIcon(applicationInfo)
          val iconBase64 = drawableToBase64(icon)
          appInfo["iconBase64"] = iconBase64
          appInfo["hasIcon"] = iconBase64 != null
        } catch (e: Exception) {
          appInfo["iconBase64"] = null
          appInfo["hasIcon"] = false
        }

        // App size
        try {
          val apkPath = applicationInfo.sourceDir
          val file = File(apkPath)
          appInfo["sizeInBytes"] = file.length()
        } catch (e: Exception) {
          appInfo["sizeInBytes"] = null
        }

        // Installation and update times
        try {
          appInfo["installTime"] = packageInfo.firstInstallTime
          appInfo["lastUpdateTime"] = packageInfo.lastUpdateTime
        } catch (e: Exception) {
          appInfo["installTime"] = null
          appInfo["lastUpdateTime"] = null
        }

        // System app flag
        appInfo["isSystemApp"] = (applicationInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0

        // Enabled flag
        appInfo["isEnabled"] = applicationInfo.enabled

        // Category (API 26+)
        appInfo["category"] = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
          getCategoryName(applicationInfo.category)
        } else {
          null
        }

        // SDK versions
        appInfo["minSdkVersion"] = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.N) {
          applicationInfo.minSdkVersion
        } else {
          null
        }
        appInfo["targetSdkVersion"] = applicationInfo.targetSdkVersion

        appsList.add(appInfo)
      } catch (e: Exception) {
        // Skip this app if there's an error getting its info
        continue
      }
    }

    return appsList.sortedBy { it["appName"] as String }
  }

  private fun drawableToBase64(drawable: Drawable?): String? {
    if (drawable == null) return null

    return try {
      val bitmap = when (drawable) {
        is BitmapDrawable -> {
          if (drawable.bitmap?.isRecycled == false) {
            drawable.bitmap
          } else {
            return null
          }
        }
        else -> {
          val width = if (drawable.intrinsicWidth > 0) drawable.intrinsicWidth else 48
          val height = if (drawable.intrinsicHeight > 0) drawable.intrinsicHeight else 48

          val bitmap = Bitmap.createBitmap(
            width,
            height,
            Bitmap.Config.ARGB_8888
          )
          val canvas = Canvas(bitmap)
          drawable.setBounds(0, 0, width, height)
          drawable.draw(canvas)
          bitmap
        }
      }

      if (bitmap == null || bitmap.isRecycled) {
        return null
      }

      val outputStream = ByteArrayOutputStream()
      val compressed = bitmap.compress(Bitmap.CompressFormat.WEBP, 80, outputStream)

      if (!compressed) {
        return null
      }

      val byteArray = outputStream.toByteArray()
      outputStream.close()

      Base64.encodeToString(byteArray, Base64.NO_WRAP)
    } catch (e: Exception) {
      null
    }
  }

  private fun getCategoryName(category: Int): String? {
    return if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
      when (category) {
        ApplicationInfo.CATEGORY_GAME -> "Game"
        ApplicationInfo.CATEGORY_AUDIO -> "Audio"
        ApplicationInfo.CATEGORY_VIDEO -> "Video"
        ApplicationInfo.CATEGORY_IMAGE -> "Image"
        ApplicationInfo.CATEGORY_SOCIAL -> "Social"
        ApplicationInfo.CATEGORY_NEWS -> "News"
        ApplicationInfo.CATEGORY_MAPS -> "Maps"
        ApplicationInfo.CATEGORY_PRODUCTIVITY -> "Productivity"
        else -> "Other"
      }
    } else {
      null
    }
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    channel.setMethodCallHandler(null)
  }
}