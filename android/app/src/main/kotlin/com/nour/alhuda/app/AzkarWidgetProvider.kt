package com.nour.alhuda.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

/**
 * ويدجت الأذكار: ذكر يتغيّر كل ساعة تلقائياً، وزر لتبديله فوراً، والضغط عليه يفتح الأذكار.
 */
class AzkarWidgetProvider : HomeWidgetProvider() {

    companion object {
        const val ACTION_NEXT = "com.nour.alhuda.app.AZKAR_NEXT"
        private const val KEY_OFFSET = "w_azkar_offset"
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_NEXT) {
            val prefs = HomeWidgetPlugin.getData(context)
            prefs.edit().putInt(KEY_OFFSET, prefs.getInt(KEY_OFFSET, 0) + 1).apply()
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, AzkarWidgetProvider::class.java))
            onUpdate(context, manager, ids, prefs)
            return
        }
        super.onReceive(context, intent)
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val palette = WidgetPalette.of(widgetData.getString("w_theme", "classic") ?: "classic")
        val title = widgetData.getString("w_azkar_title", "") ?: ""
        val azkar = parseStrings(widgetData.getString("w_azkar", null))
        val offset = widgetData.getInt(KEY_OFFSET, 0)

        // الذكر يتغيّر كل ساعة (ويزيد الإزاحة زر التبديل)
        val hourBucket = (System.currentTimeMillis() / 3_600_000L).toInt()
        val text = if (azkar.isEmpty()) "" else azkar[Math.floorMod(hourBucket + offset, azkar.size)]

        val open = HomeWidgetLaunchIntent.getActivity(
            context, MainActivity::class.java, Uri.parse("nourhuda://azkar")
        )
        val next = PendingIntent.getBroadcast(
            context, 7002,
            Intent(context, AzkarWidgetProvider::class.java).setAction(ACTION_NEXT),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.azkar_widget)
            views.setInt(R.id.azkar_root, "setBackgroundResource", palette.bgRes)
            views.setInt(R.id.azkar_root, "setLayoutDirection", View.LAYOUT_DIRECTION_RTL)
            views.setTextViewText(R.id.azkar_title, title)
            views.setTextColor(R.id.azkar_title, palette.accent)
            views.setTextViewText(R.id.azkar_text, text)
            views.setTextColor(R.id.azkar_text, palette.text)
            views.setOnClickPendingIntent(R.id.azkar_text, open)
            views.setOnClickPendingIntent(R.id.azkar_title, open)
            views.setOnClickPendingIntent(R.id.azkar_next, next)
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    private fun parseStrings(json: String?): List<String> {
        if (json.isNullOrEmpty()) return emptyList()
        return try {
            val a = JSONArray(json)
            List(a.length()) { a.getString(it) }
        } catch (e: Exception) {
            emptyList()
        }
    }
}
