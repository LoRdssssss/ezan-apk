package dev.ezan.alarmspike

import java.time.Instant
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId
import java.time.ZonedDateTime
import java.time.format.DateTimeFormatter
import java.util.Locale

data class PrayerSlot(
    val id: Int,
    val label: String,
    val hour: Int,
    val minute: Int,
    val enabled: Boolean = true,
) {
    init {
        require(hour in 0..23) { "Invalid hour: $hour" }
        require(minute in 0..59) { "Invalid minute: $minute" }
    }

    fun formattedTime(): String = String.format(Locale.ROOT, "%02d:%02d", hour, minute)
}

data class ScheduledAlarm(
    val slotId: Int,
    val label: String,
    val triggerAtMillis: Long,
)

enum class PermissionHealth {
    OK,
    EXACT_ALARM_REVOKED,
    NOTIFICATION_DENIED,
}

object AlarmPlanner {
    val DEFAULT_SLOTS = listOf(
        PrayerSlot(1, "Sabah", 6, 15),
        PrayerSlot(2, "Öğle", 13, 5),
        PrayerSlot(3, "İkindi", 15, 35),
        PrayerSlot(4, "Akşam", 17, 50),
        PrayerSlot(5, "Yatsı", 19, 15),
    )

    fun parseTime(hhmm: String): Pair<Int, Int>? {
        val parts = hhmm.trim().split(":")
        if (parts.size != 2) return null
        val hour = parts[0].toIntOrNull() ?: return null
        val minute = parts[1].toIntOrNull() ?: return null
        if (hour !in 0..23 || minute !in 0..59) return null
        return hour to minute
    }

    /**
     * Computes the next future occurrence (strictly after [nowMillis]) in [zoneId]
     * for each enabled [PrayerSlot], rolling over to tomorrow if today's time passed.
     */
    fun planNextOccurrences(
        slots: List<PrayerSlot>,
        nowMillis: Long,
        zoneId: ZoneId,
    ): List<ScheduledAlarm> {
        val nowZoned = Instant.ofEpochMilli(nowMillis).atZone(zoneId)
        val today: LocalDate = nowZoned.toLocalDate()

        return slots.filter { it.enabled }.map { slot ->
            val targetTime = LocalTime.of(slot.hour, slot.minute)
            var candidate = ZonedDateTime.of(today, targetTime, zoneId)
            if (candidate.toInstant().toEpochMilli() <= nowMillis) {
                candidate = ZonedDateTime.of(today.plusDays(1), targetTime, zoneId)
            }
            ScheduledAlarm(
                slotId = slot.id,
                label = slot.label,
                triggerAtMillis = candidate.toInstant().toEpochMilli(),
            )
        }.sortedBy { it.triggerAtMillis }
    }

    fun formatCsvRow(
        eventType: String,
        slotId: Int,
        label: String,
        scheduledMillis: Long,
        triggeredMillis: Long,
        audioStartedMillis: Long,
        note: String = "",
    ): String {
        val driftMs = if (scheduledMillis > 0 && triggeredMillis > 0) triggeredMillis - scheduledMillis else 0L
        val audioDelayMs = if (triggeredMillis > 0 && audioStartedMillis > 0) audioStartedMillis - triggeredMillis else -1L
        val iso = DateTimeFormatter.ISO_INSTANT
        val schedIso = if (scheduledMillis > 0) iso.format(Instant.ofEpochMilli(scheduledMillis)) else ""
        val trigIso = if (triggeredMillis > 0) iso.format(Instant.ofEpochMilli(triggeredMillis)) else ""
        val safeNote = note.replace(",", ";").replace("\n", " ")
        return "$eventType,$slotId,$label,$scheduledMillis,$schedIso,$triggeredMillis,$trigIso,$audioStartedMillis,$driftMs,$audioDelayMs,$safeNote"
    }

    const val CSV_HEADER =
        "event_type,slot_id,label,scheduled_ms,scheduled_iso,triggered_ms,triggered_iso,audio_started_ms,drift_ms,audio_delay_ms,note"
}
