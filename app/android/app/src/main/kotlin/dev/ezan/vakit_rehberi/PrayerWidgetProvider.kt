package dev.ezan.vakit_rehberi

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class PrayerWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, PrayerWidgetProvider::class.java))
            for (id in ids) {
                updateAppWidget(context, manager, id)
            }
        }

        private fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val storage = AlarmStorage(context)
            val snapshot = try {
                AlarmCodec.parseWidgetJson(storage.loadWidgetJson())
            } catch (_: Exception) {
                null
            }
            val views = RemoteViews(context.packageName, R.layout.prayer_widget)
            if (snapshot != null) {
                views.setTextViewText(R.id.widget_city, snapshot.cityName)
                views.setTextViewText(R.id.widget_date, snapshot.dateLabel)
                views.setTextViewText(
                    R.id.widget_next_label,
                    "${snapshot.nextPrayerLabel} • ${snapshot.nextPrayerTime}",
                )
                views.setTextViewText(R.id.widget_times_row, snapshot.summaryRow)
            }

            val launchIntent = PendingIntent.getActivity(
                context,
                0,
                Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, launchIntent)
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
