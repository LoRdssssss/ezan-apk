package dev.ezan.alarmspike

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
        const val CHANNEL_ID = "ezan_alarm_channel"
        const val NOTIF_ID = 4101
        const val ACTION_STOP = "dev.ezan.alarmspike.ACTION_STOP"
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
        val slotId = intent?.getIntExtra(AlarmScheduler.EXTRA_SLOT_ID, 0) ?: 0
        val label = intent?.getStringExtra(AlarmScheduler.EXTRA_LABEL) ?: "Ezan Vakti"
        val scheduledMs = intent?.getLongExtra(AlarmScheduler.EXTRA_SCHEDULED_MS, 0L) ?: 0L
        val triggeredMs = intent?.getLongExtra(EXTRA_TRIGGERED_MS, System.currentTimeMillis())
            ?: System.currentTimeMillis()

        startForeground(NOTIF_ID, buildNotification(label))
        playAlarmSound(slotId, label, scheduledMs, triggeredMs)
        return START_NOT_STICKY
    }

    private fun playAlarmSound(slotId: Int, label: String, scheduledMs: Long, triggeredMs: Long) {
        stopMediaPlayer()
        val storage = AlarmStorage(this)
        try {
            val afd = resources.openRawResourceFd(R.raw.ezan_chime)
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
            storage.appendLog("AUDIO_STARTED", slotId, label, scheduledMs, triggeredMs, audioStartedMs, "playback_ok")
        } catch (ex: Exception) {
            storage.appendLog(
                "AUDIO_ERROR",
                slotId,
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

    private fun buildNotification(label: String): Notification {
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
        return Notification.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_alarm)
            .setContentTitle("Ezan Alarmı: $label")
            .setContentText("Sesli uyarı çalıyor. Durdurmak için dokunun.")
            .setOngoing(true)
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
