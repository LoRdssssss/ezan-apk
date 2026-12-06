package dev.ezan.alarmspike

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import java.time.ZoneId

object AlarmScheduler {
    const val ACTION_TRIGGER_ALARM = "dev.ezan.alarmspike.ACTION_TRIGGER_ALARM"
    const val EXTRA_SLOT_ID = "slot_id"
    const val EXTRA_LABEL = "label"
    const val EXTRA_SCHEDULED_MS = "scheduled_ms"

    fun canScheduleExactAlarms(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true
        val am = context.getSystemService(AlarmManager::class.java)
        return am.canScheduleExactAlarms()
    }

    fun hasNotificationPermission(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return true
        return context.checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
    }

    fun checkHealth(context: Context): PermissionHealth {
        if (!canScheduleExactAlarms(context)) return PermissionHealth.EXACT_ALARM_REVOKED
        if (!hasNotificationPermission(context)) return PermissionHealth.NOTIFICATION_DENIED
        return PermissionHealth.OK
    }

    fun rescheduleAll(context: Context, reason: String): List<ScheduledAlarm> {
        val storage = AlarmStorage(context)
        val alarmManager = context.getSystemService(AlarmManager::class.java)
        val slots = storage.loadSlots()

        if (!canScheduleExactAlarms(context)) {
            storage.setPermissionWarning("Kesin alarm izni (SCHEDULE_EXACT_ALARM) geri alındı! ($reason)")
            storage.appendLog("PERMISSION_REVOKED", 0, "SYSTEM", 0L, System.currentTimeMillis(), -1L, reason)
            return emptyList()
        }
        storage.setPermissionWarning(null)

        // Cancel existing pending alarms for the 5 slots first.
        for (slot in slots) {
            val cancelIntent = buildAlarmPendingIntent(context, slot.id, slot.label, 0L, PendingIntent.FLAG_NO_CREATE)
            if (cancelIntent != null) {
                alarmManager.cancel(cancelIntent)
                cancelIntent.cancel()
            }
        }

        val now = System.currentTimeMillis()
        val planned = AlarmPlanner.planNextOccurrences(slots, now, ZoneId.systemDefault())
        for (alarm in planned) {
            scheduleSingleAlarm(context, alarmManager, alarm.slotId, alarm.label, alarm.triggerAtMillis)
            storage.saveScheduledTimestamp(alarm.slotId, alarm.triggerAtMillis)
            storage.appendLog("SCHEDULED", alarm.slotId, alarm.label, alarm.triggerAtMillis, now, -1L, reason)
        }
        return planned
    }

    fun scheduleQuickTestAlarm(context: Context, delaySeconds: Int = 10): Long {
        val storage = AlarmStorage(context)
        val alarmManager = context.getSystemService(AlarmManager::class.java)
        if (!canScheduleExactAlarms(context)) {
            storage.setPermissionWarning("Test alarmı kurulamadı: kesin alarm izni yok.")
            return -1L
        }
        val triggerAt = System.currentTimeMillis() + delaySeconds * 1000L
        val slotId = 99
        val label = "Test Alarmı (+${delaySeconds}sn)"
        scheduleSingleAlarm(context, alarmManager, slotId, label, triggerAt)
        storage.saveScheduledTimestamp(slotId, triggerAt)
        storage.appendLog("SCHEDULED_TEST", slotId, label, triggerAt, System.currentTimeMillis(), -1L, "manual_test")
        return triggerAt
    }

    private fun scheduleSingleAlarm(
        context: Context,
        alarmManager: AlarmManager,
        slotId: Int,
        label: String,
        triggerAtMillis: Long,
    ) {
        val alarmIntent = buildAlarmPendingIntent(
            context = context,
            slotId = slotId,
            label = label,
            scheduledMs = triggerAtMillis,
            extraFlag = PendingIntent.FLAG_UPDATE_CURRENT,
        )!!
        val showIntent = PendingIntent.getActivity(
            context,
            slotId,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val clockInfo = AlarmManager.AlarmClockInfo(triggerAtMillis, showIntent)
        alarmManager.setAlarmClock(clockInfo, alarmIntent)
    }

    private fun buildAlarmPendingIntent(
        context: Context,
        slotId: Int,
        label: String,
        scheduledMs: Long,
        extraFlag: Int,
    ): PendingIntent? {
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            action = ACTION_TRIGGER_ALARM
            putExtra(EXTRA_SLOT_ID, slotId)
            putExtra(EXTRA_LABEL, label)
            putExtra(EXTRA_SCHEDULED_MS, scheduledMs)
        }
        return PendingIntent.getBroadcast(
            context,
            slotId,
            intent,
            extraFlag or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
