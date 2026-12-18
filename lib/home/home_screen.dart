import '../quran/tahfeez_screen.dart';
import '../azkar/asma_screen.dart';
import '../quran/khatma_screen.dart';
import '../core/widget_service.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:adhan/adhan.dart';
import '../core/db_helper.dart';
import '../core/app_localizations.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:url_launcher/url_launcher.dart';
import 'smart_ticker_widget.dart';
import '../settings/settings_screen.dart';
import '../core/notification_service.dart';
import 'dart:math' as math;
import '../azkar/sebha_screen.dart';
import '../prayer/prayers_screen.dart';
import '../azkar/azkar_screen.dart';
import '../quran/quran_screen.dart';
import '../quran/juz_screen.dart';
import '../prayer/imsakiyah_screen.dart';
import '../prayer/hijri_calendar_screen.dart';
import '../prayer/qibla_screen.dart';
import '../prayer/hijri_uq.dart' as uq;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// ألوان الشاشة الرئيسية لكل ثيم
class _HomePalette {
  final Color overlay;     // طبقة فوق صورة الخلفية
  final Color pattern;     // لون الزخرفة الهندسية الباهتة
  final Color heroA;       // تدرج البطاقة الرئيسية
  final Color heroB;
  final Color gold;        // ذهبي للعناصر على الخلفيات الفاتحة/الداكنة
  final Color tileA;       // تدرج البلاطات
  final Color tileB;
  final Color text;
  final Color muted;

  const _HomePalette({
    required this.overlay,
    required this.pattern,
    required this.heroA,
    required this.heroB,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });
}

