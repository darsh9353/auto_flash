package com.example.flashlight_method_channel

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.hardware.camera2.CameraManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.flashlight/control"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Sets up a listener for method calls coming from the Flutter Dart layer
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            val cameraManager = getSystemService(Context.CAMERA_SERVICE) as CameraManager

            try {
                when (call.method) {
                    // --- Manual Torch Controls ---
                    "turnOn" -> {
                        // Immediately turns the camera flash LED ON for user-controlled manual activation
                        val cameraId = getFirstCameraId(cameraManager)
                        if (cameraId != null) {
                            cameraManager.setTorchMode(cameraId, true)
                            result.success(null)
                        } else {
                            result.error("UNAVAILABLE", "No camera with flash available on device.", null)
                        }
                    }

                    "turnOff" -> {
                        // Immediately turns the camera flash LED OFF for user-controlled manual deactivation
                        val cameraId = getFirstCameraId(cameraManager)
                        if (cameraId != null) {
                            cameraManager.setTorchMode(cameraId, false)
                            result.success(null)
                        } else {
                            result.error("UNAVAILABLE", "No camera with flash available on device.", null)
                        }
                    }

                    // --- Background Automation Service Controls ---
                    "startAutoService" -> {
                        // Launches AutoFlashlightService as a foreground service for 24/7 background monitoring
                        val serviceIntent = Intent(this, AutoFlashlightService::class.java)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            startForegroundService(serviceIntent)
                        } else {
                            startService(serviceIntent)
                        }
                        result.success(null)
                    }

                    "stopAutoService" -> {
                        // Terminates AutoFlashlightService and unregisters sensors to save battery
                        val serviceIntent = Intent(this, AutoFlashlightService::class.java)
                        stopService(serviceIntent)
                        result.success(null)
                    }

                    "isServiceRunning" -> {
                        // Checks if AutoFlashlightService is actively executing in the OS to sync the UI toggle switch
                        val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                        @Suppress("DEPRECATION")
                        val isRunning = activityManager.getRunningServices(Integer.MAX_VALUE)
                            .any { it.service.className == AutoFlashlightService::class.java.name }
                        result.success(isRunning)
                    }

                    "requestBatteryExemption" -> {
                        // Requests battery optimization exemption with multi-tier fallback for OEM devices
                        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            if (powerManager.isIgnoringBatteryOptimizations(packageName)) {
                                result.success("ALREADY_EXEMPTED")
                            } else {
                                try {
                                    // Try direct system prompt first
                                    val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                                        data = Uri.parse("package:$packageName")
                                    }
                                    startActivity(intent)
                                    result.success("PROMPT_OPENED")
                                } catch (e: Exception) {
                                    try {
                                        // Fallback 1: Battery optimization settings list
                                        val fallbackIntent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                                        startActivity(fallbackIntent)
                                        result.success("SETTINGS_OPENED")
                                    } catch (e2: Exception) {
                                        // Fallback 2: General app info settings
                                        val appDetailsIntent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                            data = Uri.parse("package:$packageName")
                                        }
                                        startActivity(appDetailsIntent)
                                        result.success("SETTINGS_OPENED")
                                    }
                                }
                            }
                        } else {
                            result.success("NOT_SUPPORTED")
                        }
                    }

                    else -> {
                        result.notImplemented()
                    }
                }
            } catch (e: Exception) {
                result.error("ERROR", "Native operation failed: ${e.message}", null)
            }
        }
    }

    /**
     * Safely retrieves the first available camera ID with flashlight capability
     */
    private fun getFirstCameraId(cameraManager: CameraManager): String? {
        val cameraIdList = cameraManager.cameraIdList
        return if (cameraIdList.isNotEmpty()) cameraIdList[0] else null
    }
}
