package dev.ezan.vakit_rehberi

import org.json.JSONArray
import org.json.JSONObject
import java.time.Instant
import java.time.format.DateTimeFormatter

data class ScheduledAlarmSpec(
    val id: Int,
    val prayerKey: String,
    val label: String,
    val triggerAtMillis: Long,
    val soundType: String, // "ezan", "chime", "silent"
    val isPreReminder: Boolean = false,
)

data class WidgetSnapshot(
    val cityName: String,
    val dateLabel: String,
    val nextPrayerLabel: String,
    val nextPrayerTime: String,
    val summaryRow: String,
)

enum class PermissionHealth {
    OK,
    EXACT_ALARM_REVOKED,
    NOTIFICATION_DENIED,
}

object AlarmCodec {
    const val CSV_HEADER =
        "event_type,alarm_id,label,scheduled_ms,scheduled_iso,triggered_ms,triggered_iso,audio_started_ms,drift_ms,note"

    fun parseAlarmsJson(raw: String): List<ScheduledAlarmSpec> {
        if (raw.isBlank()) return emptyList()
        val arr = JSONArray(raw)
        val out = ArrayList<ScheduledAlarmSpec>(arr.length())
        for (i in 0 until arr.length()) {
            val obj = arr.getJSONObject(i)
            out.add(
                ScheduledAlarmSpec(
                    id = obj.getInt("id"),
                    prayerKey = obj.optString("prayerKey", "unknown"),
                    label = obj.getString("label"),
                    triggerAtMillis = obj.getLong("triggerAtMillis"),
                    soundType = obj.optString("soundType", "ezan"),
                    isPreReminder = obj.optBoolean("isPreReminder", false),
                ),
            )
        }
        return out
    }

    fun toAlarmsJson(list: List<ScheduledAlarmSpec>): String {
        val arr = JSONArray()
        for (item in list) {
            arr.put(
                JSONObject().apply {
                    put("id", item.id)
                    put("prayerKey", item.prayerKey)
                    put("label", item.label)
                    put("triggerAtMillis", item.triggerAtMillis)
                    put("soundType", item.soundType)
                    put("isPreReminder", item.isPreReminder)
                },
            )
        }
        return arr.toString()
    }

    fun filterFutureAlarms(
        alarms: List<ScheduledAlarmSpec>,
        nowMillis: Long,
        maxCount: Int = 50,
    ): List<ScheduledAlarmSpec> {
        return alarms
            .filter { it.triggerAtMillis > nowMillis }
            .sortedBy { it.triggerAtMillis }
            .take(maxCount)
    }

    fun parseWidgetJson(raw: String): WidgetSnapshot? {
        if (raw.isBlank()) return null
        val obj = JSONObject(raw)
        return WidgetSnapshot(
            cityName = obj.optString("cityName", "Vakit Rehberi"),
            dateLabel = obj.optString("dateLabel", ""),
            nextPrayerLabel = obj.optString("nextPrayerLabel", ""),
            nextPrayerTime = obj.optString("nextPrayerTime", ""),
            summaryRow = obj.optString("summaryRow", ""),
        )
    }

    fun formatCsvRow(
        eventType: String,
        alarmId: Int,
        label: String,
        scheduledMillis: Long,
        triggeredMillis: Long,
        audioStartedMillis: Long,
        note: String = "",
    ): String {
        val driftMs = if (scheduledMillis > 0 && triggeredMillis > 0) triggeredMillis - scheduledMillis else 0L
        val iso = DateTimeFormatter.ISO_INSTANT
        val schedIso = if (scheduledMillis > 0) iso.format(Instant.ofEpochMilli(scheduledMillis)) else ""
        val trigIso = if (triggeredMillis > 0) iso.format(Instant.ofEpochMilli(triggeredMillis)) else ""
        val safeNote = note.replace(",", ";").replace("\n", " ")
        return "$eventType,$alarmId,$label,$scheduledMillis,$schedIso,$triggeredMillis,$trigIso,$audioStartedMillis,$driftMs,$safeNote"
    }
}