// ألوان ثابتة داخل البطاقة الرئيسية (خلفيتها داكنة في كل الثيمات)
const Color _heroGold = Color(0xFFFFD76A);
const Color _heroText = Color(0xFFFFF4D6);
const Color _heroMuted = Color(0xB3FFF4D6);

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

  static const Map<String, Map<String, String>> _texts = {
    'ar': {
      'next_prayer': 'الصلاة القادمة',
      'read_continue': 'تابع القراءة',
      'read_start': 'ابدأ القراءة',
      'read_sub': 'صفحة {p} · الجزء {j}',
      'read_start_sub': 'افتح المصحف الشريف',
      'share': 'انشر الخير',
      'contact': 'تواصل معنا',
      'verse': 'ألا بذكر الله تطمئن القلوب',
      'fajr': 'الفجر',
      'dhuhr': 'الظهر',
      'asr': 'العصر',
      'maghrib': 'المغرب',
      'isha': 'العشاء',
    },
    'en': {
      'next_prayer': 'Next prayer',
      'read_continue': 'Continue reading',
      'read_start': 'Start reading',
      'read_sub': 'Page {p} · Juz {j}',
      'read_start_sub': 'Open the Holy Quran',
      'share': 'Share the good',
      'contact': 'Contact us',
      'verse': 'Verily, in the remembrance of Allah do hearts find rest',
      'fajr': 'Fajr',
      'dhuhr': 'Dhuhr',
      'asr': 'Asr',
      'maghrib': 'Maghrib',
      'isha': 'Isha',
    },
    'fr': {
      'next_prayer': 'Prochaine prière',
      'read_continue': 'Continuer la lecture',
      'read_start': 'Commencer la lecture',
      'read_sub': 'Page {p} · Juz {j}',
      'read_start_sub': 'Ouvrir le Saint Coran',
      'share': 'Partager le bien',
      'contact': 'Nous contacter',
      'verse': "C'est par l'évocation d'Allah que les cœurs se tranquillisent",
      'fajr': 'Fajr',
      'dhuhr': 'Dhuhr',
      'asr': 'Asr',
      'maghrib': 'Maghrib',
      'isha': 'Isha',
    },
    'hi': {
      'next_prayer': 'अगली नमाज़',
      'read_continue': 'पढ़ना जारी रखें',
      'read_start': 'पढ़ना शुरू करें',
      'read_sub': 'पृष्ठ {p} · पारा {j}',
      'read_start_sub': 'पवित्र क़ुरआन खोलें',
      'share': 'भलाई फैलाएँ',
      'contact': 'हमसे संपर्क करें',
      'verse': 'सुनो! अल्लाह के ज़िक्र से ही दिलों को सुकून मिलता है',
      'fajr': 'फ़ज्र',
      'dhuhr': 'ज़ुहर',
      'asr': 'अस्र',
      'maghrib': 'मग़रिब',
      'isha': 'इशा',
    },
  };

  Map<String, String> _tr(String lang) => _texts[lang] ?? _texts['ar']!;

  String _digits(int n, String lang) {
    final String s = n.toString();
    if (lang != 'ar') return s;
    const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s.split('').map((String ch) => ar[int.parse(ch)]).join();
  }

  _HomePalette get _palette {
    switch (_currentTheme) {
      case 'dark':
        return const _HomePalette(
          overlay: Color(0xEB101010),
          pattern: Color(0x14D4B24C),
          heroA: Color(0xFF2B2B2B),
          heroB: Color(0xFF141414),
          gold: Color(0xFFD4B24C),
          tileA: Color(0xFF262626),
          tileB: Color(0xFF1A1A1A),
          text: Color(0xFFF3ECDA),
          muted: Color(0xFFA8A08C),
        );
      case 'green':
        return const _HomePalette(
          overlay: Color(0xD9E8F5E9),
          pattern: Color(0x1A1B5E20),
          heroA: Color(0xFF1F6B27),
          heroB: Color(0xFF0B3010),
          gold: Color(0xFF9A7B16),
          tileA: Color(0xFFFFFFFF),
          tileB: Color(0xFFEAF5EA),
          text: Color(0xFF1B3A1F),
          muted: Color(0xFF4E6B52),
        );
      case 'colorful':
        return const _HomePalette(
          overlay: Color(0xEB0F172A),
          pattern: Color(0x14FFD166),
          heroA: Color(0xFF1E3A8A),
          heroB: Color(0xFF0B1B4D),
          gold: Color(0xFFFFD166),
          tileA: Color(0xFF1E293B),
          tileB: Color(0xFF172033),
          text: Color(0xFFF1F5F9),
          muted: Color(0xFF94A3B8),
        );
      default:
        return const _HomePalette(
          overlay: Color(0xDBF6EEDF),
          pattern: Color(0x1F8D6E63),
          heroA: Color(0xFF4E3B33),
          heroB: Color(0xFF2A1812),
          gold: Color(0xFFB88426),
          tileA: Color(0xFFFFFFFF),
          tileB: Color(0xFFF4EBDA),
          text: Color(0xFF2E1A16),
          muted: Color(0xFF7A6A5E),
        );
    }
  }

  void _launchMessenger() async {
    final Uri url = Uri.parse('https://m.me/100007130742104');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint("خطأ في فتح الماسنجر: $e");
    }
  }

  void _shareAppWithHeart() async {
    // 🌍 جلب لغة التطبيق الحالية
    final String currentLocale = Localizations.localeOf(context).languageCode;

    String message = "";

    if (currentLocale == 'ar') {
      message = """
قال صلى الله عليه وسلم: "الدال على الخير كفاعله".
تطبيق (نور الهدى) رفيقك في طريق الله.. قرآن، سبحة، ومواقيت صلاة.
شاركه الآن ليكون صدقة جارية في ميزان حسناتي وحسناتك.
  
حمل التطبيق من هنا:
https://play.google.com/store/apps/details?id=com.nour.alhuda.app
""";
    } else if (currentLocale == 'fr') {
      message = """
Le Prophète (ﷺ) a dit : « Celui qui indique un bien a la même récompense que celui qui l'accomplit ».
L'application Nour Al-Huda est votre compagne sur le chemin d'Allah.. Coran, Sebha et horaires de prière.
Partagez-la maintenant pour qu'elle soit une aumône continue.
  
Téléchargez l'application ici :
https://play.google.com/store/apps/details?id=com.nour.alhuda.app
""";
    } else if (currentLocale == 'hi') {
      message = """
पैगंबर (ﷺ) ने फरमाया: "भलाई की तरफ रहनुमाई करने वाले को वैसा ही अज्र मिलता है।"
नूर अल-हुदा ऐप अल्लाह के रास्ते में आपका साथी है.. कुरान, तसबीह और नमाज़ के औक़ात।
इसे अभी शेयर करें ताकि यह सदक़ा-ए-ज़ारिया बने।
  
यहाँ से ऐप डाउनलोड करें:
https://play.google.com/store/apps/details?id=com.nour.alhuda.app
""";
    } else {
      // اللغة الإنجليزية (افتراضية للغات الأخرى)
      message = """
The Prophet (ﷺ) said: "The one who guides to something good has a reward similar to that of its doer."
Nour Al-Huda app is your companion on the path to Allah.. Quran, Sebha, and Prayer Times.
Share it now to be a continuous charity (Sadaqah Jariyah).
  
Download the app here:
https://play.google.com/store/apps/details?id=com.nour.alhuda.app
""";
    }

    final String encodedText = Uri.encodeComponent(message);
    final Uri whatsappUrl = Uri.parse("whatsapp://send?text=$encodedText");

    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl);
      } else {
        final Uri webUrl = Uri.parse("https://api.whatsapp.com/send?text=$encodedText");
        await launchUrl(webUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint("خطأ في المشاركة: $e");
    }
  }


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
          backgroundColor = const Color(0xFFE8F5E9);
          cardColor = Colors.white;
          shadowColor = const Color(0xFF1B5E20);
          primaryColor = const Color(0xFF2E7D32);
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
    final _HomePalette p = _palette;

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover),
        ),
        Positioned.fill(child: Container(color: p.overlay)),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _StarPatternPainter(p.pattern)),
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
                  _Reveal(index: 0, child: _buildHeader(p, lang)),
                  const SizedBox(height: 16),
                  _Reveal(index: 1, child: _buildHeroCard(p, lang)),
                  const SizedBox(height: 14),
                  _Reveal(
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
                  _Reveal(index: 3, child: _buildReadCard(p, lang)),
                  const SizedBox(height: 16),
                  _Reveal(index: 3, child: _buildRamadanBanner(p, lang)),
                  _Reveal(
                    index: 4,
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      childAspectRatio: 0.92,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      children: [
                        _buildMenuTile(p, loc?.translate('quran_menu') ?? "المصحف", Icons.menu_book_rounded, const SurahIndexScreen()),
                        _buildMenuTile(p, loc?.translate('juz_menu') ?? "الأجزاء", Icons.grid_view_rounded, const JuzScreen()),
                        _buildMenuTile(p, loc?.translate('azkar_title') ?? "الأذكار", Icons.favorite_rounded, const AzkarScreen()),
                        _buildMenuTile(p, loc?.translate('sebha_title') ?? "السبحة", Icons.fingerprint_rounded, const SebhaScreen()),
                        _buildMenuTile(p, loc?.translate('prayer_times_title') ?? "المواقيت", Icons.mosque_rounded, const PrayersScreen()),
                        _buildMenuTile(p, _extraTitle(lang, 'imsakiyah'), Icons.nightlight_round, const ImsakiyahScreen()),
                        _buildMenuTile(p, _extraTitle(lang, 'hijri'), Icons.calendar_month_rounded, const HijriCalendarScreen()),
                        _buildMenuTile(p, _extraTitle(lang, 'qibla'), Icons.explore_rounded, const QiblaScreen()),
                        _buildMenuTile(p, Localizations.localeOf(context).languageCode == 'ar' ? 'الختمة' : 'Khatma', Icons.auto_stories_rounded, const KhatmaScreen()),
                        _buildMenuTile(p, Localizations.localeOf(context).languageCode == 'ar' ? 'التحفيظ' : 'Memorize', Icons.psychology_rounded, const TahfeezScreen()),
                        _buildMenuTile(p, Localizations.localeOf(context).languageCode == 'ar' ? 'أسماء الله' : 'Names of Allah', Icons.auto_awesome_rounded, const AsmaScreen()),
                        _buildMenuTile(p, loc?.translate('settings') ?? "الإعدادات", Icons.settings_rounded, const SettingsScreen()),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _Reveal(index: 5, child: _buildFooter(p, lang)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // عناوين البلاطات الجديدة بأربع لغات
  static const Map<String, Map<String, String>> _extraTitles = {
    'ar': {'imsakiyah': 'إمساكية رمضان', 'hijri': 'التقويم الهجري', 'qibla': 'القبلة'},
    'en': {'imsakiyah': 'Imsakiyah', 'hijri': 'Hijri Calendar', 'qibla': 'Qibla'},
    'fr': {'imsakiyah': 'Imsakiyah', 'hijri': 'Calendrier', 'qibla': 'Qibla'},
    'hi': {'imsakiyah': 'इम्साकिया', 'hijri': 'हिजरी कैलेंडर', 'qibla': 'क़िबला'},
  };

  String _extraTitle(String lang, String key) => (_extraTitles[lang] ?? _extraTitles['ar']!)[key]!;

  static const Map<String, Map<String, String>> _ramadanTexts = {
    'ar': {'in_days': 'رمضان بعد {n} يوم', 'tomorrow': 'رمضان غداً بإذن الله', 'day': 'اليوم {n} من رمضان', 'open': 'افتح الإمساكية'},
    'en': {'in_days': 'Ramadan in {n} days', 'tomorrow': 'Ramadan starts tomorrow', 'day': 'Day {n} of Ramadan', 'open': 'Open the Imsakiyah'},
    'fr': {'in_days': 'Ramadan dans {n} jours', 'tomorrow': 'Le Ramadan commence demain', 'day': 'Jour {n} du Ramadan', 'open': 'Ouvrir l\'Imsakiyah'},
    'hi': {'in_days': 'रमज़ान में {n} दिन', 'tomorrow': 'रमज़ान कल से शुरू', 'day': 'रमज़ान का दिन {n}', 'open': 'इम्साकिया खोलें'},
  };

  // شريط رمضان: يظهر قبل رمضان بـ 45 يوماً وطوال الشهر، ويفتح الإمساكية
  Widget _buildRamadanBanner(_HomePalette p, String lang) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day).add(Duration(days: _hijriAdj));
    final hj = uq.HijriUq.fromGregorian(today);
    if (hj == null) return const SizedBox.shrink();

    final Map<String, String> t = _ramadanTexts[lang] ?? _ramadanTexts['ar']!;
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
  Widget _buildHeader(_HomePalette p, String lang) {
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

  Widget _buildOrnamentDivider(_HomePalette p) {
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
  Widget _buildHeroCard(_HomePalette p, String lang) {
    final Map<String, String> t = _tr(lang);
    final DateTime? next = _nextPrayerTime;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [p.heroA, p.heroB],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _heroGold.withValues(alpha: 0.65), width: 1.5),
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
              child: Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 130, height: 1.0, color: _heroGold.withValues(alpha: 0.07))),
            ),
            Positioned(
              right: -20,
              bottom: -34,
              child: Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 110, height: 1.0, color: _heroGold.withValues(alpha: 0.05))),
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
                              style: const TextStyle(fontFamily: 'Zakhrfa', fontSize: 17, color: _heroGold, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _dateString,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontFamily: uiFont, fontSize: 12, color: _heroMuted),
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
                              return _FloatingClockDialogContent(initialStyle: _selectedClockStyle, clockVariant: 1);
                            },
                          );
                        },
                        onDoubleTap: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return _FloatingClockDialogContent(initialStyle: _selectedClockStyle, clockVariant: 2);
                            },
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: _heroGold.withValues(alpha: 0.35)),
                          ),
                          child: const _LiveClock(
                            style: TextStyle(fontFamily: 'KSAfont1', fontSize: 17, color: _heroText, letterSpacing: 0.5),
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
                        colors: [_heroGold.withValues(alpha: 0.0), _heroGold.withValues(alpha: 0.55), _heroGold.withValues(alpha: 0.0)],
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
                            Text(t['next_prayer']!, style: const TextStyle(fontFamily: uiFont, fontSize: 11.5, color: _heroMuted)),
                            Text(
                              t[_nextPrayerKey] ?? '',
                              style: const TextStyle(fontFamily: 'Zakhrfa', fontSize: 22, color: _heroText, fontWeight: FontWeight.bold, height: 1.2),
                            ),
                          ],
                        ),
                      ),
                      if (next != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _CountdownText(
                              target: next,
                              onReached: _computeNextPrayer,
                              style: const TextStyle(fontFamily: 'KSAfont1', fontSize: 22, color: _heroGold, letterSpacing: 1.0),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormat('hh:mm a', 'en').format(next),
                              style: const TextStyle(fontFamily: uiFont, fontSize: 11.5, color: _heroMuted),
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
  Widget _buildReadCard(_HomePalette p, String lang) {
    final Map<String, String> t = _tr(lang);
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
  Widget _buildMenuTile(_HomePalette p, String title, IconData icon, Widget destination) {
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
  Widget _buildFooter(_HomePalette p, String lang) {
    final Map<String, String> t = _tr(lang);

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
            chip(Icons.chat_rounded, const Color(0xFF25D366), t['share']!, () => _showFastWhatsApp(context)),
            const SizedBox(width: 12),
            chip(Icons.facebook_rounded, const Color(0xFF1877F2), t['contact']!, () => _showFastMessenger(context)),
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

  void _showFastWhatsApp(BuildContext context) {
    final loc = AppLocalizations.of(context);

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.1),
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: shadowColor, width: 2)
        ),
        backgroundColor: cardColor,
        title: Text(
            loc?.translate('share_app_title') ?? "انشر الخير",
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'KSA', fontWeight: FontWeight.bold, color: shadowColor)
        ),
        content: Text(
          // 🌟 مفتاح 'share_app_content' أُضيف الآن لقاموس app_localizations.dart
          // بالأربع لغات، بعد ما كان مفقودًا ويظهر حرفيًا كنص "share_app_content"
          // للمستخدم بدل الجملة العربية.
            loc?.translate('share_app_content') ?? "شارك التطبيق لتنال الأجر بإذن الله",
            textAlign: TextAlign.center,
            style: TextStyle(color: shadowColor)
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                minimumSize: const Size(double.infinity, 45)
            ),
            onPressed: () {
              Navigator.pop(context);
              _shareAppWithHeart();
            },
            child: Text(
                loc?.translate('confirm_share') ?? "تأكيد المشاركة",
                style: const TextStyle(color: Colors.white)
            ),
          )
        ],
      ),
    );
  }

  void _showFastMessenger(BuildContext context) {
    final loc = AppLocalizations.of(context);

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.1),
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: shadowColor, width: 2)
        ),
        backgroundColor: cardColor,
        title: Text(
            loc?.translate('contact_us_title') ?? "تواصل معنا",
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'KSA', fontWeight: FontWeight.bold, color: shadowColor)
        ),
        content: Text(
            loc?.translate('contact_us_content') ?? "يسعدنا سماع مقترحاتك لتطوير التطبيق",
            textAlign: TextAlign.center,
            style: TextStyle(color: shadowColor)
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                minimumSize: const Size(double.infinity, 45)
            ),
            onPressed: () {
              Navigator.pop(context);
              _launchMessenger();
            },
            child: Text(
                loc?.translate('open_messenger') ?? "فتح الماسنجر",
                style: const TextStyle(color: Colors.white)
            ),
          )
        ],
      ),
    );
  }
}



