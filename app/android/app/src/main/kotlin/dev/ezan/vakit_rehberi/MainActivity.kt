package dev.ezan.vakit_rehberi

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.location.LocationManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val ALARM_CHANNEL = "dev.ezan.vakitrehberi/alarm"
        private const val COMPASS_CHANNEL = "dev.ezan.vakitrehberi/compass"
        private const val LOCATION_CHANNEL = "dev.ezan.vakitrehberi/location"
        private const val REQ_POST_NOTIFICATIONS = 4001
        private const val REQ_COARSE_LOCATION = 4002
    }

    private var pendingLocationResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ALARM_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleAlarms" -> {
                    val json = call.argument<String>("alarmsJson") ?: "[]"
                    val count = AlarmScheduler.replaceAndSchedule(this, json, "flutter_sync")
                    result.success(count)
                }
                "triggerTestAlarm" -> {
                    val delay = call.argument<Int>("delaySeconds") ?: 10
                    val triggerAt = AlarmScheduler.scheduleQuickTestAlarm(this, delay)
                    result.success(triggerAt)
                }
                "stopAlarm" -> {
                    startService(
                        Intent(this, AlarmForegroundService::class.java).apply {
                            action = AlarmForegroundService.ACTION_STOP
                        },
                    )
                    result.success(true)
                }
                "getAlarmHealth" -> {
                    val storage = AlarmStorage(this)
                    val health = AlarmScheduler.checkHealth(this)
                    result.success(
                        mapOf(
                            "status" to health.name,
                            "canScheduleExactAlarms" to AlarmScheduler.canScheduleExactAlarms(this),
                            "notificationsEnabled" to AlarmScheduler.hasNotificationPermission(this),
                            "batteryIgnored" to OemBatteryHelper.isIgnoringBatteryOptimizations(this),
                            "oemBrand" to OemBatteryHelper.detectBrand().name,
                            "oemGuidance" to OemBatteryHelper.guidanceText(),
                            "armedCount" to storage.getLastArmedCount(),
                            "warning" to storage.getPermissionWarning(),
                            "recentLogs" to storage.readRecentLogs(15),
                        ),
                    )
                }
                "requestNotificationPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                        checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
                    ) {
                        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQ_POST_NOTIFICATIONS)
                    }
                    result.success(true)
                }
                "openExactAlarmSettings" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                            data = Uri.parse("package:$packageName")
                        }
                        startActivity(intent)
                    }
                    result.success(true)
                }
                "openBatterySettings" -> {
                    OemBatteryHelper.openBatterySettings(this)
                    result.success(true)
                }
                "updateWidgetData" -> {
                    val json = call.argument<String>("widgetJson") ?: ""
                    AlarmStorage(this).saveWidgetJson(json)
                    PrayerWidgetProvider.refreshAll(this)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LOCATION_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getLastKnownLocation") {
                if (checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
                    pendingLocationResult = result
                    requestPermissions(arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION), REQ_COARSE_LOCATION)
                } else {
                    result.success(readOfflineLastKnownLocation())
                }
            } else {
                result.notImplemented()
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, COMPASS_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var listener: SensorEventListener? = null
                private var sensorManager: SensorManager? = null

                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    val sm = getSystemService(SensorManager::class.java)
                    sensorManager = sm
                    val rotationSensor = sm.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
                    if (rotationSensor == null) {
                        events?.success(mapOf("available" to false, "azimuth" to 0.0, "accuracy" to 0))
                        return
                    }
                    val rotMatrix = FloatArray(9)
                    val orientation = FloatArray(3)
                    val sensorListener = object : SensorEventListener {
                        override fun onSensorChanged(event: SensorEvent) {
                            SensorManager.getRotationMatrixFromVector(rotMatrix, event.values)
                            SensorManager.getOrientation(rotMatrix, orientation)
                            var deg = Math.toDegrees(orientation[0].toDouble())
                            if (deg < 0) deg += 360.0
                            events?.success(
                                mapOf(
                                    "available" to true,
                                    "azimuth" to deg,
                                    "accuracy" to event.accuracy,
                                ),
                            )
                        }

                        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
                    }
                    listener = sensorListener
                    sm.registerListener(sensorListener, rotationSensor, SensorManager.SENSOR_DELAY_UI)
                }

                override fun onCancel(arguments: Any?) {
                    listener?.let { sensorManager?.unregisterListener(it) }
                    listener = null
                }
            },
        )
    }

    @Suppress("MissingPermission")
    private fun readOfflineLastKnownLocation(): Map<String, Double>? {
        val lm = getSystemService(LocationManager::class.java)
        val providers = listOf(LocationManager.GPS_PROVIDER, LocationManager.PASSIVE_PROVIDER, LocationManager.NETWORK_PROVIDER)
        for (p in providers) {
            if (!lm.allProviders.contains(p)) continue
            val loc = try {
                lm.getLastKnownLocation(p)
            } catch (_: SecurityException) {
                null
            }
            if (loc != null) {
                return mapOf("latitude" to loc.latitude, "longitude" to loc.longitude)
            }
        }
        return null
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_COARSE_LOCATION) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingLocationResult?.success(if (granted) readOfflineLastKnownLocation() else null)
            pendingLocationResult = null
        }
    }
}
