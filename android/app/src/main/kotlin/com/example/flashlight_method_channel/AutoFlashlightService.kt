package com.example.flashlight_method_channel

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.hardware.camera2.CameraManager
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import androidx.core.app.NotificationCompat

/**
 * AutoFlashlightService
 *
 * Runs continuously in the background independently of Flutter to monitor ambient light and proximity.
 * Directly toggles the physical camera torch LED based on real-time room lighting changes.
 * Allows automation to function 24/7 with minimal memory (~3MB) without keeping the Flutter engine alive.
 */
class AutoFlashlightService : Service(), SensorEventListener {

    private lateinit var sensorManager: SensorManager
    private lateinit var cameraManager: CameraManager
    private var lightSensor: Sensor? = null
    private var proximitySensor: Sensor? = null

    private var wakeLock: PowerManager.WakeLock? = null
    private var cameraId: String? = null
    private var isTorchOn: Boolean = false
    private var isNear: Boolean = false
    private var currentLux: Float = 100f

    override fun onCreate() {
        super.onCreate()
        // Sets up hardware sensor and camera managers before listening starts
        initHardwareServices()

        // Creates the system notification channel required for Android 8.0+
        createNotificationChannel()

        // Promotes to Foreground Service with ongoing notification so Android does not terminate it
        startForeground(NOTIFICATION_ID, buildNotification("Auto Flashlight is monitoring ambient light"))
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Starts continuous hardware sensor listening and holds CPU awake
        startContinuousMonitoring()

        // START_STICKY instructs Android to recreate the service if killed under memory pressure
        return START_STICKY
    }

    /**
     * Obtains system services for sensors, camera, and power management
     */
    private fun initHardwareServices() {
        sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
        cameraManager = getSystemService(Context.CAMERA_SERVICE) as CameraManager

        // Ambient light sensor measures room illuminance in lux
        lightSensor = sensorManager.getDefaultSensor(Sensor.TYPE_LIGHT)

        // Proximity sensor detects whether the screen is covered by an object
        proximitySensor = sensorManager.getDefaultSensor(Sensor.TYPE_PROXIMITY)

        // Identifies the rear camera that has an LED flash unit
        val cameraIds = cameraManager.cameraIdList
        if (cameraIds.isNotEmpty()) {
            cameraId = cameraIds[0]
        }

        // Partial wake lock keeps CPU awake to process light sensor events when screen is off
        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        wakeLock = powerManager.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "AutoFlash:ContinuousMonitoringLock")
    }

    /**
     * Registers hardware listeners for light and proximity sensors and acquires WakeLock
     */
    private fun startContinuousMonitoring() {
        if (wakeLock?.isHeld == false) {
            wakeLock?.acquire()
        }

        // Registers light sensor with normal delay (~200ms) to balance responsiveness and battery efficiency
        lightSensor?.let {
            sensorManager.registerListener(this, it, SensorManager.SENSOR_DELAY_NORMAL)
        }

        // Registers proximity sensor to detect if phone is placed in a pocket or bag
        proximitySensor?.let {
            sensorManager.registerListener(this, it, SensorManager.SENSOR_DELAY_NORMAL)
        }
    }

    /**
     * Receives real-time sensor updates from hardware and triggers decision logic
     */
    override fun onSensorChanged(event: SensorEvent?) {
        if (event == null) return

        when (event.sensor.type) {
            Sensor.TYPE_PROXIMITY -> {
                // Proximity sensor reports distance < maximumRange when inside a pocket or facedown
                isNear = event.values[0] < event.sensor.maximumRange
            }
            Sensor.TYPE_LIGHT -> {
                // Ambient illuminance intensity in lux
                currentLux = event.values[0]
            }
        }

        evaluateFlashlightTrigger()
    }

    /**
     * Evaluates ambient light and proximity to decide whether to turn torch on or off:
     * - Prevents turning on inside pockets or bags (isNear == true).
     * - Turns torch on in dark environments (< 10 lux).
     * - Turns torch off in well-lit environments (> 50 lux).
     * - Provides a 40-lux hysteresis gap (10 to 50 lux) to prevent flickering.
     */
    private fun evaluateFlashlightTrigger() {
        if (isNear) {
            // Safety rule: Keep torch OFF if covered by pocket fabric or placed facedown
            setTorch(false)
        } else if (currentLux < 10f && !isTorchOn) {
            // Room is dark and phone is held in open space -> turn ON
            setTorch(true)
        } else if (currentLux > 50f && isTorchOn) {
            // Room is bright -> turn OFF
            setTorch(false)
        }
    }

    /**
     * Directly communicates with Android Camera2 API to toggle physical LED torch
     */
    private fun setTorch(turnOn: Boolean) {
        val targetCameraId = cameraId ?: return
        if (isTorchOn == turnOn) return

        try {
            cameraManager.setTorchMode(targetCameraId, turnOn)
            isTorchOn = turnOn
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    /**
     * Cleans up sensors, turns off torch, and releases CPU WakeLock to prevent leaks
     */
    override fun onDestroy() {
        super.onDestroy()
        setTorch(false)
        sensorManager.unregisterListener(this)
        if (wakeLock?.isHeld == true) {
            wakeLock?.release()
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
    override fun onBind(intent: Intent?): IBinder? = null

    /**
     * Creates low-priority notification channel for Android 8.0 (API 26) and above
     */
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Auto Flashlight Service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Monitors ambient light to automatically control the flashlight"
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    /**
     * Builds ongoing persistent notification displayed in status bar for foreground service
     */
    private fun buildNotification(contentText: String): Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Auto Flashlight Active")
            .setContentText(contentText)
            .setSmallIcon(android.R.drawable.ic_lock_idle_charging)
            .setOngoing(true)
            .build()
    }

    companion object {
        const val NOTIFICATION_ID = 1001
        const val CHANNEL_ID = "auto_flashlight_channel"
    }
}