// ===========================================================================
// عناصر مساعدة للشاشة الرئيسية
// ===========================================================================

// زخرفة هندسية (نجوم ثمانية) باهتة تُرسم مرة واحدة خلف المحتوى
class _StarPatternPainter extends CustomPainter {
  final Color color;
  const _StarPatternPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    const double cell = 64;
    const double r = 15;
    int row = 0;
    for (double y = 0; y < size.height + cell; y += cell) {
      final double shift = (row % 2 == 0) ? 0 : cell / 2;
      for (double x = -cell; x < size.width + cell; x += cell) {
        _drawStar(canvas, Offset(x + shift, y), r, paint);
      }
      row++;
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    for (final double rot in const [0.0, math.pi / 4]) {
      final Path path = Path();
      for (int i = 0; i < 4; i++) {
        final double a = rot + math.pi / 4 + i * math.pi / 2;
        final double vx = c.dx + r * math.sqrt2 * math.cos(a);
        final double vy = c.dy + r * math.sqrt2 * math.sin(a);
        if (i == 0) {
          path.moveTo(vx, vy);
        } else {
          path.lineTo(vx, vy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarPatternPainter oldDelegate) => oldDelegate.color != color;
}

// ظهور متدرج (تلاشٍ مع انزلاق خفيف) لأقسام الشاشة عند فتحها
class _Reveal extends StatefulWidget {
  final int index;
  final Widget child;
  const _Reveal({required this.index, required this.child});

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  late final Animation<double> _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 90 * widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(_animation),
        child: widget.child,
      ),
    );
  }
}

// ساعة رقمية تحدّث نفسها كل ثانية دون إعادة بناء الشاشة كلها
class _LiveClock extends StatefulWidget {
  final TextStyle style;
  const _LiveClock({required this.style});

