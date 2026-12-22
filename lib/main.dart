import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/db_helper.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/app_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/notification_service.dart';
import 'home/home_screen.dart';
import 'home/language_selection_screen.dart';
import 'prayer/prayers_screen.dart'; // 👈 ضروري لتعريف المسار
import 'quran/quran_screen.dart';   // 👈 ضروري لتعريف المسار
import 'core/widget_service.dart';
import 'package:home_widget/home_widget.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Uri? initialWidgetUri;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sw = Stopwatch()..start();

  // التهيئات مستقلة عن بعضها فنشغّلها معاً بدل الانتظار واحدة بعد الأخرى
  Future<void> safe(String name, Future<void> Function() job) async {
    try {
      await job();
      debugPrint('STARTUP: $name ${sw.elapsedMilliseconds}ms');
    } catch (e, st) {
      debugPrint("❌ خطأ أثناء تهيئة $name: $e\n$st");
    }
  }

  await Future.wait([
    safe('dates', () => initializeDateFormatting('ar', null)),
    safe('quranDb', () => QuranDbHelper.initAllDatabases()),
    safe('notifications', () async {
      await NotificationService.instance.initialize();
      await NotificationService.instance.createChannels();
    }),
    safe('widgetLaunch', () async {
      initialWidgetUri = await HomeWidget.initiallyLaunchedFromHomeWidget();
    }),
  ]);
  debugPrint('STARTUP: ready ${sw.elapsedMilliseconds}ms');
  runApp(const NourAlHudaApp());

  // 🌟 الجدولة والمهام الثقيلة تعمل بعد رسم أول شاشة (بتأخير ثوانٍ) كي لا تنافس الواجهة
  Future.delayed(const Duration(seconds: 3), () {
    NotificationService.instance.scheduleAyatKursyAlarm();
    NotificationService.instance.scheduleAllPrayersFromSavedLocation();
    // تجديد التذكيرات (السحور والأذكار وآية اليوم والعيد...) حتى لا تنتهي نافذة الثلاثين يوماً
    NotificationService.instance.rescheduleAllReminders();
  });
}

class NourAlHudaApp extends StatefulWidget {
  const NourAlHudaApp({super.key});

  static void setTheme(BuildContext context, String themeName) {
    _NourAlHudaAppState? state = context.findAncestorStateOfType<_NourAlHudaAppState>();
    state?.changeTheme(themeName);
  }

  static void setLocale(BuildContext context, Locale newLocale) {
    _NourAlHudaAppState? state = context.findAncestorStateOfType<_NourAlHudaAppState>();
    state?.changeLanguage(newLocale);
  }

  @override
  State<NourAlHudaApp> createState() => _NourAlHudaAppState();
}

class _NourAlHudaAppState extends State<NourAlHudaApp> {
  Locale? _locale = const Locale('ar');
  bool _isFirstLaunch = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkFirstLaunchAndLanguage();
  }

  Future<void> _checkFirstLaunchAndLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    String? langCode = prefs.getString('selected_language');
    // إن كانت اللغة محفوظة سابقاً فليس تشغيلاً أول (حتى لو لم تُحفظ قيمة is_first_launch)
    bool isFirst = (prefs.getBool('is_first_launch') ?? true) && langCode == null;

    if (mounted) {
      setState(() {
        _isFirstLaunch = isFirst;
        if (langCode != null) {
          _locale = Locale(langCode);
        }
        _isLoading = false;
      });

      // تهيئة الويدجت بعد ظهور الواجهة الرئيسية
      // تهيئة مستمع الويدجت فوراً، وتحديث البيانات في الخلفية
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetService.init();
      });
      Future.microtask(() => WidgetService.updateAll());
    }
  }

  void changeTheme(String themeName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme', themeName);
    await WidgetService.updateAll();
    if (mounted) setState(() {});
  }

  void changeLanguage(Locale newLocale) async {
    setState(() {
      _locale = newLocale;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', newLocale.languageCode);
    await prefs.setBool('is_first_launch', false);
    await WidgetService.updateAll();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFFF4F3E8),
          body: const Center(
            child: CircularProgressIndicator(color: Color(0xFF2E1A16)),
          ),
        ),
      );
    }

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'نور الهدى',
      theme: ThemeData(primarySwatch: Colors.brown),
      locale: _locale,
      supportedLocales: const [
        Locale('ar', ''),
        Locale('en', ''),
        Locale('fr', ''),
        Locale('hi', ''),
      ],
      localizationsDelegates: const [
        appLocalizationsDelegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // 🌟 المسارات آمنة ومعرفة لمنع أي كراش عند الضغط على الإشعارات
      routes: {
        '/prayers_screen': (context) => const PrayersScreen(),
        '/quran_screen': (context) => const QuranPageScreen(startPage: 1),
      },
      builder: (context, child) {
        final bool isRtl = _locale?.languageCode == 'ar';
        return Directionality(
          textDirection: isRtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          child: child!,
        );
      },
      home: _isFirstLaunch ? const LanguageSelectionScreen() : const HomeScreen(),
    );
  }
}