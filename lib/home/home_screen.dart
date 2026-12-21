import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:adhan/adhan.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:audioplayers/audioplayers.dart';
import '../core/db_helper.dart';
import '../core/app_localizations.dart';
import '../core/notification_service.dart';
import '../core/widget_service.dart';
import 'smart_ticker_widget.dart';
import '../settings/settings_screen.dart';
import '../azkar/asma_screen.dart';
import '../quran/khatma_screen.dart';
import '../quran/tahfeez_screen.dart';
import '../azkar/sebha_screen.dart';
import '../prayer/prayers_screen.dart';
import '../azkar/azkar_screen.dart';
import '../quran/quran_screen.dart';
import '../quran/juz_screen.dart';
import '../prayer/fasting_tracker_screen.dart';
import '../prayer/imsakiyah_screen.dart';
import '../prayer/hijri_calendar_screen.dart';
import '../prayer/qibla_screen.dart';
import '../prayer/hijri_uq.dart' as uq;
import 'home_common.dart';
import 'home_clock.dart';
import 'home_strings.dart';
import 'home_share_dialogs.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  String _dateString = "";
  String _hijriString = "";
  String displayCity = "الرياض";
  String displayCountry = "المملكة العربية السعودية";
  String _selectedClockStyle = 'digital_classic';
  final AudioPlayer _azanAudioPlayer = AudioPlayer(); // 🌟 مشغل صوت الأذان العام
  final AudioPlayer _kursyAudioPlayer = AudioPlayer(); // 🌟 صوت آية الكرسي بتحكم المستخدم (من الشريط الذكي)
  static const String _kursyAsset = 'audio/alkursy.mp3';

  // متغيرات الثيم الديناميكي للشاشة الرئيسية
  String _currentTheme = 'classic';
  Color backgroundColor = const Color(0xFFDFDCD6);
  Color cardColor = const Color(0xFFF4F3E8);
  Color shadowColor = const Color(0xFF2E1A16);
  Color primaryColor = const Color(0xFF433431);

  // الصلاة القادمة وآخر صفحة مقروءة
  String _nextPrayerKey = 'fajr';
  DateTime? _nextPrayerTime;
  int? _lastQuranPage;
  int _hijriAdj = 0;

  // 🌟 اسم الخط الموحّد للواجهة
  static const String uiFont = 'KSARegularBold';


  String _digits(int n, String lang) {
    final String s = n.toString();
    if (lang != 'ar') return s;
    const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s.split('').map((String ch) => ar[int.parse(ch)]).join();
  }

  HomePalette get _palette => HomePalette.of(_currentTheme);


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // 1. تحميل الموقع المحفوظ وثيم التطبيق
    _loadSavedLocation();
    _loadThemeSettings();
    _loadLastPage();
    _computeNextPrayer();

    // 2. جدولة أوقات الصلاة للأسبوع القادم تلقائياً عند فتح التطبيق
    NotificationService.instance.scheduleAllPrayersFromSavedLocation();
    NotificationService.instance.rescheduleAllReminders();
    _refreshHijri();
    WidgetService.updateAll();

    // طلب الإذن مسؤولية زر التفعيل في شاشة إعدادات الأذان فقط.
  }

  // 🌟 تحميل إعدادات الثيم والألوان ونمط الساعة الخاصة بالواجهة
  // المفتاح الموحّد لنمط الساعة هو 'selected_clock_style'.
  Future<void> _loadThemeSettings() async {
    final prefs = await SharedPreferences.getInstance();
    String theme = prefs.getString('app_theme') ?? 'classic';
    String clockStyle = prefs.getString('selected_clock_style') ?? 'digital_classic';

    if (mounted) {
      setState(() {
        _currentTheme = theme;
        _selectedClockStyle = clockStyle;

        if (theme == 'dark') {
          backgroundColor = const Color(0xFF121212);
          cardColor = const Color(0xFF1F1F1F);
          shadowColor = const Color(0xFF333333);
          primaryColor = const Color(0xFFCFB53B);
        } else if (theme == 'green') {
          backgroundColor = const Color(0xFFDCEFE2);
          cardColor = const Color(0xFFDDF7E9);
          shadowColor = const Color(0xFF0B3B26);
          primaryColor = const Color(0xFF2E7D4F);
        } else if (theme == 'colorful') {
          backgroundColor = const Color(0xFF0F172A);
          cardColor = const Color(0xFF1E293B);
          shadowColor = const Color(0xFF1E3A8A);
          primaryColor = const Color(0xFF1E3A8A);
        } else {
          backgroundColor = const Color(0xFFDFDCD6);
          cardColor = const Color(0xFFF4F3E8);
          shadowColor = const Color(0xFF2E1A16);
          primaryColor = const Color(0xFF433431);
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _azanAudioPlayer.dispose(); // 🌟 التخلص من مشغل صوت الأذان
    _kursyAudioPlayer.dispose(); // 🌟 التخلص من مشغل آية الكرسي
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateTime();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState appState) {
    if (appState == AppLifecycleState.resumed) {
      WidgetService.updateAll();
      _loadSavedLocation();
      _loadThemeSettings(); // تحديث الثيم ونمط الساعة عند العودة للتطبيق
      _loadLastPage();
      _computeNextPrayer();
      _refreshHijri();
    }
  }

  Future<void> _loadSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedCity = prefs.getString('selectedCity');
    String? savedCountry = prefs.getString('country');

    if (mounted) {
      setState(() {
        displayCity = savedCity ?? "الرياض";
        displayCountry = savedCountry ?? "المملكة العربية السعودية";
      });
    }
  }

  // آخر صفحة قرأها المستخدم (تحفظها شاشة المصحف تحت المفتاح last_quran_page)
  Future<void> _loadLastPage() async {
    final prefs = await SharedPreferences.getInstance();
    final int? page = prefs.getInt('last_quran_page');
    if (mounted && page != _lastQuranPage) {
      setState(() => _lastQuranPage = page);
    }
  }

  // 🌟 حساب الصلاة القادمة (نفس طريقة أم القرى المستخدمة في بقية التطبيق)
  Future<void> _computeNextPrayer() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final double lat = prefs.getDouble('latitude') ?? 24.7136;
      final double lng = prefs.getDouble('longitude') ?? 46.6753;
      final Coordinates coords = Coordinates(lat, lng);
      final CalculationParameters params = CalculationMethod.umm_al_qura.getParameters();
      final DateTime now = DateTime.now();

      List<MapEntry<String, DateTime>> forDay(DateTime day) {
        final PrayerTimes t = PrayerTimes(coords, DateComponents(day.year, day.month, day.day), params);
        return [
          MapEntry('fajr', t.fajr.toLocal()),
          MapEntry('dhuhr', t.dhuhr.toLocal()),
          MapEntry('asr', t.asr.toLocal()),
          MapEntry('maghrib', t.maghrib.toLocal()),
          MapEntry('isha', t.isha.toLocal()),
        ];
      }

      final List<MapEntry<String, DateTime>> all = [
        ...forDay(now),
        ...forDay(now.add(const Duration(days: 1))),
      ];
      final MapEntry<String, DateTime> next =
      all.firstWhere((e) => e.value.isAfter(now), orElse: () => all.last);

      if (mounted) {
        setState(() {
          _nextPrayerKey = next.key;
          _nextPrayerTime = next.value;
        });
      }
    } catch (e) {
      debugPrint("خطأ في حساب الصلاة القادمة: $e");
    }
  }

  // دالة تحديث التاريخ (الميلادي والهجري)
  // يقرأ تصحيح التاريخ الهجري من الإعدادات ثم يحدّث التاريخ المعروض
  Future<void> _refreshHijri() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int adj = prefs.getInt('hijri_adjustment_days') ?? 0;
    if (!mounted) return;
    _hijriAdj = adj;
    _updateTime();
  }

  void _updateTime() {
    if (!mounted) return;

    String localeCode = 'ar';
    try {
      final appLoc = AppLocalizations.of(context);
      if (appLoc != null) {
        localeCode = appLoc.locale.languageCode;
      }
    } catch (e) {
      localeCode = 'ar';
    }

    setState(() {
      // 1. تنسيق الميلادي حسب لغة التطبيق
      try {
        _dateString = DateFormat('dd MMMM yyyy', localeCode).format(DateTime.now());
      } catch (e) {
        _dateString = DateFormat('dd MMMM yyyy', 'en').format(DateTime.now());
      }

      // 2. تنسيق الهجري
      HijriCalendar.setLocal('ar'); // 👈 إجبار المكتبة على جلب الأسماء العربية
      var today = HijriCalendar.fromDate(DateTime.now().add(Duration(days: _hijriAdj)));

      if (localeCode == 'ar') {
        _hijriString = "${today.hDay} ${today.getLongMonthName()} ${today.hYear} هـ";
      } else {
        HijriCalendar.setLocal('en');
        _hijriString = "${today.hDay} / ${today.hMonth} / ${today.hYear} AH";
      }
    });
  }

  // فتح شاشة ثم تحديث الثيم وآخر صفحة عند العودة
  void _open(Widget destination) {
    HapticFeedback.selectionClick();
    Navigator.push(context, MaterialPageRoute(builder: (context) => destination)).then((_) {
      if (!mounted) return;
      _loadThemeSettings();
      _loadLastPage();
      _refreshHijri();
    });
  }

  // ===========================================================================
  // الواجهة
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final HomePalette p = _palette;

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover),
        ),
        Positioned.fill(child: Container(color: p.overlay)),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: HomeStarPatternPainter(p.pattern)),
            ),
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
              child: Column(
                children: [
                  HomeReveal(index: 0, child: _buildHeader(p, lang)),
                  const SizedBox(height: 16),
                  HomeReveal(index: 1, child: _buildHeroCard(p, lang)),
                  const SizedBox(height: 14),
                  HomeReveal(
                    index: 2,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 0),
                      child: SmartTickerWidget(
                        // 🌟 صوت الأذان يأتي الآن من إشعار النظام (channel: prayer_channel_v6)
                        // وهو الذي يعمل في الخلفية وفي السكون. onPlayAdhan لا يشغّل شيئاً
                        // محلياً حتى لا يصدح الصوت مرتين في آن واحد عند وصول أذان حقيقي.
                        onPlayAdhan: () {},
                        onStopAdhan: () => stopAdhanAudio(),
                        onPlayKursy: _playKursyAudio,
                        onStopKursy: _stopKursyAudio,
                        onKursyRepeatChanged: _onKursyRepeatChanged,
                        onNavigateToQuran: (page) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => QuranPageScreen(startPage: page)),
                          );
                        },
                        onNavigateToAdhkar: (category) {
                          QuranDbHelper.getAzkarByPrefix(category).then((list) {
                            if (context.mounted && list.isNotEmpty) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AzkarDetailsPage(title: category, azkarList: list),
                                ),
                              );
                            }
                          });
                        },
                        onNavigateToPrayers: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const PrayersScreen()),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  HomeReveal(index: 3, child: _buildReadCard(p, lang)),
                  const SizedBox(height: 16),
                  HomeReveal(index: 3, child: _buildRamadanBanner(p, lang)),
                  HomeReveal(
                    index: 4,
                    child: _buildMenuGrid([
                      _buildMenuTile(p, loc?.translate('quran_menu') ?? "المصحف", Icons.menu_book_rounded, const SurahIndexScreen()),
                      _buildMenuTile(p, loc?.translate('juz_menu') ?? "الأجزاء", Icons.grid_view_rounded, const JuzScreen()),
                      _buildMenuTile(p, loc?.translate('azkar_title') ?? "الأذكار", Icons.favorite_rounded, const AzkarScreen()),
                      _buildMenuTile(p, loc?.translate('sebha_title') ?? "السبحة", Icons.fingerprint_rounded, const SebhaScreen()),
                      _buildMenuTile(p, loc?.translate('prayer_times_title') ?? "المواقيت", Icons.mosque_rounded, const PrayersScreen()),
                      _buildMenuTile(p, homeExtraTitle(lang, 'imsakiyah'), Icons.nightlight_round, const ImsakiyahScreen()),
                      _buildMenuTile(p, homeExtraTitle(lang, 'fasting'), Icons.event_available_rounded, const FastingTrackerScreen()),
                      _buildMenuTile(p, homeExtraTitle(lang, 'hijri'), Icons.calendar_month_rounded, const HijriCalendarScreen()),
                      _buildMenuTile(p, homeExtraTitle(lang, 'qibla'), Icons.explore_rounded, const QiblaScreen()),
                      _buildMenuTile(p, Localizations.localeOf(context).languageCode == 'ar' ? 'الختمة' : 'Khatma', Icons.auto_stories_rounded, const KhatmaScreen()),
                      _buildMenuTile(p, Localizations.localeOf(context).languageCode == 'ar' ? 'التحفيظ' : 'Memorize', Icons.psychology_rounded, const TahfeezScreen()),
                      _buildMenuTile(p, Localizations.localeOf(context).languageCode == 'ar' ? 'أسماء الله' : 'Names of Allah', Icons.auto_awesome_rounded, const AsmaScreen()),
                      _buildMenuTile(p, loc?.translate('settings') ?? "الإعدادات", Icons.settings_rounded, const SettingsScreen()),
                    ]),
                  ),
                  const SizedBox(height: 22),
                  HomeReveal(index: 5, child: _buildFooter(p, lang)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }


  // شريط رمضان: يظهر قبل رمضان بـ 45 يوماً وطوال الشهر، ويفتح الإمساكية
  Widget _buildRamadanBanner(HomePalette p, String lang) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day).add(Duration(days: _hijriAdj));
    final hj = uq.HijriUq.fromGregorian(today);
    if (hj == null) return const SizedBox.shrink();

    final Map<String, String> t = kHomeRamadanTexts[lang] ?? kHomeRamadanTexts['ar']!;
    String headline;
    if (hj.month == 9) {
      headline = t['day']!.replaceAll('{n}', uq.HijriUq.digits(hj.day, lang));
    } else {
      final int year = hj.month < 9 ? hj.year : hj.year + 1;
      if (!uq.HijriUq.supports(year)) return const SizedBox.shrink();
      final int daysTo = uq.HijriUq.toGregorian(year, 9, 1).difference(today).inDays;
      if (daysTo > 45) return const SizedBox.shrink();
      headline = daysTo <= 1 ? t['tomorrow']! : t['in_days']!.replaceAll('{n}', uq.HijriUq.digits(daysTo, lang));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ImsakiyahScreen())),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [p.heroA, p.heroB], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: p.gold.withValues(alpha: 0.75), width: 1.4),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), offset: const Offset(0, 4), blurRadius: 10)],
            ),
            child: Row(
              children: [
                const Icon(Icons.nightlight_round, color: Color(0xFFFFE082), size: 34),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        headline,
                        style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        t['open']!,
                        style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 12, color: Color(0xFFFFE082)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left_rounded, color: Color(0xFFFFE082), size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // رأس الشاشة: الموقع + البسملة + اسم التطبيق + فاصل زخرفي
  Widget _buildHeader(HomePalette p, String lang) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: p.tileA.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on_rounded, size: 15, color: p.gold),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  "$displayCity، $displayCountry",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: uiFont, fontSize: 11.5, color: p.text, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(bounds),
          child: const Text(
            ":",
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'BesmallahFont', fontSize: 46, color: Colors.white, height: 0.9),
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(bounds),
          child: const Text(
            "نُورُ الْهُدَى",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'ZakhrfaOutline',
              fontSize: 36,
              color: Colors.white,
              height: 1.25,
              shadows: [Shadow(color: Color(0x55000000), offset: Offset(0, 2), blurRadius: 3)],
            ),
          ),
        ),
        const SizedBox(height: 6),
        _buildOrnamentDivider(p),
      ],
    );
  }

  Widget _buildOrnamentDivider(HomePalette p) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1.3,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.0), p.gold.withValues(alpha: 0.8)]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 20, color: p.gold, height: 1.0)),
        ),
        Expanded(
          child: Container(
            height: 1.3,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.8), p.gold.withValues(alpha: 0.0)]),
            ),
          ),
        ),
      ],
    );
  }

  // البطاقة الرئيسية: التاريخ + الساعة + الصلاة القادمة بعدّاد تنازلي
  Widget _buildHeroCard(HomePalette p, String lang) {
    final Map<String, String> t = homeTr(lang);
    final DateTime? next = _nextPrayerTime;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [p.heroA, p.heroB],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: kHomeHeroGold.withValues(alpha: 0.65), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.28), offset: const Offset(0, 10), blurRadius: 22),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Stack(
          children: [
            Positioned(
              left: -24,
              top: -30,
              child: Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 130, height: 1.0, color: kHomeHeroGold.withValues(alpha: 0.07))),
            ),
            Positioned(
              right: -20,
              bottom: -34,
              child: Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 110, height: 1.0, color: kHomeHeroGold.withValues(alpha: 0.05))),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _hijriString,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontFamily: 'Zakhrfa', fontSize: 17, color: kHomeHeroGold, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _dateString,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontFamily: uiFont, fontSize: 12, color: kHomeHeroMuted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      // الساعة الرقمية (ضغطة: ساعة تناظرية، ضغطتان: التصميم الملكي)
                      GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return FloatingClockDialogContent(initialStyle: _selectedClockStyle, clockVariant: 1);
                            },
                          );
                        },
                        onDoubleTap: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return FloatingClockDialogContent(initialStyle: _selectedClockStyle, clockVariant: 2);
                            },
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: kHomeHeroGold.withValues(alpha: 0.35)),
                          ),
                          child: const HomeLiveClock(
                            style: TextStyle(fontFamily: 'KSAfont1', fontSize: 17, color: kHomeHeroText, letterSpacing: 0.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [kHomeHeroGold.withValues(alpha: 0.0), kHomeHeroGold.withValues(alpha: 0.55), kHomeHeroGold.withValues(alpha: 0.0)],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Icon(Icons.mosque_rounded, color: Color(0xFF3E2A12), size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t['next_prayer']!, style: const TextStyle(fontFamily: uiFont, fontSize: 11.5, color: kHomeHeroMuted)),
                            Text(
                              t[_nextPrayerKey] ?? '',
                              style: const TextStyle(fontFamily: 'Zakhrfa', fontSize: 22, color: kHomeHeroText, fontWeight: FontWeight.bold, height: 1.2),
                            ),
                          ],
                        ),
                      ),
                      if (next != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            HomeCountdownText(
                              target: next,
                              onReached: _computeNextPrayer,
                              style: const TextStyle(fontFamily: 'KSAfont1', fontSize: 22, color: kHomeHeroGold, letterSpacing: 1.0),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormat('hh:mm a', 'en').format(next),
                              style: const TextStyle(fontFamily: uiFont, fontSize: 11.5, color: kHomeHeroMuted),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // بطاقة تابع القراءة (أو ابدأ القراءة إن لم يقرأ بعد)
  Widget _buildReadCard(HomePalette p, String lang) {
    final Map<String, String> t = homeTr(lang);
    final int? page = _lastQuranPage;
    final bool hasPage = page != null && page >= 1 && page <= 604;

    String subtitle = t['read_start_sub']!;
    if (hasPage) {
      final int juz = page < 22 ? 1 : math.min(30, ((page - 2) ~/ 20) + 1);
      subtitle = t['read_sub']!
          .replaceAll('{p}', _digits(page, lang))
          .replaceAll('{j}', _digits(juz, lang));
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _open(QuranPageScreen(startPage: hasPage ? page : 1)),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: p.gold.withValues(alpha: 0.7), width: 1.4),
            boxShadow: [
              BoxShadow(color: p.gold.withValues(alpha: 0.18), offset: const Offset(0, 5), blurRadius: 12),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(Icons.auto_stories_rounded, color: Color(0xFF3E2A12), size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasPage ? t['read_continue']! : t['read_start']!,
                      style: TextStyle(fontFamily: 'Zakhrfa', fontSize: 19, color: p.text, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyle(fontFamily: uiFont, fontSize: 12, color: p.muted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_left_rounded, color: p.gold, size: 30),
            ],
          ),
        ),
      ),
    );
  }

  // بلاطة القائمة: ميدالية ذهبية للأيقونة + العنوان
  // شبكة البلاطات بثلاثة أعمدة، والصف الأخير الناقص يتوسّط الشاشة (فيبقى المظهر متوازناً مهما كان عدد البلاطات)
  Widget _buildMenuGrid(List<Widget> tiles) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double spacing = 12;
        const double aspectRatio = 0.92;
        final double w = (constraints.maxWidth - spacing * 2) / 3;
        final double h = w / aspectRatio;
        final List<Widget> rows = [];
        for (int i = 0; i < tiles.length; i += 3) {
          final List<Widget> row = [];
          for (int j = i; j < i + 3 && j < tiles.length; j++) {
            if (row.isNotEmpty) row.add(const SizedBox(width: spacing));
            row.add(SizedBox(width: w, height: h, child: tiles[j]));
          }
          if (rows.isNotEmpty) rows.add(const SizedBox(height: spacing));
          rows.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: row));
        }
        return Column(children: rows);
      },
    );
  }

  Widget _buildMenuTile(HomePalette p, String title, IconData icon, Widget destination) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _open(destination),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.10), offset: const Offset(0, 4), blurRadius: 8),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(icon, color: const Color(0xFF3E2A12), size: 28),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: TextStyle(fontFamily: uiFont, fontSize: 14, fontWeight: FontWeight.bold, color: p.text),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // أسفل الشاشة: زرا المشاركة والتواصل + آية السكينة
  Widget _buildFooter(HomePalette p, String lang) {
    final Map<String, String> t = homeTr(lang);

    Widget chip(IconData icon, Color iconColor, String label, VoidCallback onTap) {
      return Expanded(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: onTap,
            child: Ink(
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
              decoration: BoxDecoration(
                color: p.tileA.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: p.gold.withValues(alpha: 0.45), width: 1.2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: iconColor, size: 20),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: uiFont, fontSize: 13, fontWeight: FontWeight.bold, color: p.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            chip(Icons.chat_rounded, const Color(0xFF25D366), t['share']!, () => showHomeFastWhatsApp(context, backgroundColor: backgroundColor, cardColor: cardColor, shadowColor: shadowColor)),
            const SizedBox(width: 12),
            chip(Icons.facebook_rounded, const Color(0xFF1877F2), t['contact']!, () => showHomeFastMessenger(context, backgroundColor: backgroundColor, cardColor: cardColor, shadowColor: shadowColor)),
          ],
        ),
        const SizedBox(height: 18),
        _buildOrnamentDivider(p),
        const SizedBox(height: 8),
        Text(
          t['verse']!,
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 17, color: p.muted, height: 1.6),
        ),
      ],
    );
  }

  // 🌟 دالة إيقاف الأذان رسمياً
  Future<void> stopAdhanAudio() async {
    await _azanAudioPlayer.stop();
    debugPrint("تم إيقاف صوت الأذان");
  }

  // 🌟 آية الكرسي: يشغّلها المستخدم من أيقونة الصوت في الشريط الذكي
  Future<void> _playKursyAudio(bool repeat) async {
    try {
      await _kursyAudioPlayer.stop();
      await _kursyAudioPlayer.setReleaseMode(repeat ? ReleaseMode.loop : ReleaseMode.stop);
      await _kursyAudioPlayer.play(AssetSource(_kursyAsset));
    } catch (e) {
      debugPrint("خطأ في تشغيل صوت آية الكرسي: $e");
    }
  }

  Future<void> _stopKursyAudio() async {
    try {
      await _kursyAudioPlayer.stop();
    } catch (e) {
      debugPrint("خطأ في إيقاف صوت آية الكرسي: $e");
    }
  }

  void _onKursyRepeatChanged(bool repeat) {
    _kursyAudioPlayer.setReleaseMode(repeat ? ReleaseMode.loop : ReleaseMode.stop);
  }


}