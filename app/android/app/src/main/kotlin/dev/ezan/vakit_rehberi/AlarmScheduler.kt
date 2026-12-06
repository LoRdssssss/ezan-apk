package dev.ezan.vakit_rehberi

import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build

object AlarmScheduler {
    const val ACTION_TRIGGER_ALARM = "dev.ezan.vakit_rehberi.ACTION_TRIGGER_ALARM"
    const val EXTRA_ALARM_ID = "alarm_id"
    const val EXTRA_LABEL = "label"
    const val EXTRA_SCHEDULED_MS = "scheduled_ms"
    const val EXTRA_SOUND_TYPE = "sound_type"
    const val EXTRA_IS_PRE = "is_pre"

    fun canScheduleExactAlarms(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true
        return context.getSystemService(AlarmManager::class.java).canScheduleExactAlarms()
    }

    fun hasNotificationPermission(context: Context): Boolean {
        val nm = context.getSystemService(NotificationManager::class.java)
        if (!nm.areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return true
        return context.checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
    }

    fun checkHealth(context: Context): PermissionHealth {
        if (!canScheduleExactAlarms(context)) return PermissionHealth.EXACT_ALARM_REVOKED
        if (!hasNotificationPermission(context)) return PermissionHealth.NOTIFICATION_DENIED
        return PermissionHealth.OK
    }

    fun scheduleFromStored(context: Context, reason: String): Int {
        val storage = AlarmStorage(context)
        val all = AlarmCodec.parseAlarmsJson(storage.loadAlarmsJson())
        return applySchedule(context, all, reason)
    }

    fun replaceAndSchedule(context: Context, alarmsJson: String, reason: String): Int {
        val storage = AlarmStorage(context)
        storage.saveAlarmsJson(alarmsJson)
        val all = AlarmCodec.parseAlarmsJson(alarmsJson)
        return applySchedule(context, all, reason)
    }

    private fun applySchedule(
        context: Context,
        all: List<ScheduledAlarmSpec>,
        reason: String,
    ): Int {
        val storage = AlarmStorage(context)
        val alarmManager = context.getSystemService(AlarmManager::class.java)

        // Cancel previously armed slot IDs 1000..1120 cleanly.
        for (id in 1000..1120) {
            val pi = buildAlarmPendingIntent(context, id, "", 0L, "ezan", false, PendingIntent.FLAG_NO_CREATE)
            if (pi != null) {
                alarmManager.cancel(pi)
                pi.cancel()
            }
        }

        if (!canScheduleExactAlarms(context)) {
            storage.saveLastArmedCount(0)
            storage.setPermissionWarning("Kesin alarm izni (SCHEDULE_EXACT_ALARM) verilmemiş veya geri alınmış.")
            storage.appendLog("PERMISSION_REVOKED", 0, "SYSTEM", 0L, System.currentTimeMillis(), -1L, reason)
            return 0
        }
        storage.setPermissionWarning(null)

        val now = System.currentTimeMillis()
        val future = AlarmCodec.filterFutureAlarms(all, now, maxCount = 50)
        for (spec in future) {
            armSingle(context, alarmManager, spec)
        }
        storage.saveLastArmedCount(future.size)
        storage.appendLog("ARMED_${future.size}", 0, "BATCH", now, now, -1L, reason)
        return future.size
    }

    fun scheduleQuickTestAlarm(context: Context, delaySeconds: Int = 10): Long {
        val storage = AlarmStorage(context)
        val alarmManager = context.getSystemService(AlarmManager::class.java)
        if (!canScheduleExactAlarms(context)) {
            storage.setPermissionWarning("Test alarmı kurulamadı: kesin alarm izni gerekli.")
            return -1L
        }
        val triggerAt = System.currentTimeMillis() + delaySeconds * 1000L
        val spec = ScheduledAlarmSpec(
            id = 9999,
            prayerKey = "test",
            label = "Test Alarmı (+${delaySeconds} sn)",
            triggerAtMillis = triggerAt,
            soundType = "ezan",
            isPreReminder = false,
        )
        armSingle(context, alarmManager, spec)
        storage.appendLog("SCHEDULED_TEST", spec.id, spec.label, triggerAt, System.currentTimeMillis(), -1L, "ui_test")
        return triggerAt
    }

    private fun armSingle(
        context: Context,
        alarmManager: AlarmManager,
        spec: ScheduledAlarmSpec,
    ) {
        val alarmIntent = buildAlarmPendingIntent(
            context = context,
            alarmId = spec.id,
            label = spec.label,
            scheduledMs = spec.triggerAtMillis,
            soundType = spec.soundType,
            isPre = spec.isPreReminder,
            extraFlag = PendingIntent.FLAG_UPDATE_CURRENT,
        )!!
        val showIntent = PendingIntent.getActivity(
            context,
            spec.id,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        alarmManager.setAlarmClock(AlarmManager.AlarmClockInfo(spec.triggerAtMillis, showIntent), alarmIntent)
    }

    private fun buildAlarmPendingIntent(
        context: Context,
        alarmId: Int,
        label: String,
        scheduledMs: Long,
        soundType: String,
        isPre: Boolean,
        extraFlag: Int,
    ): PendingIntent? {
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            action = ACTION_TRIGGER_ALARM
            putExtra(EXTRA_ALARM_ID, alarmId)
            putExtra(EXTRA_LABEL, label)
            putExtra(EXTRA_SCHEDULED_MS, scheduledMs)
            putExtra(EXTRA_SOUND_TYPE, soundType)
            putExtra(EXTRA_IS_PRE, isPre)
        }
        return PendingIntent.getBroadcast(
            context,
            alarmId,
            intent,
            extraFlag or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
