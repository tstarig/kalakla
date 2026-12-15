package com.nour.alhuda.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * ويدجت مواقيت الصلاة: الصلاة القادمة مع عدّاد تنازلي (Chronometer) وأوقات الصلوات الخمس.
 * البيانات يكتبها التطبيق (WidgetService)، والويدجت يحسب الصلاة القادمة بنفسه،
 * ويجدول تحديثاً عند كل أذان فيستمر بالعمل والتطبيق مغلق.
 */
class PrayerWidgetProvider : HomeWidgetProvider() {

    private class Day(val key: String, val ms: LongArray, val txt: List<String>)

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val now = System.currentTimeMillis()
        val palette = WidgetPalette.of(widgetData.getString("w_theme", "classic") ?: "classic")
        val lang = widgetData.getString("w_lang", "ar") ?: "ar"
        val city = widgetData.getString("w_city", "") ?: ""
        val names = parseStrings(widgetData.getString("w_names", null))
        val days = parseDays(widgetData.getString("w_days", null))
        val nextLabel = widgetData.getString("w_next_label", "") ?: ""
        val openApp = widgetData.getString("w_open_app", "") ?: ""
        val hijri = widgetData.getString("w_hijri", "") ?: ""
        val hijriKey = widgetData.getString("w_hijri_key", "") ?: ""

        // الصلاة القادمة: أول وقت بعد الآن عبر الأيام المحفوظة
        var nextDay = -1
        var nextIdx = -1
        loop@ for (d in days.indices) {
            for (i in 0 until 5) {
                if (i < days[d].ms.size && days[d].ms[i] > now) {
                    nextDay = d
                    nextIdx = i
                    break@loop
                }
            }
        }

        val todayKey = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date(now))
        val today = days.firstOrNull { it.key == todayKey }
        val greg = SimpleDateFormat("EEEE d MMMM", Locale(lang)).format(Date(now))
        val dateLine = if (hijri.isNotEmpty() && hijriKey == todayKey) "$hijri  ·  $greg" else greg

        val nameIds = intArrayOf(R.id.p0_name, R.id.p1_name, R.id.p2_name, R.id.p3_name, R.id.p4_name)
        val timeIds = intArrayOf(R.id.p0_time, R.id.p1_time, R.id.p2_time, R.id.p3_time, R.id.p4_time)
        val cellIds = intArrayOf(R.id.p0_cell, R.id.p1_cell, R.id.p2_cell, R.id.p3_cell, R.id.p4_cell)

        val launch = HomeWidgetLaunchIntent.getActivity(
            context, MainActivity::class.java, Uri.parse("nourhuda://prayers")
        )

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_widget)
            views.setInt(R.id.widget_root, "setBackgroundResource", palette.bgRes)
            views.setInt(
                R.id.widget_root, "setLayoutDirection",
                if (lang == "ar") View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR
            )

            views.setTextViewText(R.id.city, city)
            views.setTextColor(R.id.city, palette.accent)
            views.setTextViewText(R.id.date_line, dateLine)
            views.setTextColor(R.id.date_line, palette.muted)
            views.setTextViewText(R.id.next_label, nextLabel)
            views.setTextColor(R.id.next_label, palette.muted)
            views.setTextColor(R.id.next_name, palette.text)
            views.setTextColor(R.id.next_time, palette.accent)

            if (nextDay >= 0) {
                views.setTextViewText(R.id.next_name, names.getOrElse(nextIdx) { "" })
                views.setTextViewText(R.id.next_time, days[nextDay].txt.getOrElse(nextIdx) { "" })
                views.setViewVisibility(R.id.next_time, View.VISIBLE)

                // عدّاد تنازلي ينبض من النظام دون تحديثات (أندرويد 7 فما فوق)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    val remaining = days[nextDay].ms[nextIdx] - now
                    views.setChronometer(R.id.countdown, SystemClock.elapsedRealtime() + remaining, null, true)
                    views.setChronometerCountDown(R.id.countdown, true)
                    views.setTextColor(R.id.countdown, palette.text)
                    views.setViewVisibility(R.id.countdown, View.VISIBLE)
                } else {
                    views.setViewVisibility(R.id.countdown, View.GONE)
                }
            } else {
                // انتهت البيانات المحفوظة: نطلب فتح التطبيق
                views.setTextViewText(R.id.next_name, openApp)
                views.setViewVisibility(R.id.next_time, View.GONE)
                views.setViewVisibility(R.id.countdown, View.GONE)
            }

            for (i in 0 until 5) {
                views.setTextViewText(nameIds[i], names.getOrElse(i) { "" })
                views.setTextViewText(timeIds[i], today?.txt?.getOrNull(i) ?: "--:--")
                val active = nextDay >= 0 && days[nextDay].key == todayKey && i == nextIdx
                views.setTextColor(nameIds[i], if (active) palette.accent else palette.muted)
                views.setTextColor(timeIds[i], if (active) palette.accent else palette.text)
                views.setInt(cellIds[i], "setBackgroundResource", if (active) R.drawable.widget_cell_active else 0)
            }

            views.setOnClickPendingIntent(R.id.widget_root, launch)
            appWidgetManager.updateAppWidget(id, views)
        }

        // تحديث تلقائي عند الصلاة القادمة (أو بعد 6 ساعات كحد أقصى)
        val triggerAt = if (nextDay >= 0) days[nextDay].ms[nextIdx] + 1500 else now + 6 * 3600 * 1000L
        scheduleUpdate(context, appWidgetIds, triggerAt)
    }

    private fun scheduleUpdate(context: Context, ids: IntArray, atMs: Long) {
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, PrayerWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
        }
        val pending = PendingIntent.getBroadcast(
            context, 7001, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        // تنبيه غير دقيق لا يحتاج إذناً خاصاً، ويكفي لتحديث الويدجت
        alarm.setAndAllowWhileIdle(AlarmManager.RTC, atMs, pending)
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

    private fun parseDays(json: String?): List<Day> {
        if (json.isNullOrEmpty()) return emptyList()
        return try {
            val a = JSONArray(json)
            List(a.length()) { idx ->
                val o = a.getJSONObject(idx)
                val ms = o.getJSONArray("ms")
                val tx = o.getJSONArray("txt")
                Day(
                    o.getString("key"),
                    LongArray(ms.length()) { ms.getLong(it) },
                    List(tx.length()) { tx.getString(it) }
                )
            }
        } catch (e: Exception) {
            emptyList()
        }
    }
}
