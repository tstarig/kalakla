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
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * ويدجت الإفطار والسحور: في رمضان يعرض عدّاداً تنازلياً للإمساك أو الإفطار (أيهما أقرب)
 * مع وقتيهما ودعاء الإفطار. وقبل رمضان يعرض عدد الأيام المتبقية لبدايته.
 * البيانات يكتبها التطبيق (WidgetService)، والويدجت يحسب الحدث القادم بنفسه
 * ويجدول تحديثاً عند كل حدث فيستمر بالعمل والتطبيق مغلق.
 */
class IftarWidgetProvider : HomeWidgetProvider() {

    private class Day(
        val key: String,
        val imsak: Long,
        val iftar: Long,
        val imsakTxt: String,
        val iftarTxt: String,
        val rday: Int
    )

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val now = System.currentTimeMillis()
        val palette = WidgetPalette.of(widgetData.getString("w_theme", "classic") ?: "classic")
        val lang = widgetData.getString("w_lang", "ar") ?: "ar"
        val labels = parseLabels(widgetData.getString("w_iftar_labels", null))
        val days = parseDays(widgetData.getString("w_iftar_days", null))
        val startMs = widgetData.getString("w_iftar_start_ms", "0")?.toLongOrNull() ?: 0L

        val todayKey = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date(now))
        val today = days.firstOrNull { it.key == todayKey }

        // الحدث القادم: أول إمساك أو إفطار بعد الآن عبر الأيام المحفوظة
        var nextMs = -1L
        var nextIsIftar = false
        var nextDay = -1
        loop@ for (d in days.indices) {
            if (days[d].imsak > now) {
                nextMs = days[d].imsak; nextIsIftar = false; nextDay = d; break@loop
            }
            if (days[d].iftar > now) {
                nextMs = days[d].iftar; nextIsIftar = true; nextDay = d; break@loop
            }
        }

        val rToday = today?.rday ?: 0
        val rNext = if (nextDay >= 0) days[nextDay].rday else 0
        val inRamadan = nextMs > 0 && (rToday > 0 || rNext > 0)
        val ramadanDay = if (rToday > 0) rToday else rNext

        // رسالة خارج رمضان
        var message = ""
        if (!inRamadan) {
            message = when {
                days.isEmpty() || startMs == 0L -> labels["open"] ?: ""
                startMs > now -> {
                    val daysTo = daysBetween(now, startMs)
                    if (daysTo <= 1) (labels["tomorrow"] ?: "")
                    else (labels["before"] ?: "").replace("{n}", digits(daysTo, lang))
                }
                else -> labels["after"] ?: ""
            }
        }

        val launch = HomeWidgetLaunchIntent.getActivity(
            context, MainActivity::class.java, Uri.parse("nourhuda://imsakiyah")
        )

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.iftar_widget)
            views.setInt(R.id.iftar_root, "setBackgroundResource", palette.bgRes)
            views.setInt(
                R.id.iftar_root, "setLayoutDirection",
                if (lang == "ar") View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR
            )

            views.setTextViewText(R.id.iftar_title, labels["title"] ?: "")
            views.setTextColor(R.id.iftar_title, palette.accent)
            views.setTextColor(R.id.iftar_day, palette.muted)
            views.setTextColor(R.id.iftar_label, palette.text)
            views.setTextColor(R.id.iftar_dua, palette.accent)

            if (inRamadan) {
                views.setTextViewText(
                    R.id.iftar_day,
                    (labels["day"] ?: "").replace("{n}", digits(ramadanDay, lang))
                )
                views.setTextViewText(
                    R.id.iftar_label,
                    labels[if (nextIsIftar) "iftar_in" else "imsak_in"] ?: ""
                )
                views.setTextViewText(R.id.iftar_dua, labels["dua"] ?: "")
                views.setViewVisibility(R.id.iftar_dua, View.VISIBLE)

                // عدّاد تنازلي ينبض من النظام دون تحديثات (أندرويد 7 فما فوق)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    views.setChronometer(R.id.iftar_countdown, SystemClock.elapsedRealtime() + (nextMs - now), null, true)
                    views.setChronometerCountDown(R.id.iftar_countdown, true)
                    views.setTextColor(R.id.iftar_countdown, palette.text)
                    views.setViewVisibility(R.id.iftar_countdown, View.VISIBLE)
                } else {
                    views.setViewVisibility(R.id.iftar_countdown, View.GONE)
                }
            } else {
                views.setTextViewText(R.id.iftar_day, "")
                views.setTextViewText(R.id.iftar_label, message)
                views.setViewVisibility(R.id.iftar_countdown, View.GONE)
                views.setViewVisibility(R.id.iftar_dua, View.GONE)
            }

            // وقتا الإمساك والإفطار لليوم، ويُميَّز القادم منهما
            views.setTextViewText(R.id.iftar_c0_name, labels["imsak"] ?: "")
            views.setTextViewText(R.id.iftar_c1_name, labels["iftar"] ?: "")
            views.setTextViewText(R.id.iftar_c0_time, today?.imsakTxt ?: "--:--")
            views.setTextViewText(R.id.iftar_c1_time, today?.iftarTxt ?: "--:--")
            val activeImsak = inRamadan && nextDay >= 0 && days[nextDay].key == todayKey && !nextIsIftar
            val activeIftar = inRamadan && nextDay >= 0 && days[nextDay].key == todayKey && nextIsIftar
            views.setTextColor(R.id.iftar_c0_name, if (activeImsak) palette.accent else palette.muted)
            views.setTextColor(R.id.iftar_c0_time, if (activeImsak) palette.accent else palette.text)
            views.setTextColor(R.id.iftar_c1_name, if (activeIftar) palette.accent else palette.muted)
            views.setTextColor(R.id.iftar_c1_time, if (activeIftar) palette.accent else palette.text)
            views.setInt(R.id.iftar_c0_cell, "setBackgroundResource", if (activeImsak) R.drawable.widget_cell_active else 0)
            views.setInt(R.id.iftar_c1_cell, "setBackgroundResource", if (activeIftar) R.drawable.widget_cell_active else 0)

            views.setOnClickPendingIntent(R.id.iftar_root, launch)
            appWidgetManager.updateAppWidget(id, views)
        }

        // تحديث عند الحدث القادم، أو عند منتصف الليل خارج رمضان لتحديث عدد الأيام
        val triggerAt = if (inRamadan) nextMs + 1500 else nextMidnight(now) + 1500
        scheduleUpdate(context, appWidgetIds, triggerAt)
    }

    private fun scheduleUpdate(context: Context, ids: IntArray, atMs: Long) {
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, IftarWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
        }
        val pending = PendingIntent.getBroadcast(
            context, 7003, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        // تنبيه غير دقيق لا يحتاج إذناً خاصاً، ويكفي لتحديث الويدجت
        alarm.setAndAllowWhileIdle(AlarmManager.RTC, atMs, pending)
    }

    private fun nextMidnight(now: Long): Long {
        val c = Calendar.getInstance()
        c.timeInMillis = now
        c.set(Calendar.HOUR_OF_DAY, 0)
        c.set(Calendar.MINUTE, 0)
        c.set(Calendar.SECOND, 0)
        c.set(Calendar.MILLISECOND, 0)
        c.add(Calendar.DAY_OF_YEAR, 1)
        return c.timeInMillis
    }

    // عدد الأيام التقويمية بين اليوم (بداية يومه) وبداية رمضان
    private fun daysBetween(now: Long, startMs: Long): Int {
        val c = Calendar.getInstance()
        c.timeInMillis = now
        c.set(Calendar.HOUR_OF_DAY, 0)
        c.set(Calendar.MINUTE, 0)
        c.set(Calendar.SECOND, 0)
        c.set(Calendar.MILLISECOND, 0)
        return Math.round((startMs - c.timeInMillis) / 86_400_000.0).toInt()
    }

    private fun digits(n: Int, lang: String): String {
        val s = n.toString()
        if (lang != "ar") return s
        val ar = "٠١٢٣٤٥٦٧٨٩"
        return s.map { ar[it - '0'] }.joinToString("")
    }

    private fun parseLabels(json: String?): Map<String, String> {
        if (json.isNullOrEmpty()) return emptyMap()
        return try {
            val o = JSONObject(json)
            val out = HashMap<String, String>()
            for (k in o.keys()) out[k] = o.getString(k)
            out
        } catch (e: Exception) {
            emptyMap()
        }
    }

    private fun parseDays(json: String?): List<Day> {
        if (json.isNullOrEmpty()) return emptyList()
        return try {
            val a = JSONArray(json)
            List(a.length()) { idx ->
                val o = a.getJSONObject(idx)
                Day(
                    o.getString("key"),
                    o.getLong("imsak"),
                    o.getLong("iftar"),
                    o.getString("imsak_txt"),
                    o.getString("iftar_txt"),
                    o.getInt("rday")
                )
            }
        } catch (e: Exception) {
            emptyList()
        }
    }
}
