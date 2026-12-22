import 'dart:convert';

import 'package:adhan/adhan.dart';

import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../azkar/azkar_screen.dart';
import '../../main.dart'; // navigatorKey
import '../../prayer/hijri_uq.dart';
import '../../prayer/imsakiyah_screen.dart';
import '../../prayer/prayers_screen.dart';

/// يكتب بيانات المواقيت والأذكار لويدجت أندرويد، ويطلب تحديثه، ويعالج الضغط عليه.
class WidgetService {
  WidgetService._();

  static const String _prayerProvider = 'com.nour.alhuda.app.PrayerWidgetProvider';
  static const String _azkarProvider = 'com.nour.alhuda.app.AzkarWidgetProvider';
  static const String _iftarProvider = 'com.nour.alhuda.app.IftarWidgetProvider';
  static Uri? _lastHandledUri;
  static DateTime? _lastHandledAt;
  static String? _activeWidgetRoute;

  // أذكار قصيرة مشهورة تدور في ويدجت الأذكار
  static const List<String> _azkar = [
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
    'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
    'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
    'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
    'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا',
    'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
    'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
    'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ',
    'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ',
    'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ',
    'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
    'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
  ];

  static const Map<String, List<String>> _names = {
    'ar': ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء'],
    'en': ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'],
    'fr': ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Icha'],
    'hi': ['फ़ज्र', 'ज़ुहर', 'असर', 'मग़रिब', 'इशा'],
  };
  static const Map<String, String> _nextLabel = {
    'ar': 'الصلاة القادمة',
    'en': 'Next prayer',
    'fr': 'Prochaine prière',
    'hi': 'अगली नमाज़',
  };
  static const Map<String, String> _openApp = {
    'ar': 'افتح التطبيق لتحديث المواقيت',
    'en': 'Open the app to refresh times',
    'fr': 'Ouvrez l\'application pour actualiser',
    'hi': 'समय अपडेट करने के लिए ऐप खोलें',
  };
  static const Map<String, String> _azkarTitle = {
    'ar': 'ذِكْرٌ وَدُعَاء',
    'en': 'Dhikr',
    'fr': 'Invocation',
    'hi': 'ज़िक्र',
  };

