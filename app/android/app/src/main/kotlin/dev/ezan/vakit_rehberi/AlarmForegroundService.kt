package dev.ezan.vakit_rehberi

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.IBinder

class AlarmForegroundService : Service() {
    companion object {
        const val CHANNEL_ID = "vakit_ezan_alarm_channel"
        const val NOTIF_ID = 5201
        const val ACTION_STOP = "dev.ezan.vakit_rehberi.ACTION_STOP"
        const val EXTRA_TRIGGERED_MS = "triggered_ms"
    }

    private var mediaPlayer: MediaPlayer? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopAlarmAndSelf("user_stop")
            return START_NOT_STICKY
        }

        ensureNotificationChannel()
        val alarmId = intent?.getIntExtra(AlarmScheduler.EXTRA_ALARM_ID, 0) ?: 0
        val label = intent?.getStringExtra(AlarmScheduler.EXTRA_LABEL) ?: "Namaz Vakti"
        val scheduledMs = intent?.getLongExtra(AlarmScheduler.EXTRA_SCHEDULED_MS, 0L) ?: 0L
        val soundType = intent?.getStringExtra(AlarmScheduler.EXTRA_SOUND_TYPE) ?: "ezan"
        val isPre = intent?.getBooleanExtra(AlarmScheduler.EXTRA_IS_PRE, false) ?: false
        val triggeredMs = intent?.getLongExtra(EXTRA_TRIGGERED_MS, System.currentTimeMillis())
            ?: System.currentTimeMillis()

        startForeground(NOTIF_ID, buildNotification(label, isPre, soundType))
        if (soundType == "silent") {
            AlarmStorage(this).appendLog("SILENT_NOTIF", alarmId, label, scheduledMs, triggeredMs, -1L, "silent")
        } else {
            val rawRes = if (isPre || soundType == "chime") R.raw.tekbir_chime else R.raw.ezan_chime
            playAlarmSound(alarmId, label, scheduledMs, triggeredMs, rawRes)
        }
        return START_NOT_STICKY
    }

    private fun playAlarmSound(
        alarmId: Int,
        label: String,
        scheduledMs: Long,
        triggeredMs: Long,
        rawRes: Int,
    ) {
        stopMediaPlayer()
        val storage = AlarmStorage(this)
        try {
            val afd = resources.openRawResourceFd(rawRes)
            val player = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build(),
                )
                setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                afd.close()
                isLooping = false
                setOnCompletionListener {
                    stopAlarmAndSelf("completed")
                }
                prepare()
                start()
            }
            mediaPlayer = player
            val audioStartedMs = System.currentTimeMillis()
            storage.appendLog("AUDIO_STARTED", alarmId, label, scheduledMs, triggeredMs, audioStartedMs, "playback_ok")
        } catch (ex: Exception) {
            storage.appendLog(
                "AUDIO_ERROR",
                alarmId,
                label,
                scheduledMs,
                triggeredMs,
                -1L,
                ex.javaClass.simpleName + ":" + (ex.message ?: ""),
            )
            stopSelf()
        }
    }

    private fun stopMediaPlayer() {
        mediaPlayer?.let { player ->
            try {
                if (player.isPlaying) player.stop()
            } catch (_: IllegalStateException) {
            }
            player.release()
        }
        mediaPlayer = null
    }

    private fun stopAlarmAndSelf(reason: String) {
        stopMediaPlayer()
        AlarmStorage(this).appendLog("STOPPED", 0, "SYSTEM", 0L, System.currentTimeMillis(), -1L, reason)
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onDestroy() {
        stopMediaPlayer()
        super.onDestroy()
    }

    private fun ensureNotificationChannel() {
        val manager = getSystemService(NotificationManager::class.java)
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        val channel = NotificationChannel(
            CHANNEL_ID,
            getString(R.string.channel_alarm_name),
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = getString(R.string.channel_alarm_desc)
            setBypassDnd(true)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            setSound(null, null)
        }
        manager.createNotificationChannel(channel)
    }

    private fun buildNotification(label: String, isPre: Boolean, soundType: String): Notification {
        val openIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val stopIntent = PendingIntent.getService(
            this,
            1,
            Intent(this, AlarmForegroundService::class.java).apply { action = ACTION_STOP },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val title = if (isPre) "Vakit Yaklaşıyor: $label" else "Namaz Vakti: $label"
        val body = if (soundType == "silent") {
            "Sessiz hatırlatma bildirimi."
        } else {
            "Sesli uyarı çalıyor. Durdurmak için dokunun."
        }
        return Notification.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_alarm)
            .setContentTitle(title)
            .setContentText(body)
            .setOngoing(soundType != "silent")
            .setAutoCancel(soundType == "silent")
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setContentIntent(openIntent)
            .addAction(
                Notification.Action.Builder(
                    null,
                    getString(R.string.action_stop),
                    stopIntent,
                ).build(),
            )
            .build()
    }
}
