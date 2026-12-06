package dev.ezan.alarmspike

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
                val slotId = intent.getIntExtra(AlarmScheduler.EXTRA_SLOT_ID, 0)
                val label = intent.getStringExtra(AlarmScheduler.EXTRA_LABEL) ?: "Ezan"
                val scheduledMs = intent.getLongExtra(AlarmScheduler.EXTRA_SCHEDULED_MS, storage.getScheduledTimestamp(slotId))
                storage.appendLog("TRIGGERED", slotId, label, scheduledMs, now, -1L, "receiver")

                val serviceIntent = Intent(context, AlarmForegroundService::class.java).apply {
                    putExtra(AlarmScheduler.EXTRA_SLOT_ID, slotId)
                    putExtra(AlarmScheduler.EXTRA_LABEL, label)
                    putExtra(AlarmScheduler.EXTRA_SCHEDULED_MS, scheduledMs)
                    putExtra(AlarmForegroundService.EXTRA_TRIGGERED_MS, now)
                }
                context.startForegroundService(serviceIntent)

                // Re-arm daily slots after regular slot triggers.
                if (slotId in 1..5) {
                    AlarmScheduler.rescheduleAll(context, "post_trigger_$slotId")
                }
            }
            Intent.ACTION_LOCKED_BOOT_COMPLETED,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED,
            -> {
                AlarmScheduler.rescheduleAll(context, action)
            }
        }
    }
}