  // ---------------------------------------------------------------------------
  // التهيئة: مستمعو الضغط على الويدجت
  // ---------------------------------------------------------------------------
// ---------------------------------------------------------------------------
  // التهيئة: مستمعو الضغط على الويدجت
  // ---------------------------------------------------------------------------
  static Future<void> init() async {
    try {
      final Uri? launched =
          initialWidgetUri ?? await HomeWidget.initiallyLaunchedFromHomeWidget();
      initialWidgetUri = null;
      if (launched != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleUri(launched, 0, true);
        });
      }
      HomeWidget.widgetClicked.listen((Uri? uri) {
        if (uri == null) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleUri(uri, 0, false);
        });
      });
    } catch (e) {
      debugPrint('تعذّر تهيئة مستمع الويدجت: $e');
    }
  }

  static void _handleUri(Uri? uri, [int attempt = 0, bool instant = false]) {
    if (uri == null) return;

    final DateTime now = DateTime.now();
    if (_lastHandledUri?.toString() == uri.toString() &&
        _lastHandledAt != null &&
        now.difference(_lastHandledAt!).inMilliseconds < 1500) {
      return;
    }

    final NavigatorState? nav = navigatorKey.currentState;
    if (nav == null) {
      if (attempt < 60) {
        Future.delayed(
          const Duration(milliseconds: 100),
              () => _handleUri(uri, attempt + 1, instant),
        );
      }
      return;
    }

    Widget? screen;
    String? routeName;
    switch (uri.host) {
      case 'prayers':
        screen = const PrayersScreen();
        routeName = '/widget_prayers';
        break;
      case 'azkar':
        screen = const AzkarScreen();
        routeName = '/widget_azkar';
        break;
      case 'imsakiyah':
        screen = const ImsakiyahScreen();
        routeName = '/widget_imsakiyah';
        break;
    }
    if (screen == null || routeName == null) return;
    if (_activeWidgetRoute == routeName) return;

    _lastHandledUri = uri;
    _lastHandledAt = now;
    _activeWidgetRoute = routeName;

    final Widget target = screen;
    final Route<void> route = instant
        ? PageRouteBuilder<void>(
      settings: RouteSettings(name: routeName),
      pageBuilder: (context, animation, secondaryAnimation) => target,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    )
        : MaterialPageRoute<void>(
      settings: RouteSettings(name: routeName),
      builder: (_) => target,
    );

    nav.push(route).whenComplete(() {
      if (_activeWidgetRoute == routeName) {
        _activeWidgetRoute = null;
      }
    });
  }

  // ---------------------------------------------------------------------------
  // تحديث البيانات والويدجت (استدعِها عند فتح التطبيق وعند حفظ الإعدادات)
  // ---------------------------------------------------------------------------
  static Future<void> updateAll() async {
    try {
      await _savePrayerData();
      await _saveAzkarData();
      await _saveIftarData();
      await HomeWidget.updateWidget(qualifiedAndroidName: _prayerProvider);
      await HomeWidget.updateWidget(qualifiedAndroidName: _azkarProvider);
      await HomeWidget.updateWidget(qualifiedAndroidName: _iftarProvider);
    } catch (e) {
      debugPrint('تعذّر تحديث الويدجت: $e');
    }
  }

  static String _fmt(DateTime t, String lang) {
    final int h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final String m = t.minute.toString().padLeft(2, '0');
    final String suffix = t.hour < 12 ? (lang == 'ar' ? 'ص' : 'AM') : (lang == 'ar' ? 'م' : 'PM');
    return '$h:$m $suffix';
  }

  static String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static Future<void> _savePrayerData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final double lat = prefs.getDouble('latitude') ?? 24.7136;
    final double lng = prefs.getDouble('longitude') ?? 46.6753;
    final String city = prefs.getString('selectedCity') ?? 'الرياض';
    final String lang = prefs.getString('selected_language') ?? 'ar';
    final String theme = prefs.getString('app_theme') ?? 'classic';

    final Coordinates coordinates = Coordinates(lat, lng);
    final CalculationParameters params = CalculationMethod.umm_al_qura.getParameters();

    // اليوم + ستة أيام قادمة: يكفي الويدجت أسبوعاً دون فتح التطبيق
    final DateTime today = DateTime.now();
    final List<Map<String, dynamic>> days = [];
    for (int i = 0; i < 7; i++) {
      final DateTime d = today.add(Duration(days: i));
      final PrayerTimes pt = PrayerTimes(coordinates, DateComponents(d.year, d.month, d.day), params);
      final List<DateTime> times = [pt.fajr, pt.dhuhr, pt.asr, pt.maghrib, pt.isha];
      days.add({
        'key': _dayKey(d),
        'ms': times.map((t) => t.millisecondsSinceEpoch).toList(),
        'txt': times.map((t) => _fmt(t, lang)).toList(),
      });
    }

    // التاريخ الهجري لليوم فقط (يُعرض إن طابق تاريخ اليوم وقت التحديث)
    HijriCalendar.setLocal(lang == 'ar' ? 'ar' : 'en');
    final int hijriAdj = prefs.getInt('hijri_adjustment_days') ?? 0;
    final HijriCalendar h = HijriCalendar.fromDate(today.add(Duration(days: hijriAdj)));
    final String hijriText = lang == 'ar'
        ? '${h.hDay} ${h.getLongMonthName()} ${h.hYear}'
        : '${h.hDay} ${h.getLongMonthName()} ${h.hYear} AH';

    await HomeWidget.saveWidgetData<String>('w_city', city);
    await HomeWidget.saveWidgetData<String>('w_lang', lang);
    await HomeWidget.saveWidgetData<String>('w_theme', theme);
    await HomeWidget.saveWidgetData<String>('w_names', jsonEncode(_names[lang] ?? _names['ar']!));
    await HomeWidget.saveWidgetData<String>('w_next_label', _nextLabel[lang] ?? _nextLabel['ar']!);
    await HomeWidget.saveWidgetData<String>('w_open_app', _openApp[lang] ?? _openApp['ar']!);
    await HomeWidget.saveWidgetData<String>('w_days', jsonEncode(days));
    await HomeWidget.saveWidgetData<String>('w_hijri', hijriText);
    await HomeWidget.saveWidgetData<String>('w_hijri_key', _dayKey(today));
  }

  // ---------------------------------------------------------------------------
  // ويدجت الإفطار: عدّاد الإمساك والإفطار في رمضان، وعدّاد أيام لبدء رمضان قبله
  // ---------------------------------------------------------------------------
  static const Map<String, Map<String, String>> _iftarTexts = {
    'ar': {
      'title': 'رمضان',
      'day': 'اليوم {n} من رمضان',
      'imsak_in': 'الإمساك بعد',
      'iftar_in': 'الإفطار بعد',
      'imsak': 'الإمساك',
      'iftar': 'الإفطار',
      'before': 'يبدأ رمضان بعد {n} يوماً',
      'tomorrow': 'يبدأ رمضان غداً بإذن الله',
      'after': 'تقبّل الله طاعاتكم',
      'open': 'افتح التطبيق لتحديث الأوقات',
    },
    'en': {
      'title': 'Ramadan',
      'day': 'Day {n} of Ramadan',
      'imsak_in': 'Imsak in',
      'iftar_in': 'Iftar in',
      'imsak': 'Imsak',
      'iftar': 'Iftar',
      'before': 'Ramadan starts in {n} days',
      'tomorrow': 'Ramadan starts tomorrow, God willing',
      'after': 'May Allah accept your worship',
      'open': 'Open the app to refresh times',
    },
    'fr': {
      'title': 'Ramadan',
      'day': 'Jour {n} du Ramadan',
      'imsak_in': 'Imsak dans',
      'iftar_in': 'Iftar dans',
      'imsak': 'Imsak',
      'iftar': 'Iftar',
      'before': 'Le Ramadan commence dans {n} jours',
      'tomorrow': 'Le Ramadan commence demain',
      'after': 'Qu\'Allah accepte vos adorations',
      'open': 'Ouvrez l\'application pour actualiser',
    },
    'hi': {
      'title': 'रमज़ान',
      'day': 'रमज़ान का दिन {n}',
      'imsak_in': 'इम्साक में',
      'iftar_in': 'इफ़्तार में',
      'imsak': 'इम्साक',
      'iftar': 'इफ़्तार',
      'before': 'रमज़ान {n} दिन में शुरू होगा',
      'tomorrow': 'रमज़ान कल से शुरू',
      'after': 'अल्लाह आपकी इबादत क़ुबूल करे',
      'open': 'समय अपडेट करने के लिए ऐप खोलें',
    },
  };

  // دعاء الإفطار (ذهب الظمأ...) يُعرض بالعربية في كل اللغات
  static const String _iftarDua = 'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ';

  static Future<void> _saveIftarData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final double lat = prefs.getDouble('latitude') ?? 24.7136;
    final double lng = prefs.getDouble('longitude') ?? 46.6753;
    final String lang = prefs.getString('selected_language') ?? 'ar';
    final String theme = prefs.getString('app_theme') ?? 'classic';

    final Coordinates coordinates = Coordinates(lat, lng);
    final CalculationParameters params = CalculationMethod.umm_al_qura.getParameters();

    // الإمساك قبل الفجر بعشر دقائق (كما في الإمساكية). نحفظ ثمانية أيام.
    final DateTime today = DateTime.now();
    final List<Map<String, dynamic>> days = [];
    for (int i = 0; i < 8; i++) {
      final DateTime d = today.add(Duration(days: i));
      final PrayerTimes pt = PrayerTimes(coordinates, DateComponents(d.year, d.month, d.day), params);
      final DateTime imsak = pt.fajr.subtract(const Duration(minutes: 10));
      final HijriDate? h = HijriUq.fromGregorian(DateTime(d.year, d.month, d.day));
      days.add({
        'key': _dayKey(d),
        'imsak': imsak.millisecondsSinceEpoch,
        'iftar': pt.maghrib.millisecondsSinceEpoch,
        'imsak_txt': _fmt(imsak, lang),
        'iftar_txt': _fmt(pt.maghrib, lang),
        'rday': (h != null && h.month == 9) ? h.day : 0,
      });
    }

    // بداية رمضان القادم (أو الحالي)
    final HijriDate? hj = HijriUq.fromGregorian(DateTime(today.year, today.month, today.day));
    int year = hj?.year ?? 1448;
    if (hj != null && hj.month >= 10) year += 1;
    if (!HijriUq.supports(year)) year = HijriUq.lastYear;
    final DateTime start = HijriUq.toGregorian(year, 9, 1);

    final Map<String, String> labels = Map<String, String>.from(_iftarTexts[lang] ?? _iftarTexts['ar']!);
    labels['dua'] = _iftarDua;

    await HomeWidget.saveWidgetData<String>('w_theme', theme);
    await HomeWidget.saveWidgetData<String>('w_lang', lang);
    await HomeWidget.saveWidgetData<String>('w_iftar_days', jsonEncode(days));
    await HomeWidget.saveWidgetData<String>('w_iftar_start_ms', DateTime(start.year, start.month, start.day).millisecondsSinceEpoch.toString());
    await HomeWidget.saveWidgetData<String>('w_iftar_labels', jsonEncode(labels));
  }

  static Future<void> _saveAzkarData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String lang = prefs.getString('selected_language') ?? 'ar';
    final String theme = prefs.getString('app_theme') ?? 'classic';
    await HomeWidget.saveWidgetData<String>('w_azkar', jsonEncode(_azkar));
    await HomeWidget.saveWidgetData<String>('w_azkar_title', _azkarTitle[lang] ?? _azkarTitle['ar']!);
    await HomeWidget.saveWidgetData<String>('w_theme', theme);
  }

  // ---------------------------------------------------------------------------
  // إضافة الويدجت للشاشة الرئيسية بزر من الإعدادات (أندرويد 8 فما فوق)
  // ---------------------------------------------------------------------------
  static Future<bool> canPin() async {
    try {
      return await HomeWidget.isRequestPinWidgetSupported() ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> pinPrayerWidget() => HomeWidget.requestPinWidget(qualifiedAndroidName: _prayerProvider);
  static Future<void> pinAzkarWidget() => HomeWidget.requestPinWidget(qualifiedAndroidName: _azkarProvider);
  static Future<void> pinIftarWidget() => HomeWidget.requestPinWidget(qualifiedAndroidName: _iftarProvider);
}