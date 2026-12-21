import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:adhan/adhan.dart';
import '../core/app_localizations.dart';
import '../core/notification_service.dart';
import 'prayer_tracker_screen.dart';

// ==========================================
// 🌟 أدوات التصميم (نفس لغة شاشات المصحف والسبحة)
// ==========================================
class _PPalette {
  final Color bg;
  final Color overlay;
  final Color pattern;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const _PPalette({
    required this.bg,
    required this.overlay,
    required this.pattern,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  static _PPalette of(String theme) {
    switch (theme) {
      case 'dark':
        return const _PPalette(
          bg: Color(0xFF121212),
          overlay: Color(0xEB101010),
          pattern: Color(0x14D4B24C),
          gold: Color(0xFFD4B24C),
          tileA: Color(0xFF262626),
          tileB: Color(0xFF1A1A1A),
          text: Color(0xFFF3ECDA),
          muted: Color(0xFFA8A08C),
        );
      case 'green':
        return const _PPalette(
          bg: Color(0xFFDCEFE2),
          overlay: Color(0xDDDCEFE2),
          pattern: Color(0x262E7D4F),
          gold: Color(0xFF8A6D1B),
          tileA: Color(0xFFDDF7E9),
          tileB: Color(0xFFA8E6C4),
          text: Color(0xFF0B3B26),
          muted: Color(0xFF3F6B55),
        );
      case 'colorful':
        return const _PPalette(
          bg: Color(0xFF0F172A),
          overlay: Color(0xEB0F172A),
          pattern: Color(0x14FFD166),
          gold: Color(0xFFFFD166),
          tileA: Color(0xFF1E293B),
          tileB: Color(0xFF172033),
          text: Color(0xFFF1F5F9),
          muted: Color(0xFF94A3B8),
        );
      default:
        return const _PPalette(
          bg: Color(0xFFFDF5E6),
          overlay: Color(0xDBF6EEDF),
          pattern: Color(0x1F8D6E63),
          gold: Color(0xFFB88426),
          tileA: Color(0xFFFFFFFF),
          tileB: Color(0xFFF4EBDA),
          text: Color(0xFF2E1A16),
          muted: Color(0xFF7A6A5E),
        );
    }
  }
}

const Color _pOnGold = Color(0xFF3E2A12);
const List<Color> _pGoldGradient = [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)];
const List<Color> _pGoldRing = [Color(0xFFFFE08A), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFF4D77B), Color(0xFFD4AF37)];