  @override
  State<_LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<_LiveClock> {
  Timer? _timer;
  String _text = DateFormat('hh:mm:ss a', 'en').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final String s = DateFormat('hh:mm:ss a', 'en').format(DateTime.now());
      if (mounted && s != _text) setState(() => _text = s);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(_text, style: widget.style);
}

// عدّاد تنازلي إلى وقت الصلاة القادمة (HH:MM:SS)
class _CountdownText extends StatefulWidget {
  final DateTime target;
  final TextStyle style;
  final VoidCallback onReached;
  const _CountdownText({required this.target, required this.style, required this.onReached});

  @override
  State<_CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<_CountdownText> {
  Timer? _timer;
  Duration _left = Duration.zero;
  bool _fired = false;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(covariant _CountdownText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _fired = false;
      _tick();
    }
  }

  void _tick() {
    final Duration d = widget.target.difference(DateTime.now());
    if (d.isNegative || d == Duration.zero) {
      if (!_fired) {
        _fired = true;
        widget.onReached();
      }
      if (mounted) setState(() => _left = Duration.zero);
      return;
    }
    if (mounted) setState(() => _left = d);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final int h = _left.inHours;
    final int m = _left.inMinutes.remainder(60);
    final int s = _left.inSeconds.remainder(60);
    return Text('${two(h)}:${two(m)}:${two(s)}', style: widget.style);
  }
}

// ===========================================================================
// 🕰️ الساعة التناظرية الكلاسيكية الخيالية
// - التصميم 1: كلاسيكية فاخرة (أرقام رومانية، نقش غيلوش، عقارب مزخرفة)
// - التصميم 2: ليلة خيالية (سماء نجوم وهلال، أرقام عربية متوهجة، عقارب مضيئة)
// الثانية تنساب بسلاسة، واللمس على الساعة يبدّل بين التصميمين.
// ===========================================================================

class _ClockPalette {
  final Color dialCenter;
  final Color dialEdge;
  final Color numeral;
  final Color tick;
  final Color guilloche;
  final Color handFill;
  final Color handEdge;
  final Color secondHand;
  final Color accent;

