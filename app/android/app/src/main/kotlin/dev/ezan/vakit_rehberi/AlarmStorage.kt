package dev.ezan.vakit_rehberi

import android.content.Context
import android.content.SharedPreferences
import java.io.File

class AlarmStorage(context: Context) {
    private val deContext: Context = context.createDeviceProtectedStorageContext()
    private val prefs: SharedPreferences =
        deContext.getSharedPreferences("vakit_alarm_store", Context.MODE_PRIVATE)
    private val logFile: File = File(deContext.filesDir, "alarm_log.csv")

    fun saveAlarmsJson(json: String) {
        prefs.edit().putString("scheduled_alarms_json", json).apply()
    }

    fun loadAlarmsJson(): String = prefs.getString("scheduled_alarms_json", "[]") ?: "[]"

    fun saveWidgetJson(json: String) {
        prefs.edit().putString("widget_snapshot_json", json).apply()
    }

    fun loadWidgetJson(): String = prefs.getString("widget_snapshot_json", "") ?: ""

    fun saveLastArmedCount(count: Int) {
        prefs.edit().putInt("last_armed_count", count).apply()
    }

    fun getLastArmedCount(): Int = prefs.getInt("last_armed_count", 0)

    fun setPermissionWarning(warning: String?) {
        prefs.edit().putString("permission_warning", warning).apply()
    }

    fun getPermissionWarning(): String? = prefs.getString("permission_warning", null)

    @Synchronized
    fun appendLog(
        eventType: String,
        alarmId: Int,
        label: String,
        scheduledMillis: Long,
        triggeredMillis: Long,
        audioStartedMillis: Long,
        note: String = "",
    ) {
        if (!logFile.exists()) {
            logFile.parentFile?.mkdirs()
            logFile.writeText(AlarmCodec.CSV_HEADER + "\n")
        }
        val row = AlarmCodec.formatCsvRow(
            eventType = eventType,
            alarmId = alarmId,
            label = label,
            scheduledMillis = scheduledMillis,
            triggeredMillis = triggeredMillis,
            audioStartedMillis = audioStartedMillis,
            note = note,
        )
        logFile.appendText(row + "\n")
    }

    fun readRecentLogs(maxLines: Int = 20): List<String> {
        if (!logFile.exists()) return emptyList()
        return logFile.readLines().takeLast(maxLines)
    }
}
