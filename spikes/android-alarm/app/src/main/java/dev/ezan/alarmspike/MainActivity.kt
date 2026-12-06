package dev.ezan.alarmspike

import android.Manifest
import android.app.Activity
import android.app.AlarmManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast
import java.time.Instant
import java.time.ZoneId
import java.time.format.DateTimeFormatter

class MainActivity : Activity() {
    private lateinit var storage: AlarmStorage
    private lateinit var statusText: TextView
    private lateinit var logText: TextView
    private val timeInputs = mutableMapOf<Int, EditText>()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        storage = AlarmStorage(this)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            val pad = (16 * resources.displayMetrics.density).toInt()
            setPadding(pad, pad, pad, pad)
        }

        statusText = TextView(this).apply { textSize = 15f }
        root.addView(statusText)

        val slots = storage.loadSlots()
        for (slot in slots) {
            val row = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
            val label = TextView(this).apply {
                text = getString(R.string.slot_label_fmt, slot.label)
                textSize = 16f
            }
            val edit = EditText(this).apply {
                setText(slot.formattedTime())
                hint = "HH:mm"
                textSize = 16f
            }
            timeInputs[slot.id] = edit
            row.addView(label)
            row.addView(edit)
            root.addView(row)
        }

        root.addView(
            Button(this).apply {
                text = getString(R.string.btn_save_schedule)
                setOnClickListener { saveAndSchedule() }
            },
        )
        root.addView(
            Button(this).apply {
                text = getString(R.string.btn_quick_test)
                setOnClickListener {
                    val t = AlarmScheduler.scheduleQuickTestAlarm(this@MainActivity, 10)
                    Toast.makeText(
                        this@MainActivity,
                        if (t > 0) "Test alarmı 10 sn sonra çalacak" else "Kesin alarm izni gerekli",
                        Toast.LENGTH_SHORT,
                    ).show()
                    refreshStatus()
                }
            },
        )
        root.addView(
            Button(this).apply {
                text = getString(R.string.btn_stop_alarm)
                setOnClickListener {
                    startService(
                        Intent(this@MainActivity, AlarmForegroundService::class.java).apply {
                            action = AlarmForegroundService.ACTION_STOP
                        },
                    )
                }
            },
        )
        root.addView(
            Button(this).apply {
                text = getString(R.string.btn_exact_alarm_perm)
                setOnClickListener { openExactAlarmSettings() }
            },
        )
        root.addView(
            Button(this).apply {
                text = getString(R.string.btn_oem_battery)
                setOnClickListener { OemBatteryHelper.openOemAutostartIfAvailable(this@MainActivity) }
            },
        )
        root.addView(
            Button(this).apply {
                text = getString(R.string.btn_refresh_log)
                setOnClickListener { refreshStatus() }
            },
        )

        logText = TextView(this).apply {
            textSize = 12f
        }
        root.addView(logText)

        setContentView(ScrollView(this).apply { addView(root) })
        requestPostNotificationsIfNeeded()
        refreshStatus()
    }

    override fun onResume() {
        super.onResume()
        refreshStatus()
    }

    private fun requestPostNotificationsIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            !AlarmScheduler.hasNotificationPermission(this)
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1001)
        }
    }

    private fun openExactAlarmSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                data = Uri.parse("package:$packageName")
            }
            startActivity(intent)
        }
    }

    private fun saveAndSchedule() {
        val current = storage.loadSlots()
        val updated = current.map { slot ->
            val raw = timeInputs[slot.id]?.text?.toString().orEmpty()
            val parsed = AlarmPlanner.parseTime(raw)
            if (parsed == null) {
                Toast.makeText(this, "${slot.label} saati geçersiz: $raw", Toast.LENGTH_SHORT).show()
                return
            }
            slot.copy(hour = parsed.first, minute = parsed.second)
        }
        storage.saveSlots(updated)
        val scheduled = AlarmScheduler.rescheduleAll(this, "user_save")
        val fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm").withZone(ZoneId.systemDefault())
        val nextInfo = scheduled.firstOrNull()?.let {
            "Sonraki: ${it.label} (${fmt.format(Instant.ofEpochMilli(it.triggerAtMillis))})"
        } ?: "Planlanamadı (izin eksik)"
        Toast.makeText(this, nextInfo, Toast.LENGTH_LONG).show()
        refreshStatus()
    }

    private fun refreshStatus() {
        val health = AlarmScheduler.checkHealth(this)
        val batteryOk = OemBatteryHelper.isIgnoringBatteryOptimizations(this)
        val warning = storage.getPermissionWarning()
        val sb = StringBuilder()
        sb.appendLine("Alarm Sağlık Durumu: $health")
        sb.appendLine("Pil Optimizasyonu Muafiyeti: $batteryOk (${OemBatteryHelper.detectBrand()})")
        sb.appendLine(OemBatteryHelper.guidanceText())
        if (warning != null) {
            sb.appendLine("UYARI: $warning")
        }
        sb.appendLine("CSV Yolu: ${storage.getLogPath()}")
        statusText.text = sb.toString()
        logText.text = getString(R.string.log_section_fmt, storage.readRecentLogs(20))
    }
}
