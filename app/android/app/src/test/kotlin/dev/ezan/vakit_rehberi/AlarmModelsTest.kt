package dev.ezan.vakit_rehberi

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class AlarmModelsTest {
    @Test
    fun `round trips alarms json and filters future items`() {
        val specs = listOf(
            ScheduledAlarmSpec(1001, "fajr", "İmsak", 1_000L, "ezan", false),
            ScheduledAlarmSpec(1002, "dhuhr", "Öğle", 5_000L, "ezan", false),
            ScheduledAlarmSpec(1003, "asr", "İkindi", 3_000L, "chime", true),
        )
        val json = AlarmCodec.toAlarmsJson(specs)
        val decoded = AlarmCodec.parseAlarmsJson(json)
        assertEquals(3, decoded.size)

        val future = AlarmCodec.filterFutureAlarms(decoded, nowMillis = 2_000L, maxCount = 50)
        assertEquals(listOf(1003, 1002), future.map { it.id })
        assertTrue(future.first().isPreReminder)
    }

    @Test
    fun `parses widget snapshot json cleanly`() {
        val raw = """{"cityName":"İstanbul","dateLabel":"07 Ara","nextPrayerLabel":"İkindi","nextPrayerTime":"15:22","summaryRow":"İmsak 06:37 • Akşam 17:43"}"""
        val snap = AlarmCodec.parseWidgetJson(raw)
        assertNotNull(snap)
        assertEquals("İstanbul", snap?.cityName)
        assertEquals("15:22", snap?.nextPrayerTime)
    }

    @Test
    fun `formats csv log escaping commas and computing drift`() {
        val row = AlarmCodec.formatCsvRow("AUDIO_STARTED", 1001, "Sabah", 10_000L, 10_450L, 10_600L, "a,b")
        val cols = row.split(",")
        assertEquals("450", cols[8])
        assertEquals("a;b", cols[9])
    }
}