  const _ClockPalette({
    required this.dialCenter,
    required this.dialEdge,
    required this.numeral,
    required this.tick,
    required this.guilloche,
    required this.handFill,
    required this.handEdge,
    required this.secondHand,
    required this.accent,
  });
}

_ClockPalette _clockPaletteFor(int style, String theme) {
  if (style == 2) {
    return const _ClockPalette(
      dialCenter: Color(0xFF2A3A86),
      dialEdge: Color(0xFF070B22),
      numeral: Color(0xFFFFE08A),
      tick: Color(0xFFFFD166),
      guilloche: Color(0x30A9B8FF),
      handFill: Color(0xFFFFD84D),
      handEdge: Color(0xFF7A5A00),
      secondHand: Color(0xFF7DE3FF),
      accent: Color(0xFFFFD166),
    );
  }
  switch (theme) {
    case 'dark':
      return const _ClockPalette(
        dialCenter: Color(0xFF2C2C2C),
        dialEdge: Color(0xFF0E0E0E),
        numeral: Color(0xFFE9CB6A),
        tick: Color(0xFFD4B24C),
        guilloche: Color(0x28D4B24C),
        handFill: Color(0xFFE9CB6A),
        handEdge: Color(0xFF6B4A0B),
        secondHand: Color(0xFFFF6B5B),
        accent: Color(0xFFD4B24C),
      );
    case 'green':
      return const _ClockPalette(
        dialCenter: Color(0xFF237A2D),
        dialEdge: Color(0xFF0B3010),
        numeral: Color(0xFFFFE9A8),
        tick: Color(0xFFE0C36A),
        guilloche: Color(0x28FFE9A8),
        handFill: Color(0xFFFFE9A8),
        handEdge: Color(0xFF5B4308),
        secondHand: Color(0xFFFFB74D),
        accent: Color(0xFFE0C36A),
      );
    case 'colorful':
      return const _ClockPalette(
        dialCenter: Color(0xFF24489F),
        dialEdge: Color(0xFF0B1B4D),
        numeral: Color(0xFFFFE08A),
        tick: Color(0xFFFFD166),
        guilloche: Color(0x28FFD166),
        handFill: Color(0xFFFFE08A),
        handEdge: Color(0xFF6B4A0B),
        secondHand: Color(0xFFFF7A7A),
        accent: Color(0xFFFFD166),
      );
    default:
    // كلاسيك: وجه عاجي وعقارب فولاذية زرقاء بحواف ذهبية
      return const _ClockPalette(
        dialCenter: Color(0xFFFFFBF0),
        dialEdge: Color(0xFFE6D5A8),
        numeral: Color(0xFF3A2416),
        tick: Color(0xFF5D4037),
        guilloche: Color(0x2AB88426),
        handFill: Color(0xFF1F2A44),
        handEdge: Color(0xFFD4AF37),
        secondHand: Color(0xFFC62828),
        accent: Color(0xFFB88426),
      );
  }
}

class _FantasyClockPainter extends CustomPainter {
  final int style; // 1 كلاسيكية، 2 ليلة خيالية
  final String theme;

  _FantasyClockPainter({required this.style, required this.theme, required Listenable repaint}) : super(repaint: repaint);

  // الطبقة الثابتة (إطار + وجه + نقش + تدريج + أرقام) تُرسم مرة واحدة وتُعاد بعدها
  static final Map<String, ui.Picture> _staticCache = {};
  static final Map<String, TextPainter> _textCache = {};

  static TextPainter _text(String text, double size, Color color, String family, {bool bold = true}) {
    final String key = '$text|$size|${color.toARGB32()}|$family|$bold';
    return _textCache.putIfAbsent(key, () {
      return TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: color,
            fontSize: size,
            fontWeight: bold ? FontWeight.bold : FontWeight.w500,
            fontFamily: family,
            height: 1.0,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
    });
  }

  static void _drawText(Canvas canvas, String text, Offset center, double size, Color color, String family, {bool bold = true}) {
    final TextPainter tp = _text(text, size, color, family, bold: bold);
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  static Offset _polar(Offset c, double radius, double angleRad) {
    return Offset(c.dx + radius * math.sin(angleRad), c.dy - radius * math.cos(angleRad));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final _ClockPalette pal = _clockPaletteFor(style, theme);
    final Offset c = size.center(Offset.zero);
    final double r = math.min(size.width, size.height) / 2;
    final double faceR = r * 0.86;
    final DateTime now = DateTime.now();

    // الطبقة الثابتة
    final String key = '$style|$theme|${size.width.round()}';
    final ui.Picture picture = _staticCache.putIfAbsent(key, () {
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas rec = Canvas(recorder);
      _paintStatic(rec, size, pal);
      return recorder.endRecording();
    });
    canvas.drawPicture(picture);

    // نجوم تتلألأ في التصميم الليلي
    if (style == 2) {
      _paintTwinkles(canvas, c, faceR, pal, now);
    }

    // نافذة التاريخ (اليوم من الشهر)
    _paintDateWindow(canvas, c, faceR, pal, now);

    // العقارب
    _paintHands(canvas, c, faceR, pal, now);
  }

  // ------------------------------------------------------------------
  // الطبقة الثابتة
  // ------------------------------------------------------------------
  void _paintStatic(Canvas canvas, Size size, _ClockPalette pal) {
    final Offset c = size.center(Offset.zero);
    final double r = math.min(size.width, size.height) / 2;
    final double faceR = r * 0.86;

    _paintBezel(canvas, c, r);
    _paintFace(canvas, c, faceR, pal);
    if (style == 2) _paintNightSky(canvas, c, faceR, pal);
    _paintGuilloche(canvas, c, faceR, pal);
    _paintTrack(canvas, c, faceR, pal);
    _paintNumerals(canvas, c, faceR, pal);
    _paintEmblem(canvas, c, faceR, pal);
  }

  void _paintBezel(Canvas canvas, Offset c, double r) {
    final Rect rect = Rect.fromCircle(center: c, radius: r);

    canvas.drawCircle(
      c.translate(0, r * 0.035),
      r,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const SweepGradient(
          colors: [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFD4AF37), Color(0xFFFFF3C4)],
        ).createShader(rect),
    );

    final Paint engraved = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0xFF6B4A0B).withValues(alpha: 0.65);
    canvas.drawCircle(c, r * 0.985, engraved);
    canvas.drawCircle(c, r * 0.905, engraved);