// زخرفة هندسية (نجوم ثمانية) باهتة خلف المحتوى
class _PStarPainter extends CustomPainter {
  final Color color;
  const _PStarPainter(this.color);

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
    for (final double rot in const [0.0, 0.7853981633974483]) {
      final Path path = Path();
      for (int i = 0; i < 4; i++) {
        final double a = rot + 0.7853981633974483 + i * 1.5707963267948966;
        final double vx = c.dx + r * 1.4142135623730951 * math.cos(a);
        final double vy = c.dy + r * 1.4142135623730951 * math.sin(a);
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
  bool shouldRepaint(covariant _PStarPainter oldDelegate) => oldDelegate.color != color;
}

class PrayersScreen extends StatefulWidget {
  const PrayersScreen({super.key});

  @override
  State<PrayersScreen> createState() => _PrayersScreenState();
}

class _PrayersScreenState extends State<PrayersScreen> {
  String _selectedCity = "الرياض";
  String _selectedCountry = "المملكة العربية السعودية";
  String _timeLeft = "00:00:00";
  String _nextPrayerName = "prayer_fajr"; // مفتاح الترجمة الافتراضي
  Timer? _timer;
  Map<String, String> _prayerTimes = {};
  bool _isLoading = true;

  String _currentTheme = 'classic';

  static const String _uiFont = 'KSARegularBold';

  // أيقونة لكل صلاة
  static const Map<String, IconData> _prayerIcons = {
    'prayer_fajr': Icons.nightlight_round,
    'prayer_sunrise': Icons.wb_twilight_rounded,
    'prayer_dhuhr': Icons.wb_sunny_rounded,
    'prayer_asr': Icons.brightness_6_rounded,
    'prayer_maghrib': Icons.nights_stay_rounded,
    'prayer_isha': Icons.bedtime_rounded,
  };

  static const Map<String, String> _nextLabels = {
    'ar': 'التالية',
    'en': 'Next',
    'fr': 'Prochaine',
    'hi': 'अगली',
  };

  @override
  void initState() {
    super.initState();
    _loadThemeSettings(); // تحميل الثيم أولاً
    _cleanupLegacyPrayerIds(); // تنظيف إشعارات النظام القديم (ids 1-5) مرة واحدة
    _initializeData();
  }

  // جلب الثيم الحالي
  Future<void> _loadThemeSettings() async {
    final prefs = await SharedPreferences.getInstance();
    String theme = prefs.getString('app_theme') ?? 'classic';
    if (mounted) {
      setState(() {
        _currentTheme = theme;
      });
    }
  }

  /// يلغي إشعارات النظام القديم (المعرّفات 1 إلى 5)
  Future<void> _cleanupLegacyPrayerIds() async {
    for (int legacyId = 1; legacyId <= 5; legacyId++) {
      await NotificationService.instance.cancelPrayer(legacyId);
    }
  }

  Future<void> _initializeData() async {
    await _loadSavedCityAndCalculate();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadSavedCityAndCalculate() async {
    final prefs = await SharedPreferences.getInstance();

    String savedCityName = prefs.getString('selectedCity') ?? "الرياض";
    String savedCountryName = prefs.getString('country') ?? "المملكة العربية السعودية";

    double lat = prefs.getDouble('latitude') ?? 24.7136;
    double lng = prefs.getDouble('longitude') ?? 46.6753;

    if (mounted) {
      setState(() {
        _selectedCity = savedCityName;
        _selectedCountry = savedCountryName;
      });

      _updatePrayersByLocation(lat, lng);
    }
  }

  void _updatePrayersByLocation(double latitude, double longitude) {
    final myCoordinates = Coordinates(latitude, longitude);
    final params = CalculationMethod.umm_al_qura.getParameters();
    final prayerTimes = PrayerTimes.today(myCoordinates, params);

    if (mounted) {
      setState(() {
        _prayerTimes = {
          "prayer_fajr": DateFormat('HH:mm').format(prayerTimes.fajr),
          "prayer_sunrise": DateFormat('HH:mm').format(prayerTimes.sunrise),
          "prayer_dhuhr": DateFormat('HH:mm').format(prayerTimes.dhuhr),
          "prayer_asr": DateFormat('HH:mm').format(prayerTimes.asr),
          "prayer_maghrib": DateFormat('HH:mm').format(prayerTimes.maghrib),
          "prayer_isha": DateFormat('HH:mm').format(prayerTimes.isha),
        };
        _isLoading = false;
        _updateNextPrayer();
      });

      NotificationService.instance.scheduleAllPrayers(
        lat: latitude,
        lng: longitude,
        city: _selectedCity,
        days: 7,
      );
    }
  }

  void _updateNextPrayer() {
    if (_prayerTimes.isEmpty) return;
    final now = DateTime.now();
    final currentTime = DateFormat('HH:mm').format(now);
    List<String> prayerKeys = ["prayer_fajr", "prayer_sunrise", "prayer_dhuhr", "prayer_asr", "prayer_maghrib", "prayer_isha"];
    String nextKey = "prayer_fajr";

    for (String key in prayerKeys) {
      if (currentTime.compareTo(_prayerTimes[key]!) < 0) {
        nextKey = key;
        break;
      }
    }
    setState(() { _nextPrayerName = nextKey; });
  }

  void _calculateTimeLeft() {
    if (_prayerTimes.isEmpty || _nextPrayerName.isEmpty) return;
    final now = DateTime.now();
    final nextTimeStr = _prayerTimes[_nextPrayerName]!;
    final parts = nextTimeStr.split(':');
    final prayerTime = DateTime(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
    var targetTime = prayerTime;
    if (targetTime.isBefore(now)) { targetTime = targetTime.add(const Duration(days: 1)); }
    Duration diff = targetTime.difference(now);
    if (mounted) {
      setState(() { _timeLeft = _formatDuration(diff); });
      if (diff.inSeconds <= 0) { _updateNextPrayer(); }
    }
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    return "${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) => _calculateTimeLeft());
  }

  // ===========================================================================
  // 🎨 عناصر التصميم
  // ===========================================================================
  // أرقام عربية-هندية في اللغة العربية (يبقى الفاصل : كما هو)
  String _digits(String s, String lang) {
    if (lang != 'ar') return s;
    const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s.replaceAllMapped(RegExp(r'[0-9]'), (m) => ar[int.parse(m[0]!)]);
  }

  Widget _background(_PPalette p) {
    return Stack(
      children: [
        Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
        Positioned.fill(child: Container(color: p.overlay)),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(child: CustomPaint(painter: _PStarPainter(p.pattern))),
          ),
        ),
      ],
    );
  }

  Widget _ornamentDivider(_PPalette p) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1.3,
            decoration: BoxDecoration(gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.0), p.gold.withValues(alpha: 0.8)])),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 20, color: p.gold, height: 1.0)),
        ),
        Expanded(
          child: Container(
            height: 1.3,
            decoration: BoxDecoration(gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.8), p.gold.withValues(alpha: 0.0)])),
          ),
        ),
      ],
    );
  }

  Widget _roundButton(_PPalette p, IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [p.tileA, p.tileB]),
            border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.3),
          ),
          child: Icon(icon, size: 20, color: p.gold),
        ),
      ),
    );
  }

  // ميدالية ذهبية بأيقونة
  Widget _medallion(_PPalette p, IconData icon, {double size = 48, bool filled = false}) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: _pGoldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? null : p.tileA,
              gradient: filled
                  ? const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)], begin: Alignment.topLeft, end: Alignment.bottomRight)
                  : null,
            ),
          ),
          Icon(icon, size: size * 0.46, color: filled ? _pOnGold : p.gold),
        ],
      ),
    );
  }

  Widget _buildHeader(_PPalette p, bool isRtl, AppLocalizations? localizations) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          _roundButton(
            p,
            isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
                () => Navigator.maybePop(context),
          ),
          Expanded(
            child: Center(
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ).createShader(bounds),
                child: Text(
                  localizations?.translate('prayer_times_title') ?? "مواقيت الصلاة",
                  style: const TextStyle(
                    fontFamily: 'Zakhrfa',
                    fontSize: 30,
                    color: Colors.white,
                    shadows: [Shadow(color: Color(0x55000000), offset: Offset(0, 2), blurRadius: 3)],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  // بطاقة الموقع: كبسولة بإطار ذهبي
  Widget _buildLocationCard(_PPalette p) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), offset: const Offset(0, 3), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Icon(Icons.location_on_rounded, color: p.gold, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "$_selectedCity - $_selectedCountry",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: _uiFont, fontWeight: FontWeight.bold, fontSize: 14, color: p.text),
            ),
          ),
        ],
      ),
    );
  }

  // بطاقة العدّ التنازلي بحلقة ذهبية: اسم الصلاة القادمة والوقت المتبقي
  Widget _buildCountdownCard(_PPalette p, String lang, String remainingLabel, String nextPrayerName) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _pGoldRing),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), offset: const Offset(0, 6), blurRadius: 12)],
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(23.5),
          gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _medallion(p, _prayerIcons[_nextPrayerName] ?? Icons.access_time_rounded, size: 46, filled: true),
                const SizedBox(width: 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        remainingLabel,
                        style: TextStyle(fontFamily: _uiFont, fontSize: 12.5, color: p.muted, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        nextPrayerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: _uiFont, fontSize: 21, color: p.gold, fontWeight: FontWeight.bold, height: 1.25),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _ornamentDivider(p),
            const SizedBox(height: 4),
            Directionality(
              textDirection: ui.TextDirection.ltr,
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFE082), Color(0xFFD4AF37), Color(0xFF8B6508)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ).createShader(bounds),
                child: Text(
                  _digits(_timeLeft, lang),
                  style: TextStyle(
                    fontFamily: _uiFont,
                    fontSize: 46,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.2,
                    letterSpacing: 1.5,
                    shadows: const [Shadow(color: Color(0x33000000), offset: Offset(0, 3), blurRadius: 4)],
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const Map<String, List<String>> _trackerTexts = {
    'ar': ['متتبع الصلوات', 'علّم صلواتك وتابع التزامك'],
    'en': ['Prayer Tracker', 'Mark your prayers and track your streak'],
    'fr': ['Suivi des prières', 'Cochez vos prières et suivez votre série'],
    'hi': ['नमाज़ ट्रैकर', 'अपनी नमाज़ें चिह्नित करें और निरंतरता देखें'],
  };

  // بطاقة تفتح متتبع الصلوات
  Widget _buildTrackerEntry(_PPalette p, String lang) {
    final List<String> t = _trackerTexts[lang] ?? _trackerTexts['ar']!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PrayerTrackerScreen())),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.3),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), offset: const Offset(0, 3), blurRadius: 8)],
            ),
            child: Row(
              children: [
                Icon(Icons.fact_check_rounded, color: p.gold, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t[0], style: TextStyle(fontFamily: _uiFont, fontWeight: FontWeight.bold, fontSize: 16, color: p.text)),
                      const SizedBox(height: 2),
                      Text(t[1], style: TextStyle(fontFamily: _uiFont, fontSize: 12, color: p.muted)),
                    ],
                  ),
                ),
                Icon(lang == 'ar' ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: p.gold),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(_PPalette p, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(fontFamily: _uiFont, fontWeight: FontWeight.bold, color: p.gold, fontSize: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 1.3,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.7), p.gold.withValues(alpha: 0.0)])),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerListItem(_PPalette p, String key, String name, String time, bool isNext, String lang) {
    final Widget content = Row(
      children: [
        _medallion(p, _prayerIcons[key] ?? Icons.access_time_rounded, size: 46, filled: isNext),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                style: TextStyle(fontFamily: _uiFont, fontWeight: FontWeight.bold, color: p.text, fontSize: 18),
              ),
              if (isNext)
                Container(
                  margin: const EdgeInsets.only(top: 3),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _nextLabels[lang] ?? _nextLabels['ar']!,
                    style: const TextStyle(fontFamily: _uiFont, fontSize: 10.5, fontWeight: FontWeight.bold, color: _pOnGold),
                  ),
                ),
            ],
          ),
        ),
        Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Text(
            _digits(time, lang),
            style: TextStyle(fontFamily: _uiFont, fontWeight: FontWeight.bold, color: p.gold, fontSize: 22),
          ),
        ),
      ],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(isNext ? 2.5 : 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: isNext ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _pGoldRing) : null,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isNext ? 0.16 : 0.08), offset: const Offset(0, 4), blurRadius: 9)],
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isNext ? 17.5 : 20),
          gradient: LinearGradient(
            colors: isNext
                ? [p.gold.withValues(alpha: 0.18), p.tileB]
                : [p.tileA, p.tileB],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: isNext ? null : Border.all(color: p.gold.withValues(alpha: 0.4), width: 1.2),
        ),
        child: content,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final bool isRtl = lang == 'ar';
    final _PPalette p = _PPalette.of(_currentTheme);

    String translatedNextPrayer = localizations?.translate(_nextPrayerName) ?? _nextPrayerName;
    final String remainingLabel = localizations?.translate('remaining_to') ?? 'متبقي على';

    return Directionality(
      textDirection: isRtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        body: Stack(
          children: [
            Positioned.fill(child: _background(p)),
            SafeArea(
              child: Column(
                children: [
                  _buildHeader(p, isRtl, localizations),
                  Expanded(
                    child: _isLoading
                        ? Center(child: CircularProgressIndicator(color: p.gold))
                        : ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(0, 6, 0, 30),
                      children: [
                        _buildLocationCard(p),
                        _buildCountdownCard(p, lang, remainingLabel, translatedNextPrayer),
                        _buildSectionTitle(p, localizations?.translate('today_prayers') ?? "مواقيت اليوم"),
                        ..._prayerTimes.entries.map((entry) {
                          String translatedPrayerName = localizations?.translate(entry.key) ?? entry.key;
                          bool isNext = (entry.key == _nextPrayerName);
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _buildPrayerListItem(p, entry.key, translatedPrayerName, entry.value, isNext, lang),
                          );
                        }),
                        _buildTrackerEntry(p, lang),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}