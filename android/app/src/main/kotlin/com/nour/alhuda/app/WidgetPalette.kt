package com.nour.alhuda.app

import android.graphics.Color

/** ألوان الويدجت لكل ثيم (نفس ألوان التطبيق). */
class WidgetPalette(
    val bgRes: Int,
    val text: Int,
    val muted: Int,
    val accent: Int,
) {
    companion object {
        fun of(theme: String): WidgetPalette = when (theme) {
            "dark" -> WidgetPalette(
                R.drawable.widget_bg_dark,
                Color.parseColor("#F3ECDA"), Color.parseColor("#A8A08C"), Color.parseColor("#D4B24C")
            )
            "green" -> WidgetPalette(
                R.drawable.widget_bg_green,
                Color.parseColor("#1B3A1F"), Color.parseColor("#4E6B52"), Color.parseColor("#9A7B16")
            )
            "colorful" -> WidgetPalette(
                R.drawable.widget_bg_colorful,
                Color.parseColor("#F1F5F9"), Color.parseColor("#94A3B8"), Color.parseColor("#FFD166")
            )
            else -> WidgetPalette(
                R.drawable.widget_bg_classic,
                Color.parseColor("#2E1A16"), Color.parseColor("#7A6A5E"), Color.parseColor("#B88426")
            )
        }
    }
}