    // أخدود داخلي يعطي عمقاً
    canvas.drawCircle(
      c,
      r * 0.885,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.035
        ..color = const Color(0xFF3E2A12).withValues(alpha: 0.55),
    );

    // لآلئ على الإطار
    for (int i = 0; i < 24; i++) {
      final double a = i * math.pi / 12;
      final Offset pos = _polar(c, r * 0.945, a);
      final double pr = (i % 2 == 0) ? r * 0.028 : r * 0.015;
      canvas.drawCircle(
        pos,
        pr,
        Paint()
          ..shader = const RadialGradient(colors: [Colors.white, Color(0xFFE8C96A)])
              .createShader(Rect.fromCircle(center: pos, radius: pr)),
      );
    }
  }

  void _paintFace(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    canvas.drawCircle(
      c,
      faceR,
      Paint()
        ..shader = RadialGradient(colors: [pal.dialCenter, pal.dialEdge], radius: 1.0)
            .createShader(Rect.fromCircle(center: c, radius: faceR)),
    );
    canvas.drawCircle(
      c,
      faceR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = pal.accent.withValues(alpha: 0.85),
    );
  }

  // سماء ليلية: سديم وهلال ونجوم
  void _paintNightSky(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: faceR - 1)));

    canvas.drawCircle(
      c.translate(-faceR * 0.35, faceR * 0.30),
      faceR * 0.55,
      Paint()
        ..color = const Color(0x553B1F6B)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    canvas.drawCircle(
      c.translate(faceR * 0.38, -faceR * 0.28),
      faceR * 0.45,
      Paint()
        ..color = const Color(0x4426B5D6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    );

    final math.Random rnd = math.Random(7);
    for (int i = 0; i < 70; i++) {
      final double rr = faceR * math.sqrt(rnd.nextDouble()) * 0.96;
      final double a = rnd.nextDouble() * math.pi * 2;
      final double s = 0.5 + rnd.nextDouble() * 1.3;
      final double al = 0.35 + rnd.nextDouble() * 0.6;
      canvas.drawCircle(
        Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a)),
        s,
        Paint()..color = Colors.white.withValues(alpha: al),
      );
    }

    // هلال ذهبي متوهج في الأعلى
    final Offset moonC = c.translate(0, -faceR * 0.43);
    final double mr = faceR * 0.12;
    canvas.drawCircle(
      moonC,
      mr * 1.25,
      Paint()
        ..color = const Color(0x66FFD166)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    final Path moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: moonC, radius: mr)),
      Path()..addOval(Rect.fromCircle(center: moonC.translate(mr * 0.42, -mr * 0.12), radius: mr * 0.86)),
    );
    canvas.drawPath(moon, Paint()..color = const Color(0xFFFFE08A));
    // نجمة صغيرة بجانب الهلال
    _drawStar4(canvas, moonC.translate(mr * 1.35, -mr * 0.15), mr * 0.42, Paint()..color = const Color(0xFFFFF3C4));

    canvas.restore();
  }

  void _drawStar4(Canvas canvas, Offset c, double r, Paint paint) {
    final Path p = Path();
    for (int i = 0; i < 8; i++) {
      final double a = i * math.pi / 4;
      final double rad = (i % 2 == 0) ? r : r * 0.32;
      final Offset v = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
      if (i == 0) {
        p.moveTo(v.dx, v.dy);
      } else {
        p.lineTo(v.dx, v.dy);
      }
    }
    p.close();
    canvas.drawPath(p, paint);
  }

  // نقش غيلوش: وردة من أشكال إهليلجية متقاطعة
  void _paintGuilloche(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = pal.guilloche;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    const int petals = 18;
    for (int k = 0; k < petals; k++) {
      canvas.save();
      canvas.rotate(k * math.pi / petals);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: faceR * 1.46, height: faceR * 0.52), line);
      canvas.restore();
    }
    for (int k = 0; k < 12; k++) {
      canvas.save();
      canvas.rotate(k * math.pi / 12);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: faceR * 0.86, height: faceR * 0.30), line);
      canvas.restore();
    }
    canvas.restore();

    canvas.drawCircle(c, faceR * 0.62, line);
    canvas.drawCircle(c, faceR * 0.30, line);
  }

  void _paintTrack(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = pal.tick.withValues(alpha: 0.55);
    canvas.drawCircle(c, faceR * 0.94, ring);
    canvas.drawCircle(c, faceR * 0.885, ring);

    final Paint tick = Paint()..strokeCap = StrokeCap.round;
    for (int i = 0; i < 60; i++) {
      final double a = i * math.pi / 30;
      final bool hour = i % 5 == 0;
      tick
        ..strokeWidth = hour ? 2.4 : 1.0
        ..color = (hour ? pal.accent : pal.tick).withValues(alpha: hour ? 1.0 : 0.6);
      final double len = hour ? faceR * 0.075 : faceR * 0.035;
      canvas.drawLine(_polar(c, faceR * 0.94, a), _polar(c, faceR * 0.94 - len, a), tick);
    }
  }

  void _paintNumerals(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    const List<String> roman = ['XII', 'I', 'II', 'III', 'IIII', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI'];
    const List<String> arabic = ['١٢', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩', '١٠', '١١'];

    for (int i = 0; i < 12; i++) {
      final Offset pos = _polar(c, faceR * 0.72, i * math.pi / 6);
      if (style == 2) {
        _drawText(canvas, arabic[i], pos, faceR * 0.17, pal.numeral, 'ScheherazadeBold');
      } else {
        _drawText(canvas, roman[i], pos, faceR * 0.135, pal.numeral, 'serif');
      }
    }
  }

  void _paintEmblem(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    if (style == 1) {
      _drawText(canvas, 'نُورُ الْهُدَى', c.translate(0, -faceR * 0.36), faceR * 0.105, pal.accent, 'Zakhrfa');
      // زخرفة صغيرة أسفل المركز
      _drawText(canvas, '۞', c.translate(0, faceR * 0.40), faceR * 0.15, pal.accent.withValues(alpha: 0.85), 'HafsUthmanic');
    } else {
      _drawText(canvas, '۞', c.translate(0, faceR * 0.42), faceR * 0.15, pal.accent.withValues(alpha: 0.9), 'HafsUthmanic');
    }
  }

  // ------------------------------------------------------------------
  // الطبقة المتحركة
  // ------------------------------------------------------------------
  void _paintTwinkles(Canvas canvas, Offset c, double faceR, _ClockPalette pal, DateTime now) {
    final double t = now.millisecondsSinceEpoch / 1000.0;
    final math.Random rnd = math.Random(21);
    for (int i = 0; i < 14; i++) {
      final double rr = faceR * math.sqrt(rnd.nextDouble()) * 0.9;
      final double a = rnd.nextDouble() * math.pi * 2;
      final double phase = rnd.nextDouble() * 6.28;
      final double glow = 0.5 + 0.5 * math.sin(t * 1.6 + phase);
      final Offset pos = Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a));
      _drawStar4(canvas, pos, 1.6 + glow * 2.4, Paint()..color = Colors.white.withValues(alpha: 0.25 + glow * 0.7));
    }
  }

  void _paintDateWindow(Canvas canvas, Offset c, double faceR, _ClockPalette pal, DateTime now) {
    final Offset wc = c.translate(faceR * 0.47, 0);
    final Rect rect = Rect.fromCenter(center: wc, width: faceR * 0.25, height: faceR * 0.17);
    final RRect rr = RRect.fromRectAndRadius(rect, Radius.circular(faceR * 0.03));
    canvas.drawRRect(rr, Paint()..color = (style == 1 ? Colors.white : const Color(0xFF0B1230)).withValues(alpha: 0.88));
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = pal.accent,
    );
    _drawText(canvas, '${now.day}', wc, faceR * 0.105, style == 1 ? const Color(0xFF3A2416) : const Color(0xFFFFE08A), 'KSARegularBold');
  }

  void _paintHands(Canvas canvas, Offset c, double faceR, _ClockPalette pal, DateTime now) {
    final double sec = now.second + now.millisecond / 1000.0;
    final double min = now.minute + sec / 60.0;
    final double hour = (now.hour % 12) + min / 60.0;

    final double hourAngle = hour * math.pi / 6;
    final double minAngle = min * math.pi / 30;
    final double secAngle = sec * math.pi / 30;

    _drawHand(canvas, c, _hourHandPath(faceR), hourAngle, pal, glow: style == 2, ring: true, ringAt: -faceR * 0.31);
    _drawHand(canvas, c, _minuteHandPath(faceR), minAngle, pal, glow: style == 2, ring: false, ringAt: 0);

    // عقرب الثواني
    final Paint secPaint = Paint()
      ..color = pal.secondHand
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.translate(c.dx + 1.5, c.dy + 2.5);
    canvas.rotate(secAngle);
    canvas.drawLine(Offset(0, faceR * 0.2), Offset(0, -faceR * 0.88), Paint()..color = Colors.black.withValues(alpha: 0.25)..strokeWidth = 1.6..strokeCap = StrokeCap.round);
    canvas.restore();

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(secAngle);
    if (style == 2) {
      canvas.drawLine(
        Offset(0, faceR * 0.2),
        Offset(0, -faceR * 0.88),
        Paint()
          ..color = pal.secondHand.withValues(alpha: 0.55)
          ..strokeWidth = 4
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    canvas.drawLine(Offset(0, faceR * 0.2), Offset(0, -faceR * 0.88), secPaint);
    canvas.drawCircle(Offset(0, -faceR * 0.70), faceR * 0.032, Paint()..color = pal.secondHand);
    canvas.drawCircle(Offset(0, -faceR * 0.70), faceR * 0.014, Paint()..color = pal.dialCenter);
    canvas.drawCircle(Offset(0, faceR * 0.2), faceR * 0.04, Paint()..color = pal.secondHand);
    canvas.restore();

    // غطاء المركز
    final Rect capRect = Rect.fromCircle(center: c, radius: faceR * 0.065);
    canvas.drawCircle(
      c,
      faceR * 0.065,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF3C4), Color(0xFFB8860B), Color(0xFF6B4A0B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(capRect),
    );
    canvas.drawCircle(c, faceR * 0.026, Paint()..color = const Color(0xFF2E1A16));
  }

  Path _hourHandPath(double faceR) {
    final double r = faceR;
    return Path()
      ..moveTo(0, -0.52 * r)
      ..cubicTo(0.085 * r, -0.40 * r, 0.085 * r, -0.28 * r, 0.032 * r, -0.21 * r)
      ..lineTo(0.022 * r, 0)
      ..lineTo(0.034 * r, 0.13 * r)
      ..lineTo(-0.034 * r, 0.13 * r)
      ..lineTo(-0.022 * r, 0)
      ..lineTo(-0.032 * r, -0.21 * r)
      ..cubicTo(-0.085 * r, -0.28 * r, -0.085 * r, -0.40 * r, 0, -0.52 * r)
      ..close();
  }

  Path _minuteHandPath(double faceR) {
    final double r = faceR;
    return Path()
      ..moveTo(0, -0.80 * r)
      ..lineTo(0.034 * r, -0.62 * r)
      ..lineTo(0.016 * r, -0.54 * r)
      ..lineTo(0.030 * r, -0.42 * r)
      ..lineTo(0.020 * r, 0)
      ..lineTo(0.028 * r, 0.17 * r)
      ..lineTo(-0.028 * r, 0.17 * r)
      ..lineTo(-0.020 * r, 0)
      ..lineTo(-0.030 * r, -0.42 * r)
      ..lineTo(-0.016 * r, -0.54 * r)
      ..lineTo(-0.034 * r, -0.62 * r)
      ..close();
  }

  void _drawHand(Canvas canvas, Offset c, Path path, double angle, _ClockPalette pal,
      {required bool glow, required bool ring, required double ringAt}) {
    // الظل
    canvas.save();
    canvas.translate(c.dx + 2.5, c.dy + 3.5);
    canvas.rotate(angle);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.restore();

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);

    if (glow) {
      canvas.drawPath(
        path,
        Paint()
          ..color = pal.handFill.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }

    canvas.drawPath(path, Paint()..color = pal.handFill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeJoin = StrokeJoin.round
        ..color = pal.handEdge,
    );

    if (ring) {
      canvas.drawCircle(
        Offset(0, ringAt),
        6.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = style == 1 ? pal.handEdge : const Color(0xFF7A5A00),
      );
      canvas.drawCircle(Offset(0, ringAt), 2.2, Paint()..color = style == 1 ? pal.handEdge : const Color(0xFF7A5A00));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FantasyClockPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.theme != theme;
}

// ===========================================================================
// نافذة الساعة: بطاقة فاخرة، واللمس على الساعة يبدّل تصميمها
// ===========================================================================
class _FloatingClockDialogContent extends StatefulWidget {
  final String initialStyle;
  final int clockVariant;

  const _FloatingClockDialogContent({required this.initialStyle, this.clockVariant = 1});

  @override
  State<_FloatingClockDialogContent> createState() => _FloatingClockDialogContentState();
}

class _FloatingClockDialogContentState extends State<_FloatingClockDialogContent> with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  late Timer _dialogTimer;
  String _theme = 'classic';
  late int _variant;

  @override
  void initState() {
    super.initState();
    _variant = widget.clockVariant == 2 ? 2 : 1;
    _loadTheme();
    // محرك رسم مستمر لانسياب عقرب الثواني
    _ticker = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
    _dialogTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _theme = prefs.getString('app_theme') ?? 'classic');
  }

  @override
  void dispose() {
    _dialogTimer.cancel();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;

    Color cardA;
    Color cardB;
    Color gold;
    Color textColor;
    switch (_theme) {
      case 'dark':
        cardA = const Color(0xFF262626);
        cardB = const Color(0xFF141414);
        gold = const Color(0xFFD4B24C);
        textColor = const Color(0xFFF3ECDA);
        break;
      case 'green':
        cardA = const Color(0xFFFFFFFF);
        cardB = const Color(0xFFDCEEDD);
        gold = const Color(0xFF9A7B16);
        textColor = const Color(0xFF1B3A1F);
        break;
      case 'colorful':
        cardA = const Color(0xFF1E293B);
        cardB = const Color(0xFF111A2E);
        gold = const Color(0xFFFFD166);
        textColor = const Color(0xFFF1F5F9);
        break;
      default:
        cardA = const Color(0xFFFFFFFF);
        cardB = const Color(0xFFF4EBDA);
        gold = const Color(0xFFB88426);
        textColor = const Color(0xFF2E1A16);
    }

    const Map<String, String> allahuAkbarMap = {
      'ar': '✨ الله أكبر ✨',
      'en': '✨ Allahu Akbar ✨',
      'fr': '✨ Allahu Akbar ✨',
      'hi': '✨ अल्लाहु अकबर ✨',
    };
    const Map<String, String> hintMap = {
      'ar': 'المس الساعة لتبديل شكلها',
      'en': 'Tap the clock to switch its style',
      'fr': 'Touchez l\'horloge pour changer de style',
      'hi': 'शैली बदलने के लिए घड़ी को छुएँ',
    };

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [cardA, cardB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: gold.withValues(alpha: 0.8), width: 1.6),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 18, offset: Offset(0, 8))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ).createShader(bounds),
                child: Text(
                  allahuAkbarMap[lang] ?? allahuAkbarMap['ar']!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    fontFamily: 'KSARegularBold',
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _variant = _variant == 1 ? 2 : 1),
                child: SizedBox(
                  width: 290,
                  height: 290,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _FantasyClockPainter(style: _variant, theme: _theme, repaint: _ticker),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                DateTime.now().toIso8601String().substring(11, 19),
                style: TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'KSAfont1', letterSpacing: 1.5),
              ),
              const SizedBox(height: 6),
              Text(
                hintMap[lang] ?? hintMap['ar']!,
                textAlign: TextAlign.center,
                style: TextStyle(color: textColor.withValues(alpha: 0.6), fontSize: 11.5, fontFamily: 'KSARegularBold'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}