package dev.ezan.vakit_rehberi

import android.app.AlarmManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        val storage = AlarmStorage(context)
        val now = System.currentTimeMillis()

        when (action) {
            AlarmScheduler.ACTION_TRIGGER_ALARM -> {
                val alarmId = intent.getIntExtra(AlarmScheduler.EXTRA_ALARM_ID, 0)
                val label = intent.getStringExtra(AlarmScheduler.EXTRA_LABEL) ?: "Namaz Vakti"
                val scheduledMs = intent.getLongExtra(AlarmScheduler.EXTRA_SCHEDULED_MS, 0L)
                val soundType = intent.getStringExtra(AlarmScheduler.EXTRA_SOUND_TYPE) ?: "ezan"
                val isPre = intent.getBooleanExtra(AlarmScheduler.EXTRA_IS_PRE, false)
                storage.appendLog("TRIGGERED", alarmId, label, scheduledMs, now, -1L, soundType)

                val serviceIntent = Intent(context, AlarmForegroundService::class.java).apply {
                    putExtra(AlarmScheduler.EXTRA_ALARM_ID, alarmId)
                    putExtra(AlarmScheduler.EXTRA_LABEL, label)
                    putExtra(AlarmScheduler.EXTRA_SCHEDULED_MS, scheduledMs)
                    putExtra(AlarmScheduler.EXTRA_SOUND_TYPE, soundType)
                    putExtra(AlarmScheduler.EXTRA_IS_PRE, isPre)
                    putExtra(AlarmForegroundService.EXTRA_TRIGGERED_MS, now)
                }
                context.startForegroundService(serviceIntent)
                PrayerWidgetProvider.refreshAll(context)
            }
            Intent.ACTION_LOCKED_BOOT_COMPLETED,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED,
            -> {
                AlarmScheduler.scheduleFromStored(context, action)
                PrayerWidgetProvider.refreshAll(context)
            }
        }
    }
}
