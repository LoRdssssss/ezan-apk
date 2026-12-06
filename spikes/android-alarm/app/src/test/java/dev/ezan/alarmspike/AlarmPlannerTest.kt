package dev.ezan.alarmspike

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.ZoneId
import java.time.ZonedDateTime

class AlarmPlannerTest {
    @Test
    fun `plans five daily slots rolling past slots to next day`() {
        val zone = ZoneId.of("Europe/Istanbul")
        val now = ZonedDateTime.of(2026, 12, 7, 14, 0, 0, 0, zone).toInstant().toEpochMilli()
        val planned = AlarmPlanner.planNextOccurrences(AlarmPlanner.DEFAULT_SLOTS, now, zone)
        assertEquals(5, planned.size)
        // 15:35 (İkindi), 17:50 (Akşam), 19:15 (Yatsı) should be first on 2026-12-07;
        // 06:15 (Sabah), 13:05 (Öğle) roll over to 2026-12-08.
        assertEquals(listOf(3, 4, 5, 1, 2), planned.map { it.slotId })
        assertTrue(planned.all { it.triggerAtMillis > now })
    }

    @Test
    fun `timezone change shifts planned epoch millis accurately`() {
        val ist = ZoneId.of("Europe/Istanbul") // UTC+3
        val ber = ZoneId.of("Europe/Berlin")   // UTC+1 in Dec
        val now = ZonedDateTime.of(2026, 12, 7, 1, 0, 0, 0, ist).toInstant().toEpochMilli()
        val slots = listOf(PrayerSlot(1, "Sabah", 6, 15))

        val istAlarm = AlarmPlanner.planNextOccurrences(slots, now, ist).single()
        val berAlarm = AlarmPlanner.planNextOccurrences(slots, now, ber).single()
        assertEquals(2 * 3600_000L, berAlarm.triggerAtMillis - istAlarm.triggerAtMillis)
    }

    @Test
    fun `disabled slots are omitted and exact minute match rolls over`() {
        val zone = ZoneId.of("Europe/Istanbul")
        val exactNow = ZonedDateTime.of(2026, 12, 7, 6, 15, 0, 0, zone).toInstant().toEpochMilli()
        val slots = listOf(
            PrayerSlot(1, "Sabah", 6, 15, enabled = true),
            PrayerSlot(2, "Öğle", 13, 5, enabled = false),
        )
        val planned = AlarmPlanner.planNextOccurrences(slots, exactNow, zone)
        assertEquals(1, planned.size)
        val expectedTomorrow = ZonedDateTime.of(2026, 12, 8, 6, 15, 0, 0, zone).toInstant().toEpochMilli()
        assertEquals(expectedTomorrow, planned[0].triggerAtMillis)
    }

    @Test
    fun `time parser validates HH mm bounds`() {
        assertEquals(6 to 15, AlarmPlanner.parseTime("06:15"))
        assertEquals(23 to 59, AlarmPlanner.parseTime("23:59"))
        assertNull(AlarmPlanner.parseTime("24:00"))
        assertNull(AlarmPlanner.parseTime("12:60"))
        assertNull(AlarmPlanner.parseTime("abc"))
    }

    @Test
    fun `csv row escapes commas and calculates drift`() {
        val row = AlarmPlanner.formatCsvRow(
            eventType = "AUDIO_STARTED",
            slotId = 99,
            label = "Test",
            scheduledMillis = 1_700_000_000_000L,
            triggeredMillis = 1_700_000_000_250L,
            audioStartedMillis = 1_700_000_000_400L,
            note = "a,b",
        )
        val cols = row.split(",")
        assertEquals(11, cols.size)
        assertEquals("250", cols[8])
        assertEquals("150", cols[9])
        assertEquals("a;b", cols[10])
    }
}
