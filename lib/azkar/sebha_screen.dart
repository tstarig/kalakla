import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_localizations.dart';

// ==========================================
// 🌟 أدوات التصميم (نفس لغة شاشات المصحف: ذهب، لوحات متدرجة، زخرفة نجوم)
// ==========================================
class _SPalette {
  final Color bg;
  final Color overlay;
  final Color pattern;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const _SPalette({
    required this.bg,
    required this.overlay,
    required this.pattern,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  static _SPalette of(String theme) {
    switch (theme) {
      case 'dark':
        return const _SPalette(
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
        return const _SPalette(
          bg: Color(0xFFE8F5E9),
          overlay: Color(0xD9E8F5E9),
          pattern: Color(0x1A1B5E20),
          gold: Color(0xFF9A7B16),
          tileA: Color(0xFFFFFFFF),
          tileB: Color(0xFFEAF5EA),
          text: Color(0xFF1B3A1F),
          muted: Color(0xFF4E6B52),
        );
      case 'colorful':
        return const _SPalette(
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
        return const _SPalette(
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

const Color _sOnGold = Color(0xFF3E2A12);
const List<Color> _sGoldGradient = [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)];
const List<Color> _sGoldRing = [Color(0xFFFFE08A), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFF4D77B), Color(0xFFD4AF37)];

// زخرفة هندسية (نجوم ثمانية) باهتة خلف المحتوى
class _SStarPainter extends CustomPainter {
  final Color color;
  const _SStarPainter(this.color);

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
  bool shouldRepaint(covariant _SStarPainter oldDelegate) => oldDelegate.color != color;
}

// حلقة تقدّم ذهبية حول زر السبحة (تكتمل كل 100 تسبيحة)
class _SProgressRingPainter extends CustomPainter {
  final double progress; // 0..1
  final Color gold;
  const _SProgressRingPainter({required this.progress, required this.gold});

  @override
  void paint(Canvas canvas, Size size) {
    const double stroke = 7;
    final Rect rect = Offset.zero & size;
    final Rect arcRect = rect.deflate(stroke / 2);

    canvas.drawArc(
      arcRect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = gold.withValues(alpha: 0.18),
    );

    if (progress <= 0) return;
    canvas.drawArc(
      arcRect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..shader = const SweepGradient(
          startAngle: 0,
          endAngle: math.pi * 2,
          colors: [Color(0xFFFFE08A), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFFFE08A)],
          transform: GradientRotation(-math.pi / 2),
        ).createShader(arcRect),
    );
  }

  @override
  bool shouldRepaint(covariant _SProgressRingPainter old) => old.progress != progress || old.gold != gold;
}

class SebhaScreen extends StatefulWidget {
  const SebhaScreen({super.key});

  @override
  State<SebhaScreen> createState() => _SebhaScreenState();
}

class _SebhaScreenState extends State<SebhaScreen> with SingleTickerProviderStateMixin {
  int counter = 0;
  String _currentZikr = "سبحان الله";

  final List<String> _zikrList = [
    "سبحان الله",
    "الحمد لله",
    "لا إله إلا الله",
    "الله أكبر",
    "أستغفر الله",
    "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ",
  ];

  int _sebhaStyle = 0; // 0 لـ 32.png، 1 لـ 33.jpg، 2 لـ 34.png، 3 بسيط
  bool _isSoundEnabled = true;

  String _currentTheme = 'classic';

  late AnimationController _scaleController;

  // 🔊 مجمّع صوت التكّة (ملف حقيقي بدل صوت النظام الذي قد يكون صامتاً)
  AudioPool? _clickPool;

  // 🌟 اسم الخط الموحّد للواجهة (كان "Cairo" وهو غير معرّف بـ pubspec.yaml)
  static const String _uiFont = 'KSARegularBold';

  // 🌟 أسماء الأشهر لكل لغة، تُستخدم لعرض الشهر الحالي ديناميكيًا بدل قيمة ثابتة
  static const Map<String, List<String>> _monthNames = {
    'ar': ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'],
    'en': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    'fr': ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Août', 'Sep', 'Oct', 'Nov', 'Déc'],
    'hi': ['जनवरी', 'फरवरी', 'मार्च', 'अप्रैल', 'मई', 'जून', 'जुलाई', 'अगस्त', 'सितंबर', 'अक्टूबर', 'नवंबर', 'दिसंबर'],
  };

  @override
  void initState() {
    super.initState();
    _loadSettings().then((_) {
      _loadStatisticsForZikr(_currentZikr);
    });

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.08,
    );
    _initClickSound();
  }

  Future<void> _initClickSound() async {
    try {
      // المسار نسبةً إلى مجلد assets/
      _clickPool = await AudioPool.createFromAsset(
        path: 'sounds/tasbeeh_click.wav',
        maxPlayers: 4,
      );
      debugPrint('✅ تم تجهيز صوت السبحة');
    } catch (e) {
      debugPrint('❌ تعذّر تجهيز صوت السبحة: $e');
    }
  }

  Future<void> _playClick() async {
    final AudioPool? pool = _clickPool;
    if (pool != null) {
      try {
        await pool.start(volume: 1.0);
        return;
      } catch (e) {
        debugPrint('❌ تعذّر تشغيل صوت السبحة: $e');
      }
    }
    SystemSound.play(SystemSoundType.click); // احتياط إن لم يتوفر الملف
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    String theme = prefs.getString('app_theme') ?? 'classic';
    int savedStyle = prefs.getInt('sebha_style_mode') ?? 0;
    bool soundState = prefs.getBool('sebha_sound_enabled') ?? true;

    if (!mounted) return;
    setState(() {
      _sebhaStyle = savedStyle;
      _isSoundEnabled = soundState;
      _currentTheme = theme;
    });
  }

  Future<void> _toggleSound() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isSoundEnabled = !_isSoundEnabled;
    });
    await prefs.setBool('sebha_sound_enabled', _isSoundEnabled);
    HapticFeedback.selectionClick();
  }

  Future<void> _loadStatisticsForZikr(String zikr) async {
    final prefs = await SharedPreferences.getInstance();
    int savedCounter = prefs.getInt('counter_$zikr') ?? 0;

    if (!mounted) return;
    setState(() {
      _currentZikr = zikr;
      counter = savedCounter;
    });
  }

  // 🌟 استُخرجت هذي الدالة من _updateStatistics عشان تُستخدم لأي ذكر،
  // مو بس الذكر النشط حاليًا — تحل مشكلة عرض إحصائيات قديمة (stale) بجدول الإحصائيات.
  Future<void> _resetPeriodStatsIfNeeded(SharedPreferences prefs, String zikr, DateTime now) async {
    String todayKey = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    int weekOfYear = ((now.difference(DateTime(now.year, 1, 1)).inDays) / 7).ceil();
    String currentWeekKey = "${now.year}-W$weekOfYear";
    String currentMonthKey = "${now.year}-${now.month.toString().padLeft(2, '0')}";
    String currentYearKey = "${now.year}";

    String? lastDay = prefs.getString('last_day_key_$zikr');
    if (lastDay != todayKey) {
      await prefs.setString('last_day_key_$zikr', todayKey);
      await prefs.setInt('daily_stat_$zikr', 0);
    }

    String? lastWeek = prefs.getString('last_week_key_$zikr');
    if (lastWeek != currentWeekKey) {
      await prefs.setString('last_week_key_$zikr', currentWeekKey);
      await prefs.setInt('weekly_stat_$zikr', 0);
    }

    String? lastMonth = prefs.getString('last_month_key_$zikr');
    if (lastMonth != currentMonthKey) {
      await prefs.setString('last_month_key_$zikr', currentMonthKey);
      await prefs.setInt('monthly_stat_$zikr', 0);
    }

    String? lastYear = prefs.getString('last_year_key_$zikr');
    if (lastYear != currentYearKey) {
      await prefs.setString('last_year_key_$zikr', currentYearKey);
      await prefs.setInt('yearly_stat_$zikr', 0);
    }
  }

  Future<void> _updateStatistics() async {
    final prefs = await SharedPreferences.getInstance();
    DateTime now = DateTime.now();

    await _resetPeriodStatsIfNeeded(prefs, _currentZikr, now);

    int currentCounter = prefs.getInt('counter_$_currentZikr') ?? 0;
    int dailyStat = prefs.getInt('daily_stat_$_currentZikr') ?? 0;
    int weeklyStat = prefs.getInt('weekly_stat_$_currentZikr') ?? 0;
    int monthlyStat = prefs.getInt('monthly_stat_$_currentZikr') ?? 0;
    int yearlyStat = prefs.getInt('yearly_stat_$_currentZikr') ?? 0;

    currentCounter++;
    dailyStat++;
    weeklyStat++;
    monthlyStat++;
    yearlyStat++;

    if (!mounted) return;
    setState(() {
      counter = currentCounter;
    });

    await prefs.setInt('counter_$_currentZikr', currentCounter);
    await prefs.setInt('daily_stat_$_currentZikr', dailyStat);
    await prefs.setInt('weekly_stat_$_currentZikr', weeklyStat);
    await prefs.setInt('monthly_stat_$_currentZikr', monthlyStat);
    await prefs.setInt('yearly_stat_$_currentZikr', yearlyStat);

    if (!mounted) return;
    if (currentCounter > 0 && currentCounter % 100 == 0) {
      _showCelebrationDialog(currentCounter);
    }
  }

  void _resetCurrentZikrCounter() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      counter = 0;
    });
    await prefs.setInt('counter_$_currentZikr', 0);
  }

  // ===========================================================================
  // 🎨 عناصر مشتركة بتصميم المصحف
  // ===========================================================================
  String _digits(int n, String lang) {
    final String s = n.toString();
    if (lang != 'ar') return s;
    const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s.split('').map((String ch) => ar[int.parse(ch)]).join();
  }

  Widget _ornamentDivider(_SPalette p) {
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

  Widget _background(_SPalette p) {
    return Stack(
      children: [
        Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
        Positioned.fill(child: Container(color: p.overlay)),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(child: CustomPaint(painter: _SStarPainter(p.pattern))),
          ),
        ),
      ],
    );
  }

  // زر دائري بحلقة ذهبية (رجوع، صوت، تصميم)
  Widget _roundButton(_SPalette p, IconData icon, VoidCallback onTap) {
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

  // زر كبسولة بإطار ذهبي (تصفير، إحصائيات)
  Widget _pillButton(_SPalette p, IconData icon, String label, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.4),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), offset: const Offset(0, 3), blurRadius: 8)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: p.gold, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(fontFamily: _uiFont, fontWeight: FontWeight.bold, color: p.text, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ميدالية ذهبية بأيقونة (للنوافذ)
  Widget _medallion(_SPalette p, IconData icon, {double size = 56}) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: _sGoldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(shape: BoxShape.circle, color: p.tileA),
          ),
          Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: size * 0.8, height: 1.0, color: p.gold.withValues(alpha: 0.16))),
          Icon(icon, size: size * 0.46, color: p.gold),
        ],
      ),
    );
  }

  Widget _goldButton(String label, VoidCallback onTap, {bool expand = false}) {
    final Widget btn = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Center(
            child: Text(label, style: const TextStyle(fontFamily: _uiFont, fontSize: 15, fontWeight: FontWeight.bold, color: _sOnGold)),
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: btn) : btn;
  }

  // ===========================================================================
  // 🎉 النوافذ
  // ===========================================================================
  void _showCelebrationDialog(int milestone) {
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    final lang = Localizations.localeOf(context).languageCode;
    final _SPalette p = _SPalette.of(_currentTheme);

    final titles = {
      'ar': 'مبارك إنجازك!',
      'en': 'Congratulations!',
      'fr': 'Félicitations !',
      'hi': 'बधाई हो!',
    };

    final String n = _digits(milestone, lang);
    final contents = {
      'ar': '✨ رائع جداً! لقد أتممت $n تسبيحة من ذكر ("$_currentZikr"). استمر، فقلبك يطمئن بذكر الله.',
      'en': '✨ Wonderful! You completed $milestone praises of ("$_currentZikr"). Keep going.',
      'fr': '✨ Excellent ! $milestone louanges de ("$_currentZikr") complétées.',
      'hi': '✨ बहुत बढ़िया! आपने ("$_currentZikr") की $milestone तसबीह पूरी की।',
    };

    final actions = {
      'ar': 'استمر',
      'en': 'Continue',
      'fr': 'Continuer',
      'hi': 'जारी रखें',
    };

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _sGoldRing),
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(23),
              gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _medallion(p, Icons.workspace_premium, size: 64),
                const SizedBox(height: 14),
                Text(
                  titles[lang] ?? titles['ar']!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 19, color: p.gold, fontFamily: _uiFont, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _ornamentDivider(p),
                const SizedBox(height: 12),
                Text(
                  contents[lang] ?? contents['ar']!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.7, color: p.text, fontFamily: _uiFont),
                ),
                const SizedBox(height: 18),
                _goldButton(actions[lang] ?? actions['ar']!, () => Navigator.of(dialogContext).pop()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showStyleSelectorDialog() {
    final lang = Localizations.localeOf(context).languageCode;
    final _SPalette p = _SPalette.of(_currentTheme);
    final dialogTitles = {
      'ar': 'اختر تصميم السبحة',
      'en': 'Choose Sebha Design',
      'fr': 'Choisir le design du chapelet',
      'hi': 'तसबीह डिज़ाइन चुनें',
    };

    final styleNames = {
      'en': ['Classic Sebha', 'Pearl Sebha', 'Electronic Sebha', 'Simple Sebha'],
      'fr': ['Chapelet classique', 'Chapelet perles', 'Chapelet électronique', 'Chapelet simple'],
      'hi': ['क्लासिक तसबीह', 'मोती तसबीह', 'इलेक्ट्रॉनिक तसबीह', 'सरल तसबीह'],
      'ar': ['سبحة', 'سبحة لؤلؤة', 'السبحة الالكترونية', 'سبحة بسيطة'],
    };
    final currentNames = styleNames[lang] ?? styleNames['ar']!;

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _sGoldRing),
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(23),
                gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      dialogTitles[lang] ?? dialogTitles['ar']!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.gold, fontFamily: _uiFont, fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    _ornamentDivider(p),
                    const SizedBox(height: 10),
                    _buildStyleOptionTile(p, 0, currentNames[0], "assets/images/32.png", dialogContext),
                    _buildStyleOptionTile(p, 1, currentNames[1], "assets/images/33.jpg", dialogContext),
                    _buildStyleOptionTile(p, 2, currentNames[2], "assets/images/34.png", dialogContext),
                    _buildStyleOptionTile(p, 3, currentNames[3], "assets/images/36.png", dialogContext),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStyleOptionTile(_SPalette p, int styleIndex, String title, String imagePath, BuildContext dialogContext) {
    final bool isSelected = _sebhaStyle == styleIndex;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('sebha_style_mode', styleIndex);
        if (!mounted) return;
        setState(() {
          _sebhaStyle = styleIndex;
        });
        if (dialogContext.mounted) {
          Navigator.of(dialogContext).pop();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? p.gold.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? p.gold : p.gold.withValues(alpha: 0.25), width: isSelected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: _sGoldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: ClipOval(
                child: Image.asset(imagePath, width: 38, height: 38, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: p.text,
                  fontFamily: _uiFont,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected) Icon(Icons.check_circle_rounded, color: p.gold, size: 22),
          ],
        ),
      ),
    );
  }

  void _showStatisticsBottomSheet() async {
    final prefs = await SharedPreferences.getInstance();
    DateTime now = DateTime.now();
    if (!mounted) return;
    final lang = Localizations.localeOf(context).languageCode;
    final _SPalette p = _SPalette.of(_currentTheme);

    String shortDate = "${_digits(now.day, lang)}/${_digits(now.month, lang)}";
    int weekOfMonth = ((now.day - 1) / 7).floor() + 1;
    String shortWeek = lang == 'ar' ? 'أسبوع ${_digits(weekOfMonth, lang)}' : 'Week $weekOfMonth';

    final titles = {
      'ar': 'الإحصائيات  للأذكار',
      'en': ' Zikr Statistics',
      'fr': 'Statis_Zikr',
      'hi': 'संचित ज़िक्र आँकड़े',
    };

    final headerZikr = {'ar': 'الذكر', 'en': 'Zikr', 'fr': 'Zikr', 'hi': 'ज़िक्र'};
    final closeBtn = {'ar': 'إغلاق', 'en': 'Close', 'fr': 'Fermer', 'hi': 'बंद करें'};

    // 🌟 الشهر والسنة الحاليين ديناميكيًا بدل قيمة ثابتة "سبتمبر" / "2026"
    final monthList = _monthNames[lang] ?? _monthNames['ar']!;
    final String currentMonthLabel = monthList[now.month - 1];
    final String currentYearLabel = _digits(now.year, lang);

    // 🌟 تحديث/تصفير الفترات المنتهية لكل ذكر بالقائمة قبل عرضها،
    // عشان ما يظهر رقم "اليوم" أو "الأسبوع" قديم (stale) لذكر ما سُبِّح فيه اليوم.
    for (String zikr in _zikrList) {
      await _resetPeriodStatsIfNeeded(prefs, zikr, now);
    }

    final List<Map<String, dynamic>> allStats = [];
    for (String zikr in _zikrList) {
      int dCount = prefs.getInt('daily_stat_$zikr') ?? 0;
      int wCount = prefs.getInt('weekly_stat_$zikr') ?? 0;
      int mCount = prefs.getInt('monthly_stat_$zikr') ?? 0;
      int yCount = prefs.getInt('yearly_stat_$zikr') ?? 0;
      allStats.add({
        'zikr': zikr,
        'daily': dCount,
        'weekly': wCount,
        'monthly': mCount,
        'yearly': yCount,
      });
    }

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.only(top: 2.5),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _sGoldRing),
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.gold.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _medallion(p, Icons.bar_chart_rounded, size: 40),
                        const SizedBox(width: 10),
                        Text(
                          titles[lang] ?? titles['ar']!,
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: p.gold, fontFamily: _uiFont),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _ornamentDivider(p),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
                        color: p.tileA.withValues(alpha: 0.6),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16.5),
                        child: Table(
                          border: TableBorder(
                            horizontalInside: BorderSide(color: p.gold.withValues(alpha: 0.2), width: 1),
                          ),
                          columnWidths: const {
                            0: FlexColumnWidth(2.0),
                            1: FlexColumnWidth(1.1),
                            2: FlexColumnWidth(1.2),
                            3: FlexColumnWidth(1.2),
                            4: FlexColumnWidth(1.1),
                          },
                          children: [
                            TableRow(
                              decoration: BoxDecoration(color: p.gold.withValues(alpha: 0.16)),
                              children: [
                                _tableHeaderCell(p, headerZikr[lang] ?? 'الذكر'),
                                _tableHeaderCell(p, shortDate),
                                _tableHeaderCell(p, shortWeek),
                                _tableHeaderCell(p, currentMonthLabel),
                                _tableHeaderCell(p, currentYearLabel),
                              ],
                            ),
                            for (var stat in allStats)
                              TableRow(
                                decoration: BoxDecoration(
                                  color: stat['zikr'] == _currentZikr ? p.gold.withValues(alpha: 0.12) : Colors.transparent,
                                ),
                                children: [
                                  _tableBodyCell(p, stat['zikr'], isBold: stat['zikr'] == _currentZikr),
                                  _tableBodyCell(p, _digits(stat['daily'] as int, lang), isBold: stat['zikr'] == _currentZikr),
                                  _tableBodyCell(p, _digits(stat['weekly'] as int, lang), isBold: stat['zikr'] == _currentZikr),
                                  _tableBodyCell(p, _digits(stat['monthly'] as int, lang), isBold: stat['zikr'] == _currentZikr),
                                  _tableBodyCell(p, _digits(stat['yearly'] as int, lang), isBold: stat['zikr'] == _currentZikr),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    _goldButton(closeBtn[lang] ?? 'إغلاق', () => Navigator.of(sheetContext).pop(), expand: true),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tableHeaderCell(_SPalette p, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.bold, color: p.gold, fontFamily: _uiFont, fontSize: 12),
      ),
    );
  }

  Widget _tableBodyCell(_SPalette p, String text, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: p.text,
          fontFamily: _uiFont,
          fontSize: 13,
          fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _clickPool?.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _incrementCounter() {
    if (_isSoundEnabled) {
      _playClick();
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }

    _scaleController.forward().then((_) => _scaleController.reverse());
    _updateStatistics();
  }

  // ===========================================================================
  // 🖼️ الواجهة
  // ===========================================================================
  Widget _buildHeader(_SPalette p, bool isRtl, AppLocalizations? localizations) {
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
                  localizations?.translate('sebha_title') ?? "السبحة",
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
          _roundButton(p, _isSoundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded, _toggleSound),
          const SizedBox(width: 8),
          _roundButton(p, Icons.palette_outlined, () {
            HapticFeedback.selectionClick();
            _showStyleSelectorDialog();
          }),
        ],
      ),
    );
  }

  // بطاقة الذكر الحالي بحلقة ذهبية؛ الضغط ينتقل للذكر التالي
  Widget _buildZikrCard(_SPalette p) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        int next = (_zikrList.indexOf(_currentZikr) + 1) % _zikrList.length;
        _loadStatisticsForZikr(_zikrList[next]);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 28),
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _sGoldRing),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.14), offset: const Offset(0, 5), blurRadius: 10)],
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19.5),
            gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
          ),
          child: Row(
            children: [
              Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 22, color: p.gold, height: 1.0)),
              const SizedBox(width: 8),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
                  child: FittedBox(
                    key: ValueKey<String>(_currentZikr),
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _currentZikr,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 28, height: 1.5, fontWeight: FontWeight.bold, color: p.text),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.sync_rounded, size: 20, color: p.gold),
            ],
          ),
        ),
      ),
    );
  }

  // نقاط تدل على الذكر الحالي، والضغط على أي نقطة ينتقل إليه
  Widget _buildZikrDots(_SPalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < _zikrList.length; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              _loadStatisticsForZikr(_zikrList[i]);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3.5, vertical: 8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: _zikrList[i] == _currentZikr ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: _zikrList[i] == _currentZikr ? p.gold : p.gold.withValues(alpha: 0.28),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCounter(_SPalette p, String lang, AppLocalizations? localizations) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 60),
          child: _ornamentDivider(p),
        ),
        const SizedBox(height: 6),
        Text(
          localizations?.translate('counter_label') ?? "عدد التسبيحات",
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: p.muted, fontFamily: _uiFont),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: ShaderMask(
            key: ValueKey<int>(counter),
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFFFE082), Color(0xFFD4AF37), Color(0xFF8B6508)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ).createShader(bounds),
            child: Text(
              _digits(counter, lang),
              style: const TextStyle(
                fontFamily: _uiFont,
                fontSize: 84,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.15,
                shadows: [Shadow(color: Color(0x33000000), offset: Offset(0, 3), blurRadius: 4)],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSebhaImageWidget(_SPalette p) {
    String? imagePath;
    if (_sebhaStyle == 0) {
      imagePath = "assets/images/32.png";
    } else if (_sebhaStyle == 1) {
      imagePath = "assets/images/33.jpg";
    } else if (_sebhaStyle == 2) {
      imagePath = "assets/images/34.png";
    } else if (_sebhaStyle == 3) {
      imagePath = null;
    }

    // التقدّم داخل المئة الحالية (يكتمل عند 100 و200 ...)
    final double progress = counter == 0 ? 0.0 : ((counter - 1) % 100 + 1) / 100.0;
    const double ringSize = 252;

    return AnimatedBuilder(
      animation: _scaleController,
      builder: (context, child) => Transform.scale(scale: 1.0 - _scaleController.value, child: child),
      child: GestureDetector(
        onTap: _incrementCounter,
        child: SizedBox(
          width: ringSize,
          height: ringSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // حلقة التقدّم الذهبية
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => CustomPaint(
                    painter: _SProgressRingPainter(progress: value, gold: p.gold),
                  ),
                ),
              ),
              // الإطار الذهبي والقرص الداخلي
              Container(
                width: 224,
                height: 224,
                padding: const EdgeInsets.all(3.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _sGoldRing),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), offset: const Offset(0, 8), blurRadius: 14)],
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                  ),
                  child: ClipOval(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 190, height: 1.0, color: p.gold.withValues(alpha: 0.10))),
                        Padding(
                          padding: const EdgeInsets.all(18.0),
                          child: imagePath != null
                              ? Image.asset(imagePath, fit: BoxFit.contain)
                              : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2.5),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(colors: _sGoldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
                                  ),
                                  child: ClipOval(
                                    child: Image.asset("assets/images/36.png", width: 56, height: 56, fit: BoxFit.cover),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  "سَبِّحْ بِاسْمِ رَبِّكَ",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: p.gold,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'ScheherazadeBold',
                                    fontSize: 17,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final bool isRtl = lang == 'ar';
    final _SPalette p = _SPalette.of(_currentTheme);

    final resetTxts = {'ar': 'تصفير', 'en': 'Reset', 'fr': 'Réinitialiser', 'hi': 'रीसेट'};
    final statsTxts = {'ar': 'الإحصائيات', 'en': 'Statistics', 'fr': 'Statis_', 'hi': 'आँकड़े'};

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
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
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildZikrCard(p),
                            _buildZikrDots(p),
                            const SizedBox(height: 8),
                            _buildCounter(p, lang, localizations),
                            const SizedBox(height: 14),
                            _buildSebhaImageWidget(p),
                            const SizedBox(height: 26),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _pillButton(p, Icons.refresh_rounded, resetTxts[lang] ?? 'تصفير', () {
                                  HapticFeedback.heavyImpact();
                                  _resetCurrentZikrCounter();
                                }),
                                const SizedBox(width: 14),
                                _pillButton(p, Icons.bar_chart_rounded, statsTxts[lang] ?? 'الإحصائيات', () {
                                  HapticFeedback.mediumImpact();
                                  _showStatisticsBottomSheet();
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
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