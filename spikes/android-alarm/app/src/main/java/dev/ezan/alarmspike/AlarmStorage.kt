package dev.ezan.alarmspike

import android.content.Context
import android.content.SharedPreferences
import java.io.File

/**
 * Uses Device-Protected Storage so alarms and logs remain accessible during Direct Boot
 * (LOCKED_BOOT_COMPLETED) before the user unlocks the screen.
 */
class AlarmStorage(context: Context) {
    private val deContext: Context = context.createDeviceProtectedStorageContext()
    private val prefs: SharedPreferences =
        deContext.getSharedPreferences("alarm_spike_prefs", Context.MODE_PRIVATE)
    private val logFile: File = File(deContext.filesDir, "alarm_log.csv")

    fun loadSlots(): List<PrayerSlot> {
        return AlarmPlanner.DEFAULT_SLOTS.map { def ->
            val timeStr = prefs.getString("slot_${def.id}_time", def.formattedTime()) ?: def.formattedTime()
            val parsed = AlarmPlanner.parseTime(timeStr) ?: (def.hour to def.minute)
            val enabled = prefs.getBoolean("slot_${def.id}_enabled", true)
            PrayerSlot(def.id, def.label, parsed.first, parsed.second, enabled)
        }
    }

    fun saveSlots(slots: List<PrayerSlot>) {
        val editor = prefs.edit()
        for (slot in slots) {
            editor.putString("slot_${slot.id}_time", slot.formattedTime())
            editor.putBoolean("slot_${slot.id}_enabled", slot.enabled)
        }
        editor.apply()
    }

    fun setPermissionWarning(warning: String?) {
        prefs.edit().putString("permission_warning", warning).apply()
    }

    fun getPermissionWarning(): String? = prefs.getString("permission_warning", null)

    fun saveScheduledTimestamp(slotId: Int, triggerAtMillis: Long) {
        prefs.edit().putLong("scheduled_ms_$slotId", triggerAtMillis).apply()
    }

    fun getScheduledTimestamp(slotId: Int): Long = prefs.getLong("scheduled_ms_$slotId", 0L)

    @Synchronized
    fun appendLog(
        eventType: String,
        slotId: Int,
        label: String,
        scheduledMillis: Long,
        triggeredMillis: Long,
        audioStartedMillis: Long,
        note: String = "",
    ) {
        if (!logFile.exists()) {
            logFile.parentFile?.mkdirs()
            logFile.writeText(AlarmPlanner.CSV_HEADER + "\n")
        }
        val row = AlarmPlanner.formatCsvRow(
            eventType = eventType,
            slotId = slotId,
            label = label,
            scheduledMillis = scheduledMillis,
            triggeredMillis = triggeredMillis,
            audioStartedMillis = audioStartedMillis,
            note = note,
        )
        logFile.appendText(row + "\n")
    }

    fun readRecentLogs(maxLines: Int = 25): String {
        if (!logFile.exists()) return "Henüz alarm kaydı yok."
        val lines = logFile.readLines()
        return lines.takeLast(maxLines).joinToString("\n")
    }

    fun getLogPath(): String = logFile.absolutePath
}
