package com.example.flashlight_method_channel

import android.content.Context
import android.hardware.camera2.CameraManager
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Defines the unique channel name to communicate with Dart
    private val CHANNEL = "com.example.flashlight/control"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Sets up a listener for method calls from Flutter
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            // Retrieve the Android CameraManager service
            val cameraManager = getSystemService(Context.CAMERA_SERVICE) as CameraManager
            
            try {
                // Get a list of all available cameras on the device
                val cameraIdList = cameraManager.cameraIdList
                
                // Return an error to Flutter if the device has no cameras
                if (cameraIdList.isEmpty()) {
                    result.error("UNAVAILABLE", "No camera available on device.", null)
                    return@setMethodCallHandler
                }
                
                // We use the first camera in the list (usually the back-facing camera with the torch)
                val cameraId = cameraIdList[0]

                // Handle the specific method called from Dart
                when (call.method) {
                    "turnOn" -> {
                        cameraManager.setTorchMode(cameraId, true) // Turn torch ON
                        result.success(null) // Send success response back to Flutter
                    }
                    "turnOff" -> {
                        cameraManager.setTorchMode(cameraId, false) // Turn torch OFF
                        result.success(null) // Send success response back to Flutter
                    }
                    else -> {
                        // If an unknown method is called, return 'not implemented'
                        result.notImplemented()
                    }
                }
            } catch (e: Exception) {
                // Catch any hardware/permission errors and send them back to Flutter
                result.error("ERROR", "Flashlight error: ${e.message}", null)
            }
        }
    }
}
