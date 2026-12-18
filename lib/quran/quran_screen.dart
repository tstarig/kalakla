import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:screenshot/screenshot.dart';
import 'package:audioplayers/audioplayers.dart';
import '../core/app_localizations.dart';
import '../core/db_helper.dart';
import 'quran_audio.dart';

// مصحف المدينة الشائع يتكون من 604 صفحات.
const int _quranTotalPages = 604;

List<int> _parseValidBookmarkPages(List<String> values) {
  final pages = <int>{};
  for (final value in values) {
    final page = int.tryParse(value.trim());
    if (page != null && page >= 1 && page <= _quranTotalPages) {
      pages.add(page);
    }
  }
  final result = pages.toList()..sort();
  return result;
}

// ==========================================
// 🌟 أدوات التصميم المشتركة لشاشات الفهرس والمرجعيات
// ==========================================
class _QPalette {
  final Color bg;
  final Color overlay;
  final Color pattern;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const _QPalette({
    required this.bg,
    required this.overlay,
    required this.pattern,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  static _QPalette of(String theme) {
    switch (theme) {
      case 'dark':
        return const _QPalette(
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
        return const _QPalette(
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
        return const _QPalette(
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
        return const _QPalette(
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

const Color _qOnGold = Color(0xFF3E2A12);
const List<Color> _qGoldGradient = [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)];

// أنواع السور (true = مكية) وعدد آياتها، بترتيب المصحف
const List<bool> _kSurahMeccan = [true, false, false, false, false, true, true, false, false, true, true, true, false, true, true, true, true, true, true, true, true, false, true, false, true, true, true, true, true, true, true, true, false, true, true, true, true, true, true, true, true, true, true, true, true, true, false, false, false, true, true, true, true, true, false, true, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true, true, true, true, false, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, false, false, true, true, true, true, true, true, true, true, true, true, false, true, true, true, true];
const List<int> _kSurahAyahTotals = [7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128, 111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73, 54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60, 49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, 44, 28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, 26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3, 6, 3, 5, 4, 5, 6];

const Map<String, Map<String, String>> _qTexts = {
  'ar': {
    'surahs': 'السور', 'marks': 'المرجعيات', 'meccan': 'مكية', 'medinan': 'مدنية', 'ayahs': 'آية', 'page': 'صفحة',
    'bm_title': 'الصفحة {p}', 'bm_sub': 'اضغط للانتقال المباشر',
    'bm_empty': 'ضع علامة على أي صفحة أثناء القراءة لتجدها هنا',
    'empty_db': 'لم يتم العثور على سور في قاعدة البيانات',
  },
  'en': {
    'surahs': 'Surahs', 'marks': 'Marks', 'meccan': 'Meccan', 'medinan': 'Medinan', 'ayahs': 'ayahs', 'page': 'Page',
    'bm_title': 'Page {p}', 'bm_sub': 'Tap to go directly',
    'bm_empty': 'Bookmark any page while reading to find it here',
    'empty_db': 'No surahs found in the database',
  },
  'fr': {
    'surahs': 'Sourates', 'marks': 'Favoris', 'meccan': 'Mecquoise', 'medinan': 'Médinoise', 'ayahs': 'versets', 'page': 'Page',
    'bm_title': 'Page {p}', 'bm_sub': 'Appuyez pour y aller',
    'bm_empty': 'Ajoutez un favori pendant la lecture pour le retrouver ici',
    'empty_db': 'Aucune sourate trouvée dans la base de données',
  },
  'hi': {
    'surahs': 'सूरा', 'marks': 'बुकमार्क', 'meccan': 'मक्की', 'medinan': 'मदनी', 'ayahs': 'आयतें', 'page': 'पृष्ठ',
    'bm_title': 'पृष्ठ {p}', 'bm_sub': 'सीधे जाने के लिए दबाएँ',
    'bm_empty': 'पढ़ते समय किसी भी पृष्ठ पर बुकमार्क लगाएँ',
    'empty_db': 'डेटाबेस में कोई सूरा नहीं मिली',
  },
};

Map<String, String> _qTr(String lang) => _qTexts[lang] ?? _qTexts['en']!;

String _qDigits(int n, String lang) {
  final String s = n.toString();
  if (lang != 'ar') return s;
  const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return s.split('').map((String ch) => ar[int.parse(ch)]).join();
}

// ميدالية ذهبية بداخلها رقم (أو أيقونة)
Widget _qMedallion(_QPalette p, {String? label, IconData? icon, double size = 54, double fontSize = 18}) {
  return SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: _qGoldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
        ),
        Container(
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(shape: BoxShape.circle, color: p.tileA),
        ),
        Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: size * 0.8, height: 1.0, color: p.gold.withValues(alpha: 0.16))),
        if (icon != null)
          Icon(icon, size: size * 0.42, color: p.gold)
        else
          Text(
            label ?? '',
            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: fontSize, fontWeight: FontWeight.bold, height: 1.0, color: p.gold),
          ),
      ],
    ),
  );
}

Widget _qOrnamentDivider(_QPalette p) {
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

BoxDecoration _qCardDecoration(_QPalette p, {double radius = 20}) {
  return BoxDecoration(
    gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), offset: const Offset(0, 4), blurRadius: 10)],
  );
}

// زخرفة هندسية (نجوم ثمانية) باهتة خلف المحتوى
class _QStarPainter extends CustomPainter {
  final Color color;
  const _QStarPainter(this.color);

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
        final double vx = c.dx + r * 1.4142135623730951 * _qCos(a);
        final double vy = c.dy + r * 1.4142135623730951 * _qSin(a);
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
  bool shouldRepaint(covariant _QStarPainter oldDelegate) => oldDelegate.color != color;
}

double _qCos(double x) => math.cos(x);
double _qSin(double x) => math.sin(x);

// خلفية موحّدة: الصورة + طبقة لون + زخرفة النجوم
Widget _qBackground(_QPalette p) {
  return Stack(
    children: [
      Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
      Positioned.fill(child: Container(color: p.overlay)),
      Positioned.fill(
        child: IgnorePointer(
          child: RepaintBoundary(child: CustomPaint(painter: _QStarPainter(p.pattern))),
        ),
      ),
    ],
  );
}

Future<String> _qLoadTheme() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('app_theme') ?? 'classic';
}

// ==========================================
// 1. شاشة فهرس السور والمرجعيات (SurahIndexScreen)
// ==========================================
class SurahIndexScreen extends StatefulWidget {
  const SurahIndexScreen({super.key});

  @override
  State<SurahIndexScreen> createState() => _SurahIndexScreenState();
}

class _SurahIndexScreenState extends State<SurahIndexScreen> {
  final PageController _pageController = PageController(initialPage: 0);
  int _currentIndex = 0;
  String _theme = 'classic';

  @override
  void initState() {
    super.initState();
    _initTheme();
  }

  Future<void> _initTheme() async {
    final String theme = await _qLoadTheme();
    if (mounted) setState(() => _theme = theme);
  }

  @override
  void dispose() {
    // 🌟 لمنع بقاء وضع ملء الشاشة معلقاً عند الخروج
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    _pageController.dispose();
    super.dispose();
  }

  void _navigateToTab(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildTabs(_QPalette p, String surahsText, String bookmarksText) {
    Widget tab(int i, IconData icon, String label) {
      final bool selected = _currentIndex == i;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _navigateToTab(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              gradient: selected ? const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]) : null,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: selected ? _qOnGold : p.gold),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'KSARegularBold',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: selected ? _qOnGold : p.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [p.tileA, p.tileB]),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
      ),
      child: Row(
        children: [
          tab(0, Icons.menu_book_rounded, surahsText),
          tab(1, Icons.bookmark_rounded, bookmarksText),
        ],
      ),
    );
  }

  Widget _buildHeader(_QPalette p, String lang, String surahsText, String bookmarksText) {
    final AppLocalizations? loc = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.maybePop(context),
                  child: Ink(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [p.tileA, p.tileB]),
                      border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.3),
                    ),
                    child: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: p.gold),
                  ),
                ),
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
                      loc?.translate('quran_menu') ?? "المصحف",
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
          const SizedBox(height: 10),
          _buildTabs(p, surahsText, bookmarksText),
          const SizedBox(height: 10),
          _qOrnamentDivider(p),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String currentLocale = Localizations.localeOf(context).languageCode;
    final Map<String, String> t = _qTr(currentLocale);
    final _QPalette p = _QPalette.of(_theme);

    return Directionality(
      textDirection: currentLocale == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        body: Stack(
          children: [
            Positioned.fill(child: _qBackground(p)),
            SafeArea(
              child: Column(
                children: [
                  _buildHeader(p, currentLocale, t['surahs']!, t['marks']!),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() {
                          _currentIndex = index;
                        });
                      },
                      children: const [
                        SurahListContent(),
                        BookmarksScreen(),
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

// ==========================================
// 2. محتوى قائمة السور (SurahListContent)
// ==========================================
class SurahListContent extends StatefulWidget {
  const SurahListContent({super.key});

  @override
  State<SurahListContent> createState() => _SurahListContentState();
}

class _SurahListContentState extends State<SurahListContent> {
  String _theme = 'classic';
  late final Future<List<Map<String, dynamic>>> _surahsFuture;

  @override
  void initState() {
    super.initState();
    _surahsFuture = QuranDbHelper.getSurahs();
    _initTheme();
  }

  Future<void> _initTheme() async {
    final String theme = await _qLoadTheme();
    if (mounted) setState(() => _theme = theme);
  }

  static const List<String> englishSurahNames = [
    "Al-Fatihah", "Al-Baqarah", "Aal-E-Imran", "An-Nisa'", "Al-Ma'idah", "Al-An'am", "Al-A'raf", "Al-Anfal", "At-Tawbah", "Yunus",
    "Hud", "Yusuf", "Ar-Ra'd", "Ibrahim", "Al-Hijr", "An-Nahl", "Al-Isra", "Al-Kahf", "Maryam", "Taha",
    "Al-Anbiya", "Al-Hajj", "Al-Mu'minun", "An-Nur", "Al-Furqan", "Ash-Shu'ara", "An-Naml", "Al-Qasas", "Al-Ankabut", "Ar-Rum",
    "Luqman", "As-Sajdah", "Al-Ahzab", "Saba", "Fatir", "Yas-in", "As-Saffat", "Sad", "Az-Zumar", "Ghafir",
    "Fussilat", "Ash-Shuraa", "Az-Zukhruf", "Ad-Dukhan", "Al-Jathiyah", "Al-Ahqaf", "Muhammad", "Al-Fath", "Al-Hujurat", "Qaf",
    "Ad-Dhariyat", "At-Tur", "An-Najm", "Al-Qamar", "Ar-Rahman", "Al-Waqi'ah", "Al-Hadid", "Al-Mujadila", "Al-Hashr", "Al-Mumtahina",
    "As-Saff", "Al-Jumu'ah", "Al-Munafiqun", "At-Taghabun", "At-Talaq", "At-Tahrim", "Al-Mulk", "Al-Qalam", "Al-Haqqah", "Al-Ma'arij",
    "Nuh", "Al-Jinn", "Al-Muzzammil", "Al-Muddaththir", "Al-Qiyamah", "Al-Insan", "Al-Mursalat", "An-Naba'", "An-Nazi'at", "'Abasa",
    "At-Takwir", "Al-Infitar", "Al-Mutaffifin", "Al-Inshiqaq", "Al-Buruj", "At-Tariq", "Al-A'la", "Al-Ghashiyah", "Al-Fajr", "Al-Balad",
    "Ash-Shams", "Al-Layl", "Ad-Duha", "Ash-Sharh", "At-Tin", "Al-Alaq", "Al-Qadr", "Al-Bayyinah", "Az-Zalzalah", "Al-Adiyat",
    "Al-Qari'ah", "At-Takathur", "Al-Asr", "Al-Humazah", "Al-Fil", "Quraysh", "Al-Ma'un", "Al-Kauthar", "Al-Kafirun", "An-Nasr",
    "Al-Masad", "Al-Ikhlas", "Al-Falaq", "An-Nas"
  ];

  Widget _buildSurahCard(_QPalette p, int surahNum, int pageNum, String lang) {
    final Map<String, String> t = _qTr(lang);

    String surahNameDisplay;
    if (lang == 'ar') {
      surahNameDisplay = surahNum == 102 ? String.fromCharCode(0xE102) : String.fromCharCode(0xE000 + surahNum);
    } else {
      if (surahNum >= 1 && surahNum <= englishSurahNames.length) {
        surahNameDisplay = englishSurahNames[surahNum - 1];
      } else {
        surahNameDisplay = "Surah $surahNum";
      }
    }

    final bool known = surahNum >= 1 && surahNum <= 114;
    final bool meccan = known ? _kSurahMeccan[surahNum - 1] : true;
    final int ayahCount = known ? _kSurahAyahTotals[surahNum - 1] : 0;
    final Color typeColor = meccan ? p.gold : const Color(0xFF2E9E57);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => QuranPageScreen(startPage: pageNum)),
            );
          },
          child: Ink(
            decoration: _qCardDecoration(p),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Row(
              children: [
                _qMedallion(p, label: _qDigits(surahNum, lang), size: 54, fontSize: surahNum >= 100 ? 15 : 18),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        surahNameDisplay,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: lang == 'ar' ? 'SurahNameV2' : 'ScheherazadeBold',
                          fontSize: lang == 'ar' ? 34 : 21,
                          height: 1.25,
                          color: p.text,
                          fontWeight: lang == 'ar' ? FontWeight.normal : FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: typeColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              meccan ? t['meccan']! : t['medinan']!,
                              style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, fontWeight: FontWeight.bold, color: typeColor),
                            ),
                          ),
                          if (known)
                            Text(
                              "${_qDigits(ayahCount, lang)} ${t['ayahs']}",
                              style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 52,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: p.gold.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.gold.withValues(alpha: 0.35), width: 1.0),
                  ),
                  child: Column(
                    children: [
                      Text(t['page']!, maxLines: 1, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 10, color: p.muted)),
                      const SizedBox(height: 1),
                      Text(
                        _qDigits(pageNum, lang),
                        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.gold, height: 1.1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String currentLocale = Localizations.localeOf(context).languageCode;
    final _QPalette p = _QPalette.of(_theme);

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _surahsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: p.gold));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              _qTr(currentLocale)['empty_db']!,
              style: TextStyle(color: p.text, fontFamily: 'KSARegularBold'),
            ),
          );
        }

        final dbSurahs = snapshot.data!;

        return ListView.builder(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          cacheExtent: 1200,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 50),
          itemCount: dbSurahs.length,
          itemBuilder: (context, index) {
            final surah = dbSurahs[index];
            final int surahNum = surah['number'] ?? (index + 1);
            final int pageNum = surah['page'] ?? 1;
            return _buildSurahCard(p, surahNum, pageNum, currentLocale);
          },
        );
      },
    );
  }
}

// ==========================================
// 3. شاشة المرجعيات (BookmarksScreen)
// ==========================================
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  String _theme = 'classic';

  @override
  void initState() {
    super.initState();
    _initTheme();
  }

  Future<void> _initTheme() async {
    final String theme = await _qLoadTheme();
    if (mounted) setState(() => _theme = theme);
  }

  Future<List<int>> _getBookmarksList() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> bookmarksStr = prefs.getStringList('saved_bookmarks_list') ?? [];
    List<int> bookmarks = _parseValidBookmarkPages(bookmarksStr);
    bookmarks.sort();
    return bookmarks;
  }

  Future<void> _removeBookmark(int pageNum) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> bookmarksStr = prefs.getStringList('saved_bookmarks_list') ?? [];
    List<int> bookmarks = _parseValidBookmarkPages(bookmarksStr);

    bookmarks.remove(pageNum);
    List<String> updatedStr = bookmarks.map((e) => e.toString()).toList();
    await prefs.setStringList('saved_bookmarks_list', updatedStr);

    setState(() {});
  }

  Widget _buildEmptyState(_QPalette p, Map<String, String> t) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _qMedallion(p, icon: Icons.bookmark_border_rounded, size: 84),
            const SizedBox(height: 22),
            Text(
              "وَذَكِّرْ فَإِنَّ الذِّكْرَىٰ تَنفَعُ الْمُؤْمِنِينَ (55)",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                height: 1.9,
                color: p.text,
                fontWeight: FontWeight.bold,
                fontFamily: 'ScheherazadeBold',
              ),
            ),
            const SizedBox(height: 10),
            Text(
              t['bm_empty']!,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, color: p.muted, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookmarkCard(_QPalette p, int savedPage, String lang, Map<String, String> t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => QuranPageScreen(startPage: savedPage)),
            );
          },
          child: Ink(
            decoration: _qCardDecoration(p),
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            child: Row(
              children: [
                _qMedallion(p, icon: Icons.bookmark_rounded, size: 50),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t['bm_title']!.replaceAll('{p}', _qDigits(savedPage, lang)),
                        style: TextStyle(fontFamily: 'KSARegularBold', fontWeight: FontWeight.bold, fontSize: 16, color: p.text),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        t['bm_sub']!,
                        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFD64545)),
                  onPressed: () => _removeBookmark(savedPage),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String currentLocale = Localizations.localeOf(context).languageCode;
    final Map<String, String> t = _qTr(currentLocale);
    final _QPalette p = _QPalette.of(_theme);

    return FutureBuilder<List<int>>(
      future: _getBookmarksList(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: p.gold));
        }

        final List<int> bookmarks = snapshot.data ?? [];

        if (bookmarks.isEmpty) {
          return _buildEmptyState(p, t);
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          cacheExtent: 1200,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 50),
          itemCount: bookmarks.length,
          itemBuilder: (context, index) => _buildBookmarkCard(p, bookmarks[index], currentLocale, t),
        );
      },
    );
  }
}
// ==========================================
// 4. شاشة عرض صفحة المصحف (QuranPageScreen)
// ==========================================
class QuranPageScreen extends StatefulWidget {
  final int startPage;
  const QuranPageScreen({super.key, required this.startPage});

  @override
  State<QuranPageScreen> createState() => _QuranPageScreenState();
}

class _QuranPageScreenState extends State<QuranPageScreen> with WidgetsBindingObserver {
  late PageController _pageController;
  final Map<int, List<Map<String, dynamic>>> _pagesMap = {};
  final QuranAudioController _audio = QuranAudioController();
  // مستشعرات الضغط المطوّل لعلامات الآيات (تُنشأ مرة لكل آية وتُتلف عند الإغلاق)
  final Map<String, LongPressGestureRecognizer> _ayahRecognizers = {};
  final Map<int, String> _surahStarts = {};
  final List<Map<String, dynamic>> _allSurahs = [];
  bool _isLoading = true;
  int _currentPage = 1;

  double _currentFontSize = 22.0;
  String _selectedFont = 'ScheherazadeBold';
  String selectedFontWeight = 'Normal';
  bool _showSettings = false;
  bool _isFullScreen = false;
  bool _isHorizontalScroll = false;

  String _currentTheme = 'classic';
  Color backgroundColor = const Color(0xFFBBB7AE);
  Color shadowColor = const Color(0xFF5D4037);
  Color primaryColor = const Color(0xFF8D6E63); // 🌟 أضف هذا السطر هنا لتختفي المشكلة
  Color cardColor = Colors.white;
  Color appBarColor = const Color(0xFF433431);



  List<int> _savedBookmarks = [];
  bool _isCurrentPageBookmarked = false;

  static const String _uiFont = 'KSARegularBold';

  static const List<String> englishSurahNames = [
    "Al-Fatihah", "Al-Baqarah", "Aal-E-Imran", "An-Nisa'", "Al-Ma'idah", "Al-An'am", "Al-A'raf", "Al-Anfal", "At-Tawbah", "Yunus",
    "Hud", "Yusuf", "Ar-Ra'd", "Ibrahim", "Al-Hijr", "An-Nahl", "Al-Isra", "Al-Kahf", "Maryam", "Taha",
    "Al-Anbiya", "Al-Hajj", "Al-Mu'minun", "An-Nur", "Al-Furqan", "Ash-Shu'ara", "An-Naml", "Al-Qasas", "Al-Ankabut", "Ar-Rum",
    "Luqman", "As-Sajdah", "Al-Ahzab", "Saba", "Fatir", "Yas-in", "As-Saffat", "Sad", "Az-Zumar", "Ghafir",
    "Fussilat", "Ash-Shuraa", "Az-Zukhruf", "Ad-Dukhan", "Al-Jathiyah", "Al-Ahqaf", "Muhammad", "Al-Fath", "Al-Hujurat", "Qaf",
    "Ad-Dhariyat", "At-Tur", "An-Najm", "Al-Qamar", "Ar-Rahman", "Al-Waqi'ah", "Al-Hadid", "Al-Mujadila", "Al-Hashr", "Al-Mumtahina",
    "As-Saff", "Al-Jumu'ah", "Al-Munafiqun", "At-Taghabun", "At-Talaq", "At-Tahrim", "Al-Mulk", "Al-Qalam", "Al-Haqqah", "Al-Ma'arij",
    "Nuh", "Al-Jinn", "Al-Muzzammil", "Al-Muddaththir", "Al-Qiyamah", "Al-Insan", "Al-Mursalat", "An-Naba'", "An-Nazi'at", "'Abasa",
    "At-Takwir", "Al-Infitar", "Al-Mutaffifin", "Al-Inshiqaq", "Al-Buruj", "At-Tariq", "Al-A'la", "Al-Ghashiyah", "Al-Fajr", "Al-Balad",
    "Ash-Shams", "Al-Layl", "Ad-Duha", "Ash-Sharh", "At-Tin", "Al-Alaq", "Al-Qadr", "Al-Bayyinah", "Az-Zalzalah", "Al-Adiyat",
    "Al-Qari'ah", "At-Takathur", "Al-Asr", "Al-Humazah", "Al-Fil", "Quraysh", "Al-Ma'un", "Al-Kauthar", "Al-Kafirun", "An-Nasr",
    "Al-Masad", "Al-Ikhlas", "Al-Falaq", "An-Nas"
  ];

  void _toggleFullScreen() {
    setState(() {
      _isFullScreen = !_isFullScreen;
      if (_isFullScreen) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    });
  }

  String _getLocalizedSurahName(int page, String currentLocale) {
    if (_surahStarts.isEmpty) return currentLocale == 'ar' ? "المصحف الشريف" : "The Noble Quran";

    int currentSurahNum = 1;
    var sortedPages = _surahStarts.keys.toList()..sort();

    for (var startPage in sortedPages) {
      if (page >= startPage) {
        for (var entry in _allSurahs) {
          if (entry['page'] == startPage) {
            currentSurahNum = entry['number'] ?? 1;
            break;
          }
        }
      } else {
        break;
      }
    }

    if (currentLocale == 'ar') {
      return currentSurahNum == 102
          ? String.fromCharCode(0xE102)
          : String.fromCharCode(0xE000 + currentSurahNum);
    } else {
      if (currentSurahNum >= 1 && currentSurahNum <= englishSurahNames.length) {
        return englishSurahNames[currentSurahNum - 1];
      }
      return "Surah $currentSurahNum";
    }
  }

  @override
  void initState() {
    super.initState();
    _currentPage = (widget.startPage >= 1 && widget.startPage <= _quranTotalPages)
        ? widget.startPage
        : 1;
    _pageController = PageController(initialPage: _currentPage - 1);
    _loadThemeSettings();
    _loadQuranSettings();
    _loadBookmarks();
    _initAudio();
    _loadData();
  }

  @override
  void dispose() {
    for (final r in _ayahRecognizers.values) {
      r.dispose();
    }
    _ayahRecognizers.clear();
    _audio.dispose();
    _hizbBarTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadThemeSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    String theme = prefs.getString('app_theme') ?? 'classic';
    setState(() {
      _currentTheme = theme;
      if (theme == 'dark') {
        backgroundColor = const Color(0xFF121212);
        shadowColor = const Color(0xFF333333);
        primaryColor = const Color(0xFFCFB53B);
        cardColor = const Color(0xFF1F1F1F);
        appBarColor = const Color(0xFF1F1F1F);
      } else if (theme == 'green') {
        backgroundColor = const Color(0xFF0D1B11);
        shadowColor = const Color(0xFF1B5E20);
        primaryColor = const Color(0xFF2E7D32);
        cardColor = const Color(0xFF16331A);
        appBarColor = const Color(0xFF16331A);
      } else if (theme == 'colorful') {
        backgroundColor = const Color(0xFF0F172A);
        shadowColor = const Color(0xFF1E3A8A);
        primaryColor = const Color(0xFF00E5FF);
        cardColor = const Color(0xFF1E293B);
        appBarColor = const Color(0xFF1E293B);
      } else {
        backgroundColor = const Color(0xFFBBB7AE);
        shadowColor = const Color(0xFF5D4037);
        primaryColor = const Color(0xFF8D6E63);
        cardColor = Colors.white;
        appBarColor = const Color(0xFF433431);
      }
    });
  }




// دالة مساعدة لتصميم عنصر الثيم داخل النافذة

  // 🌟 زر الرجوع في الشريط العلوي: ينتقل إلى الصفحة السابقة من المصحف
  void _goToPreviousPage() {
    if (_currentPage <= 1 || !_pageController.hasClients) return;
    HapticFeedback.selectionClick();
    _pageController.animateToPage(
      _currentPage - 2, // فهرس الصفحة السابقة (رقم الصفحة - 1 - 1)
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _jumpToValidPage(int pageNum) {
    if (pageNum < 1 || pageNum > _quranTotalPages) return;
    if (!_pageController.hasClients) return;
    _pageController.jumpToPage(pageNum - 1);
  }

  Future<void> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    List<String> stringList = prefs.getStringList('saved_bookmarks_list') ?? [];
    setState(() {
      _savedBookmarks = _parseValidBookmarkPages(stringList);
      _isCurrentPageBookmarked = _savedBookmarks.contains(_currentPage);
    });
  }

  Future<void> _toggleBookmark(int pageNum) async {
    if (pageNum < 1 || pageNum > _quranTotalPages) return;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      if (_savedBookmarks.contains(pageNum)) {
        _savedBookmarks.remove(pageNum);
        _isCurrentPageBookmarked = false;
      } else {
        _savedBookmarks.add(pageNum);
        _isCurrentPageBookmarked = true;
      }
    });

    List<String> stringList = _savedBookmarks.map((e) => e.toString()).toList();
    await prefs.setStringList('saved_bookmarks_list', stringList);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isCurrentPageBookmarked
            ? "تم حفظ الصفحة ($pageNum) في المرجعيات 🔖"
            : "تمت إزالة الصفحة ($pageNum) من المرجعيات"),
        backgroundColor: appBarColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _loadQuranSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _selectedFont = prefs.getString('quran_saved_font') ?? 'HafsUthmanic';
      selectedFontWeight = prefs.getString('quran_saved_weight') ?? 'Normal';
      _currentFontSize = prefs.getDouble('quran_saved_font_size') ?? 22.0;
      _isHorizontalScroll = prefs.getBool('quran_horizontal_scroll') ?? false;
    });
  }

  Future<void> _saveQuranSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    await prefs.setString('quran_saved_font', _selectedFont);
    await prefs.setString('quran_saved_weight', selectedFontWeight);
    await prefs.setDouble('quran_saved_font_size', _currentFontSize);
  }

  Future<void> _toggleQuranScrollDirection() async {
    final prefs = await SharedPreferences.getInstance();
    int currentIndex = _pageController.hasClients ? (_pageController.page?.round() ?? _currentPage - 1) : _currentPage - 1;

    setState(() {
      _isHorizontalScroll = !_isHorizontalScroll;
    });

    await prefs.setBool('quran_horizontal_scroll', _isHorizontalScroll);
    HapticFeedback.selectionClick();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients) {
        _pageController.jumpTo(currentIndex * _pageController.position.viewportDimension);
      }
    });
  }

  Future<void> _saveLastPage(int pageNum) async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    await prefs.setInt('last_quran_page', pageNum);
  }

  Future<void> _loadData() async {
    final List<Map<String, dynamic>> dbSurahs = await QuranDbHelper.getSurahs();
    if (!mounted) return;
    final List<Map<String, dynamic>> dbAyahs = await QuranDbHelper.getAllAyahs();
    if (!mounted) return;

    setState(() {
      _searchIndex.clear();
      _pagesMap.clear();
      _surahStarts.clear();
      _allSurahs.clear();
      _allSurahs.addAll(dbSurahs);
      for (var v in dbAyahs) {
        int p = v['page'] ?? 1;
        _pagesMap.putIfAbsent(p, () => []).add(v);
        if (v['ayah_num'].toString() == "1") {
          _surahStarts[p] = v['name_ar'] ?? "سورة";
        }
      }
      _isLoading = false;
    });

    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(_currentPage - 1);
      }
      _triggerHizbBar();
    });
  }

  // رموز تُحذف: التشكيل وعلامات المصحف والتطويل والمسافات والرموز غير المرئية
  static final RegExp _searchStripRegex = RegExp(
      r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u08D3-\u08FF\u0640\u200B-\u200F\u202A-\u202E\u2060\uFEFF\s]+');
  // كل صور الألف والهمزة (ا أ إ آ ٱ ء): تُحذف من النص ومن كلمة البحث معاً
  // لأن المصحف العثماني يكتبها بصور مختلفة (ٱلله، ءامنوا، الرحمٰن) عمّا يكتبه المستخدم
  static final RegExp _searchAlefRegex = RegExp(r'[\u0621\u0622\u0623\u0625\u0627\u0671]');

  String _normalizeForSearch(String text) {
    return text
        .replaceAll(_searchStripRegex, '')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ى', 'ي')
        .replaceAll('ی', 'ي')
        .replaceAll('ک', 'ك')
        .replaceAll('ة', 'ه')
        .replaceAll(_searchAlefRegex, '')
        .toLowerCase();
  }

  // فهرس نصوص مبسّطة لكل آية يُبنى مرة واحدة بدل تبسيط 6236 آية مع كل حرف يُكتب
  final Map<String, String> _searchIndex = {};
  String _searchTextOf(Map<String, dynamic> ayah) {
    final String key = "${ayah['surah_num']}:${ayah['ayah_num']}";
    return _searchIndex.putIfAbsent(key, () => _normalizeForSearch((ayah['text'] ?? '').toString()));
  }

  void _showSearchDialog() {
    List<Map<String, dynamic>> searchResults = [];
    bool isSearching = false;
    final currentLocale = Localizations.localeOf(context).languageCode;
    const primaryGold = Color(0xFFC6A664);

    // 🌟 فحص الثيم الحالي
    final bool isDark = _currentTheme == 'dark';
    final bool isGreen = _currentTheme == 'green';
    final bool isThemeDarkOrGreen = isDark || isGreen;

    const searchTexts = {
      'ar': {'title': 'البحث في آيات القرآن الكريم', 'hint': 'اكتب كلمة أو آية...', 'sub': 'سورة رقم', 'ayah': 'الآية', 'page': 'ص'},
      'en': {'title': 'Search Quran Verses', 'hint': 'Type a word or verse...', 'sub': 'Surah', 'ayah': 'Ayah', 'page': 'p.'},
      'fr': {'title': 'Rechercher dans le Coran', 'hint': 'Entrez un mot...', 'sub': 'Sourate', 'ayah': 'Verset', 'page': 'p.'},
      'hi': {'title': 'कुरान की आयतें खोजें', 'hint': 'शब्द या आयत लिखें...', 'sub': 'सूरा', 'ayah': 'आयत', 'page': 'पृष्ठ'},
    };
    final s = searchTexts[currentLocale] ?? searchTexts['ar']!;

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor, // يتكيف تلقائياً مع الثيم (داكن أو أخضر عميق)
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Directionality(
              textDirection: currentLocale == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(sheetContext).viewInsets.bottom + 20),
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.85),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(s['title']!, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor, fontFamily: _uiFont)),
                      const SizedBox(height: 12),
                      TextField(
                        autofocus: true,
                        style: TextStyle(color: isThemeDarkOrGreen ? Colors.white : Colors.black87),
                        decoration: InputDecoration(
                          hintText: s['hint'],
                          hintStyle: TextStyle(fontSize: 12, color: isThemeDarkOrGreen ? Colors.white54 : Colors.grey),
                          prefixIcon: Icon(Icons.search, color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor),
                          filled: true,
                          fillColor: isThemeDarkOrGreen ? const Color(0xFF252525) : Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor, width: 1)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor, width: 2)),
                        ),
                        onChanged: (query) async {
                          if (query.trim().isEmpty) {
                            setModalState(() { searchResults = []; isSearching = false; });
                            return;
                          }
                          setModalState(() => isSearching = true);
                          await Future.delayed(Duration.zero); // ليظهر مؤشر التحميل قبل بدء البحث
                          String cleanQuery = _normalizeForSearch(query);
                          if (cleanQuery.isEmpty) {
                            setModalState(() { searchResults = []; isSearching = false; });
                            return;
                          }

                          List<Map<String, dynamic>> matches = [];
                          _pagesMap.forEach((page, ayahs) {
                            for (var ayah in ayahs) {
                              if (_searchTextOf(ayah).contains(cleanQuery)) {
                                matches.add(ayah);
                              }
                            }
                          });

                          setModalState(() { searchResults = matches; isSearching = false; });
                        },
                      ),
                      const SizedBox(height: 10),
                      isSearching
                          ? const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: primaryGold))
                          : Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: searchResults.length,
                          itemBuilder: (context, index) {
                            var item = searchResults[index];
                            int pageNum = item['page'] ?? 1;
                            int surahNum = item['surah_num'] ?? 1;
                            int ayahNum = item['ayah_num'] ?? 1;
                            String text = item['text'] ?? '';

                            return InkWell(
                              onTap: () {
                                Navigator.pop(sheetContext);
                                _jumpToValidPage(pageNum);
                              },
                              child: Container(
                                width: double.infinity,
                                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isThemeDarkOrGreen ? const Color(0xFF222222) : Colors.white.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: isThemeDarkOrGreen ? Colors.white24 : shadowColor.withValues(alpha: 0.2)),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: _selectedFont, fontSize: 14, color: isThemeDarkOrGreen ? Colors.white : Colors.black87, height: 1.4)),
                                          const SizedBox(height: 4),
                                          Text("${s['sub']} $surahNum - ${s['ayah']} $ayahNum", style: TextStyle(color: isThemeDarkOrGreen ? Colors.white70 : shadowColor, fontSize: 11, fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(color: primaryGold.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                                      child: Text("${s['page']} $pageNum", style: TextStyle(fontWeight: FontWeight.bold, color: primaryGold, fontSize: 11)),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAyahCardDialog(String cleanText, int ayahNum, int surahNum) {
    final ScreenshotController screenshotController = ScreenshotController();
    final BuildContext currentContext = context;

    String resolvedSurahNameText;
    if (surahNum == 102) {
      resolvedSurahNameText = String.fromCharCode(0xE102);
    } else if (surahNum >= 1 && surahNum <= 114) {
      resolvedSurahNameText = String.fromCharCode(0xE000 + surahNum);
    } else {
      resolvedSurahNameText = "سورة رقم $surahNum";
    }

    showDialog(
      context: currentContext,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(dialogContext).size.width * 0.95, maxHeight: MediaQuery.of(dialogContext).size.height * 0.8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFBF9F1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: shadowColor, width: 2),
              boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 15, offset: Offset(0, 5))],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Screenshot(
                    controller: screenshotController,
                    child: Container(
                      width: 650,
                      constraints: const BoxConstraints(minHeight: 280, maxHeight: 420),
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: shadowColor.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.auto_awesome, color: Color(0xFFC5953B), size: 14),
                              const SizedBox(width: 6),
                              Text("المصحف الشريف", style: TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 13, fontWeight: FontWeight.bold, color: shadowColor)),
                              const SizedBox(width: 6),
                              const Icon(Icons.auto_awesome, color: Color(0xFFC5953B), size: 14),
                            ],
                          ),
                          Flexible(
                            child: Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  "$cleanText ﴿$ayahNum﴾",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontFamily: _selectedFont, fontSize: cleanText.length > 200 ? 12.5 : (cleanText.length > 80 ? 15 : 18), height: 2.1, color: Colors.black87),
                                ),
                              ),
                            ),
                          ),
                          Directionality(
                            textDirection: ui.TextDirection.ltr,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text("$ayahNum آية", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: shadowColor)),
                                const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text("•", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                                Text(resolvedSurahNameText, style: TextStyle(fontFamily: 'SurahNameV2', fontSize: 24, color: shadowColor, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(side: BorderSide(color: shadowColor), padding: const EdgeInsets.symmetric(vertical: 10)),
                          child: Text("إغلاق", style: TextStyle(color: shadowColor, fontSize: 13)),
                          onPressed: () => Navigator.pop(dialogContext),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: appBarColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4)),
                          icon: const Icon(Icons.share, size: 15),
                          label: const Text("مشاركة البطاقة", style: TextStyle(fontSize: 12)),
                          onPressed: () async {
                            try {
                              Uint8List? imageBytes = await screenshotController.capture();
                              if (!currentContext.mounted) return;
                              Navigator.pop(dialogContext);

                              if (imageBytes != null) {
                                final directory = await getTemporaryDirectory();
                                final imagePath = await File('${directory.path}/ayah_card.png').create();
                                await imagePath.writeAsBytes(imageBytes);

                                if (!currentContext.mounted) return;
                                await Share.shareXFiles([XFile(imagePath.path)], text: "(سورة رقم $surahNum):\n$cleanText ﴿$ayahNum﴾");
                              }
                            } catch (e) {
                              debugPrint("خطأ في مشاركة الصورة: $e");
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAyahOptionsBottomSheet(Map<String, dynamic> ayahData) async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    String defaultTafseer = prefs.getString('selected_tafseer') ?? 'muyassar';

    int surahNum = ayahData['surah_num'] ?? 1;
    int ayahNum = ayahData['ayah_num'] ?? 1;
    int pageNum = ayahData['page'] ?? _currentPage;
    String rawText = ayahData['text'] ?? "";
    String cleanText = rawText.replaceAll(RegExp(r'[\d۰-۹()\[\]{}﴿﴾۝ڬڭچگژپـ\s]+$'), '').trim();

    if (!mounted) return;
    final currentLocale = Localizations.localeOf(context).languageCode;
    bool isPageBookmarked = _savedBookmarks.contains(pageNum);

    // 🌟 استخدام cardColor تماماً مثل القائمة العلوية لتوسيع وتوحيد الألوان بدقة
    final bool isDark = _currentTheme == 'dark';
    final bool isGreen = _currentTheme == 'green';
    final bool isThemeDarkOrGreen = isDark || isGreen;

    final Color dialogBg = cardColor; // 🌟 نفس لون الكروت والقائمة العلوية تماماً بناءً على الثيم النشط
    final Color dialogBorder = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;
    final Color dialogTextColor = isThemeDarkOrGreen ? Colors.white : shadowColor;

    // 🌟 خريطة الترجمة الشاملة للغات الأربع
    const ayahOptionsDict = {
      'ar': {
        'title': 'خيارات الآية',
        'tafseer': 'التفسير',
        'bookmark_add': 'علامة مرجعية',
        'bookmark_remove': 'إزالة العلامة',
        'listen': 'الإستماع للآيات',
        'stop_audio': 'إيقاف التلاوة',
        'copy_share': 'نسخ ومشاركة',
        'copy_text': 'نسخ الآية كنص',
        'share_card': 'مشاركة كبطاقة صورة',
        'loading': 'جاري تحميل التفسير...',
        'not_available': 'التفسير غير متوفر.',
        'audio_toast': 'جاري تشغيل التلاوة...',
        'copy_toast': 'تم نسخ الآية بنجاح',
        'muyassar': 'التفسير الميسر',
        'jalalayn': 'تفسير الجلالين',
        'download_offline': 'تنزيل أوفلاين',
      },
      'en': {
        'title': 'Ayah Options',
        'tafseer': 'Tafseer',
        'bookmark_add': 'Bookmark',
        'bookmark_remove': 'Remove Bookmark',
        'listen': 'Listen to Ayah',
        'stop_audio': 'Stop Recitation',
        'copy_share': 'Copy & Share',
        'copy_text': 'Copy Ayah as text',
        'share_card': 'Share as image card',
        'loading': 'Loading Tafsir...',
        'not_available': 'Tafseer not available.',
        'audio_toast': 'Playing recitation...',
        'copy_toast': 'Ayah copied successfully',
        'muyassar': 'Al-Muyassar',
        'jalalayn': 'Al-Jalalayn',
        'download_offline': 'Download Offline',
      },
      'fr': {
        'title': 'Options',
        'tafseer': 'Tafseer',
        'bookmark_add': 'Favori',
        'bookmark_remove': 'Retirer favori',
        'listen': 'Écouter',
        'stop_audio': 'Arrêter',
        'copy_share': 'Copier & Partager',
        'copy_text': 'Copier le texte',
        'share_card': 'Partager l\'image',
        'loading': 'Chargement...',
        'not_available': 'Non disponible.',
        'audio_toast': 'Lecture...',
        'copy_toast': 'Copié avec succès',
        'muyassar': 'Al-Muyassar',
        'jalalayn': 'Al-Jalalayn',
        'download_offline': 'Télécharger',
      },
      'hi': {
        'title': 'विकल्प',
        'tafseer': 'तफ़सीर',
        'bookmark_add': 'बुकमार्क',
        'bookmark_remove': 'बुकमार्क हटाएं',
        'listen': 'सुनें',
        'stop_audio': 'रोकें',
        'copy_share': 'कॉपी और शेयर',
        'copy_text': '텍스트 복사',
        'share_card': 'छवि साझा करें',
        'loading': 'लोड हो रहा है...',
        'not_available': 'उपलब्ध नहीं है।',
        'audio_toast': 'पाठ चल रहा है...',
        'copy_toast': 'कॉपी किया गया',
        'muyassar': 'अल-मुयस्सर',
        'jalalayn': 'अल-जलालैन',
        'download_offline': 'डाउनलोड करें',
      },
    };

    final opt = ayahOptionsDict[currentLocale] ?? ayahOptionsDict['ar']!;
    final AudioPlayer audioPlayer = AudioPlayer();
    bool isPlayingAudio = false;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) {
        final screenWidth = MediaQuery.of(context).size.width;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Directionality(
              textDirection: currentLocale == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
              child: Stack(
                children: [
                  Positioned(
                    top: MediaQuery.of(context).size.height * 0.20,
                    left: currentLocale == 'ar' ? null : 30,
                    right: currentLocale == 'ar' ? 30 : null,
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        width: screenWidth * 0.58,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        decoration: BoxDecoration(
                          color: dialogBg, // 🌟 تأخذ لون cardColor الموحد للثيم
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: dialogBorder, width: 2), // إطار ذهبي فاخر
                          boxShadow: const [
                            BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              currentLocale == 'ar' ? "آية ($ayahNum)" : "Ayah ($ayahNum)",
                              style: TextStyle(fontWeight: FontWeight.bold, color: dialogTextColor, fontSize: 12, fontFamily: _uiFont),
                            ),
                            Divider(height: 10, thickness: 1, color: isThemeDarkOrGreen ? Colors.white24 : Colors.black12),

                            // 1. زر التفسير
                            _buildCompactMenuOption(
                              icon: Icons.menu_book_rounded,
                              title: opt['tafseer']!,
                              color: isThemeDarkOrGreen ? const Color(0xFFFFD700) : const Color(0xFF8B6508),
                              onTap: () {
                                Navigator.pop(context);
                                _showTafseerDialog(surahNum, ayahNum, cleanText, defaultTafseer, opt);
                              },
                            ),

                            // 2. زر العلامة المرجعية
                            _buildCompactMenuOption(
                              icon: isPageBookmarked ? Icons.bookmark : Icons.bookmark_border_rounded,
                              title: isPageBookmarked ? opt['bookmark_remove']! : opt['bookmark_add']!,
                              color: const Color(0xFFD4AF37),
                              onTap: () {
                                _toggleBookmark(pageNum);
                                setModalState(() => isPageBookmarked = !isPageBookmarked);
                                Navigator.pop(context);
                              },
                            ),

                            // 3. زر الاستماع للتلاوة
                            _buildCompactMenuOption(
                              icon: isPlayingAudio ? Icons.pause_circle_filled_rounded : Icons.volume_up_rounded,
                              title: isPlayingAudio ? opt['stop_audio']! : opt['listen']!,
                              color: const Color(0xFFC5953B),
                              onTap: () async {
                                if (isPlayingAudio) {
                                  await audioPlayer.stop();
                                  setModalState(() => isPlayingAudio = false);
                                } else {
                                  Navigator.pop(context);
                                  _startAudioFrom(surahNum, ayahNum);
                                }
                              },
                            ),

                            // 4. زر النسخ والمشاركة
                            _buildCompactMenuOption(
                              icon: Icons.share_rounded,
                              title: opt['copy_share']!,
                              color: isThemeDarkOrGreen ? Colors.white : shadowColor,
                              onTap: () {
                                Navigator.pop(context);
                                _showCopyShareOptions(context, cleanText, ayahNum, surahNum, currentLocale, opt);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      audioPlayer.dispose();
    });
  }
  // 🌟 دالة تحديث الألوان والبيانات حسب الثيم المختار في صفحة القرآن
  void _updateThemeColors(String theme) {
    setState(() {
      _currentTheme = theme;
      if (theme == 'dark') {
        backgroundColor = const Color(0xFF121212);
        primaryColor = const Color(0xFFCFB53B);
        shadowColor = const Color(0xFF333333);
        cardColor = const Color(0xFF1F1F1F);
        appBarColor = const Color(0xFF1F1F1F); // 🌟 داكن فخم
      } else if (theme == 'green') {
        backgroundColor = const Color(0xFF0D1B11);
        primaryColor = const Color(0xFF2E7D32);
        shadowColor = const Color(0xFF1B5E20);
        cardColor = const Color(0xFF16331A);
        appBarColor = const Color(0xFF16331A); // 🌟 أخضر متناسق
      } else if (theme == 'colorful') {
        backgroundColor = const Color(0xFF0F172A);
        primaryColor = const Color(0xFF00E5FF);
        shadowColor = const Color(0xFF1E3A8A);
        cardColor = const Color(0xFF1E293B);
        appBarColor = const Color(0xFF1E3A8A); // 🌟 أزرق/ملون متناسق مع الثيم
      } else {
        backgroundColor = const Color(0xFFBBB7AE);
        primaryColor = const Color(0xFF8D6E63);
        shadowColor = const Color(0xFF5D4037);
        cardColor = Colors.white;
        appBarColor = const Color(0xFF433431); // 🌟 كلاسيكي
      }
    });
  }
// 🌟 دالة لتغيير وحفظ الثيم في شاشة القرآن الكريم وتحديث الألوان فوراً
  Future<void> _initAudio() async {
    await _audio.load();
    _audio.onAyahChanged = (Map<String, dynamic> a) {
      final int pg = (a['page'] as num?)?.toInt() ?? _currentPage;
      if (pg != _currentPage && _pageController.hasClients) {
        _pageController.animateToPage(
          pg - 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    };
    _audio.addListener(() {
      if (mounted) setState(() {});
    });
  }

  List<Map<String, dynamic>> _flatAyahs() {
    final List<int> pages = _pagesMap.keys.toList()..sort();
    return [for (final int pg in pages) ..._pagesMap[pg]!];
  }

  void _startAudioFrom(int surah, int ayah) {
    final List<Map<String, dynamic>> flat = _flatAyahs();
    final int i = flat.indexWhere((a) => '${a['surah_num']}' == '$surah' && '${a['ayah_num']}' == '$ayah');
    if (i < 0) return;
    _audio.start(flat, i);
  }

  Widget _buildAudioBar() {
    return QuranAudioBar(
      audio: _audio,
      theme: _currentTheme,
      cardColor: cardColor,
      shadowColor: shadowColor,
    );
  }

  Future<void> _changeQuranTheme(String newTheme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme', newTheme);

    if (!mounted) return;
    setState(() {
      _currentTheme = newTheme;
      _updateThemeColors(newTheme);
    });
  }
  @override
  Widget build(BuildContext context) {
    final bool isDark = (_currentTheme == 'dark');

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
          Positioned.fill(
            child: Container(
              color: _currentTheme == 'green'
                  ? const Color(0xFFC2D9C3).withValues(alpha: 0.95)
                  : (isDark ? const Color(0xFF121212).withValues(alpha: 0.9) : backgroundColor.withValues(alpha: 0.9)),
            ),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: _isFullScreen ? null : PreferredSize(
              preferredSize: const Size.fromHeight(70),
              child: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: Colors.transparent,
                elevation: 0,
                flexibleSpace: Container(
                    margin: const EdgeInsets.fromLTRB(8, 25, 8, 0),
                    padding: const EdgeInsets.all(2.5),
                    // 🌟 حلقة ذهبية متدرجة بنفس نمط بطاقات الأجزاء
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(17),
                      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _kGoldRing),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14.5),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: _surahPlaqueColorsFor(_currentTheme), // نفس لوحة ترويسة السورة
                          ),
                        ),
                        child: Builder(
                          builder: (context) {
                            final currentLocale = Localizations.localeOf(context).languageCode;

                            // استخدام المتغيرات لكي يختفي تحذير عدم الاستخدام
                            final bool isDark = (_currentTheme == 'dark');
                            final bool isGreen = (_currentTheme == 'green');
                            final bool isColorful = (_currentTheme == 'colorful');
                            final bool isThemeDarkOrGreenOrColorful = isDark || isGreen || isColorful;

                            final bool isClassic = (_currentTheme == 'classic');
                            final Color menuBgColor = isClassic ? Colors.white : cardColor;
                            final Color menuBorderColor = isClassic ? shadowColor : const Color(0xFFCFB53B);
                            final Color menuTextColor = isClassic ? shadowColor : Colors.white;

                            const juzPageTexts = {
                              'ar': {'juz': 'ج', 'page': 'ص'},
                              'en': {'juz': 'Juz', 'page': 'p.'},
                              'fr': {'juz': 'Jouz', 'page': 'p.'},
                              'hi': {'juz': 'जुज़', 'page': 'पृ.'},
                            };
                            final jp = juzPageTexts[currentLocale] ?? juzPageTexts['ar']!;

                            const menuTexts = {
                              'ar': {
                                'search': 'بحث عن آية أو كلمة',
                                'index': 'فهرس السور',
                                'settings': 'إعدادات الخط والخطوط',
                                'vertical': 'التحويل للعرض العمودي',
                                'horizontal': 'التحويل للعرض الأفقي',
                                'theme': 'مظهر التطبيق',
                                'classic': 'الخشبي الكلاسيكي',
                                'dark': 'الليلي الداكن',
                                'green': 'الأخضر الهادئ',
                                'colorful': 'الملون الحيوي'
                              },
                              'en': {
                                'search': 'Search verse or word',
                                'index': 'Surah Index',
                                'settings': 'Font & Style Settings',
                                'vertical': 'Switch to Vertical',
                                'horizontal': 'Switch to Horizontal',
                                'theme': 'App Theme',
                                'classic': 'Classic Wood',
                                'dark': 'Night Dark',
                                'green': 'Calm Green',
                                'colorful': 'Vibrant Colorful'
                              },
                              'fr': {
                                'search': 'Rechercher un verset ou un mot',
                                'index': 'Index des sourates',
                                'settings': 'Paramètres de police',
                                'vertical': 'Passer au vertical',
                                'horizontal': 'Passer à l\'horizontal',
                                'theme': 'Thème de l\'application',
                                'classic': 'Bois classique',
                                'dark': 'Sombre nuit',
                                'green': 'Vert calme',
                                'colorful': 'Coloré vif'
                              },
                              'hi': {
                                'search': 'आयत या शब्द खोजें',
                                'index': 'सूरा सूची',
                                'settings': 'फ़ॉन्ट सेटिंग्स',
                                'vertical': 'लंबवत स्क्रॉल',
                                'horizontal': 'क्षैतिज स्क्रॉल',
                                'theme': 'ऐप थीम',
                                'classic': 'क्लासिक लकड़ी',
                                'dark': 'डार्क मोड',
                                'green': 'हरा रंग',
                                'colorful': 'रंगीन'
                              },
                            };
                            final activeMenu = menuTexts[currentLocale] ?? menuTexts['ar']!;

                            return Directionality(
                              textDirection: ui.TextDirection.rtl,
                              child: Stack(
                                children: [
                                  // 1. قائمة الخيارات الجانبية (MenuAnchor)
                                  Positioned(
                                    right: 8, top: 0, bottom: 0,
                                    child: Center(
                                      child: MenuAnchor(
                                        style: MenuStyle(
                                          backgroundColor: WidgetStatePropertyAll(menuBgColor), // 🌟 استخدام المتغير هنا
                                          shape: WidgetStatePropertyAll(
                                            RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(15),
                                              side: BorderSide(color: menuBorderColor, width: 1.5), // 🌟 استخدام المتغير هنا
                                            ),
                                          ),
                                        ),
                                        builder: (BuildContext context, MenuController controller, Widget? child) {
                                          return GestureDetector(
                                            onTap: () {
                                              if (controller.isOpen) {
                                                controller.close();
                                              } else {
                                                controller.open();
                                              }
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: menuBgColor, // 🌟 استخدام المتغير هنا
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: const Color(0xFFD4AF37), width: 1.5), // حد ذهبي ليتناسق مع الحلقة
                                              ),
                                              child: Icon(
                                                Icons.more_vert,
                                                size: 20,
                                                color: isThemeDarkOrGreenOrColorful ? const Color(0xFFCFB53B) : shadowColor,
                                              ),
                                            ),
                                          );
                                        },
                                        menuChildren: <Widget>[
                                          MenuItemButton(
                                            leadingIcon: Icon(Icons.search, color: menuTextColor, size: 20), // 🌟 استخدام المتغير هنا
                                            onPressed: () => _showSearchDialog(),
                                            child: Text(activeMenu['search']!, style: TextStyle(fontFamily: _uiFont, color: menuTextColor, fontWeight: FontWeight.bold, fontSize: 13)), // 🌟 استخدام المتغير هنا
                                          ),
                                          MenuItemButton(
                                            leadingIcon: Icon(Icons.format_list_numbered_rtl, color: menuTextColor, size: 20),
                                            onPressed: () => _showSurahIndex(),
                                            child: Text(activeMenu['index']!, style: TextStyle(fontFamily: _uiFont, color: menuTextColor, fontWeight: FontWeight.bold, fontSize: 13)),
                                          ),
                                          MenuItemButton(
                                            leadingIcon: Icon(Icons.format_size, color: menuTextColor, size: 20),
                                            onPressed: () => setState(() { _showSettings = !_showSettings; }),
                                            child: Text(activeMenu['settings']!, style: TextStyle(fontFamily: _uiFont, color: menuTextColor, fontWeight: FontWeight.bold, fontSize: 13)),
                                          ),
                                          const Divider(height: 1),
                                          MenuItemButton(
                                            leadingIcon: Icon(_isHorizontalScroll ? Icons.view_agenda_rounded : Icons.view_carousel_rounded, color: menuTextColor, size: 20),
                                            onPressed: () => _toggleQuranScrollDirection(),
                                            child: Text(activeMenu[_isHorizontalScroll ? 'vertical' : 'horizontal']!, style: TextStyle(fontFamily: _uiFont, color: menuTextColor, fontWeight: FontWeight.bold, fontSize: 13)),
                                          ),
                                          const Divider(height: 1),
                                          MenuTheme(
                                            data: MenuThemeData(
                                              style: MenuStyle(
                                                backgroundColor: WidgetStatePropertyAll(
                                                  isThemeDarkOrGreenOrColorful ? cardColor : Colors.white,
                                                ),
                                                shape: WidgetStatePropertyAll(
                                                  RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(14),
                                                    side: BorderSide(
                                                      color: isThemeDarkOrGreenOrColorful ? const Color(0xFFCFB53B) : shadowColor,
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            child: SubmenuButton(
                                              leadingIcon: Icon(Icons.palette_rounded, size: 20, color: menuTextColor),
                                              menuChildren: <Widget>[
                                                MenuItemButton(
                                                  leadingIcon: const Icon(Icons.circle, color: Colors.grey, size: 16),
                                                  onPressed: () => _changeQuranTheme('classic'),
                                                  child: Text(
                                                    activeMenu['classic']!,
                                                    style: TextStyle(
                                                      color: isThemeDarkOrGreenOrColorful ? Colors.white : shadowColor,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                                MenuItemButton(
                                                  leadingIcon: const Icon(Icons.circle, color: Colors.black, size: 16),
                                                  onPressed: () => _changeQuranTheme('dark'),
                                                  child: Text(
                                                    activeMenu['dark']!,
                                                    style: TextStyle(
                                                      color: isThemeDarkOrGreenOrColorful ? Colors.white : shadowColor,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                                MenuItemButton(
                                                  leadingIcon: const Icon(Icons.circle, color: Colors.green, size: 16),
                                                  onPressed: () => _changeQuranTheme('green'),
                                                  child: Text(
                                                    activeMenu['green']!,
                                                    style: TextStyle(
                                                      color: isThemeDarkOrGreenOrColorful ? Colors.white : shadowColor,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                                MenuItemButton(
                                                  leadingIcon: const Icon(Icons.circle, color: Colors.deepPurpleAccent, size: 16),
                                                  onPressed: () => _changeQuranTheme('colorful'),
                                                  child: Text(
                                                    activeMenu['colorful']!,
                                                    style: TextStyle(
                                                      color: isThemeDarkOrGreenOrColorful ? Colors.white : shadowColor,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                              child: Text(
                                                activeMenu['theme']!,
                                                style: TextStyle(
                                                  fontFamily: _uiFont,
                                                  color: menuTextColor,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),

                                  // 1.5 زر الرجوع للصفحة السابقة (على الجهة المقابلة لقائمة الخيارات)
                                  Positioned(
                                    left: 8, top: 0, bottom: 0,
                                    child: Center(
                                      child: Opacity(
                                        opacity: _currentPage > 1 ? 1.0 : 0.35,
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: _goToPreviousPage,
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: menuBgColor,
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
                                            ),
                                            child: Icon(
                                              Icons.arrow_forward_ios_rounded, // في الاتجاه RTL يشير السهم لليمين = رجوع
                                              size: 20,
                                              color: isThemeDarkOrGreenOrColorful ? const Color(0xFFCFB53B) : shadowColor,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // 2. استخدام الدوال والمتغيرات المعلقة (رقم الجزء، اسم السورة، رقم الصفحة)
                                  Positioned.fill(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(right: 40.0),
                                            child: Text(
                                              "${jp['juz']}   ${_getJuzNumber(_currentPage)}", // 🌟 استخدام دالة _getJuzNumber
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w900,
                                                color: isClassic ? const Color(0xFF5D4037) : Colors.white,
                                                fontFamily: _uiFont,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Center(
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Transform(
                                                  alignment: Alignment.center,
                                                  transform: Matrix4.skewX(-0.15),
                                                  child: ShaderMask(
                                                    shaderCallback: (bounds) => LinearGradient(
                                                      colors: isClassic
                                                          ? const [Color(0xFFB8860B), Color(0xFF8B6508), Color(0xFF5D4037)] // ذهب غامق يظهر على اللوحة العاجية
                                                          : const [Color(0xFFFFD700), Color(0xFFC5953B), Color(0xFF8B6508)],
                                                      begin: Alignment.topCenter,
                                                      end: Alignment.bottomCenter,
                                                    ).createShader(bounds),
                                                    child: Text(
                                                      _getLocalizedSurahName(_currentPage, currentLocale), // 🌟 استخدام دالة _getLocalizedSurahName
                                                      maxLines: 1,
                                                      textAlign: TextAlign.center,
                                                      style: TextStyle(
                                                        fontSize: currentLocale == 'ar' ? 32 : 16,
                                                        fontWeight: FontWeight.bold,
                                                        color: Colors.white,
                                                        fontFamily: currentLocale == 'ar' ? 'SurahNameV2' : 'ScheherazadeBold',
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(left: 40.0), // مساحة لزر الرجوع
                                            child: Text(
                                              "${jp['page']}   $_currentPage", // 🌟 استخدام متغير jp
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w900,
                                                color: isClassic ? const Color(0xFF5D4037) : Colors.white,
                                                fontFamily: _uiFont,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        )
                    )
                ),
              ),
            ),
            body: GestureDetector(
              onDoubleTap: _toggleFullScreen,
              child: Container(
                color: Colors.transparent,
                child: Stack(
                  children: [
                    Positioned(
                      top: 0, left: 0, right: 0,
                      child: LinearProgressIndicator(
                        value: _currentPage / 604,
                        backgroundColor: Colors.brown.withValues(alpha: 0.1),
                        color: const Color(0xFFF3F1EE),
                        minHeight: 4,
                      ),
                    ),
                    _isLoading
                        ? const Center(child: CircularProgressIndicator(color: Color(0xFFC6A664)))
                        : PageView.builder(
                      controller: _pageController,
                      itemCount: 604,
                      scrollDirection: _isHorizontalScroll ? Axis.horizontal : Axis.vertical,
                      reverse: false,
                      physics: const BouncingScrollPhysics(),
                      pageSnapping: true,
                      onPageChanged: (index) {
                        int pageNum = index + 1;
                        HapticFeedback.selectionClick();
                        setState(() {
                          _currentPage = pageNum;
                          _isCurrentPageBookmarked = _savedBookmarks.contains(_currentPage);
                        });
                        _saveLastPage(pageNum);
                        _triggerHizbBar();
                      },
                      itemBuilder: (context, index) {
                        // في الوضع العمودي لا نحتاج حركة الدوران، فنتجنب إعادة البناء مع كل إطار
                        if (!_isHorizontalScroll) return _buildQuranPage(index + 1);
                        return AnimatedBuilder(
                          animation: _pageController,
                          builder: (context, child) {
                            double value = 0.0;
                            if (_pageController.position.haveDimensions) {
                              value = index - (_pageController.page ?? _pageController.initialPage.toDouble());
                            }
                            return Transform(
                              transform: Matrix4.identity()..setEntry(3, 2, 0.001)..rotateY(_isHorizontalScroll ? value * 0.3 : 0.0),
                              alignment: value > 0 ? Alignment.centerRight : Alignment.centerLeft,
                              child: child,
                            );
                          },
                          child: _buildQuranPage(index + 1),
                        );
                      },
                    ),
                    if (!_isLoading && _showHizbBar) _buildHizbBar(),
                    _buildAudioBar(),
                    if (_showSettings) _buildQuickSettings(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickSettings() {
    final bool isDark = (_currentTheme == 'dark');
    final bool isGreen = (_currentTheme == 'green');
    final bool isThemeDarkOrGreen = isDark || isGreen;

    final Color contentColor = isThemeDarkOrGreen ? Colors.white : shadowColor;
    final Color containerBgColor = isThemeDarkOrGreen ? const Color(0xFF252525) : Colors.white;
    final Color borderColor = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;

    List<String> availableFonts = ['HafsUthmanic', 'MeQuran', 'ScheherazadeBold'];
    if (!availableFonts.contains(_selectedFont)) _selectedFont = 'MeQuran';

    List<String> availableWeights = ['Normal', 'Bold', 'blackBold'];
    if (!availableWeights.contains(selectedFontWeight)) selectedFontWeight = 'Normal';

    final loc = AppLocalizations.of(context);

    String getFontName(String font) {
      String key = switch (font) {
        'HafsUthmanic' => 'font_hafs',
        'MeQuran' => 'font_mequran',
        'ScheherazadeBold' => 'font_scheherazade',
        _ => font,
      };
      return loc?.translate(key) ?? font;
    }

    String getWeightName(String weight) {
      String key = switch (weight) {
        'Normal' => 'weight_normal',
        'Bold' => 'weight_bold',
        'blackBold' => 'weight_heavy',
        _ => weight,
      };
      return loc?.translate(key) ?? weight;
    }

    // 🌟 نستخدم Stack لتغطية الشاشة وطبقة شفافة تستشعر النقر خارج نافذة الإعدادات
    return Positioned.fill(
      child: Stack(
        children: [
          // 1. طبقة شفافة تغطي الشاشة للاستماع للنقرات الخارجية وإغلاق النافذة
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() {
                _showSettings = false;
              });
            },
            child: Container(color: Colors.transparent),
          ),

          // 2. نافذة الإعدادات نفسها في الأعلى
          Positioned(
            top: 45, // قمت برفعها قليلاً لكي تبتعد عن شريط التطبيق العلوي وتكون مريحة
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardColor.withValues(alpha: 0.98),
                border: Border.all(color: borderColor, width: 2),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 15, offset: Offset(0, 5))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 24),
                      Text(
                        loc?.translate('settings_title') ?? 'الإعدادات',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : contentColor,
                          fontFamily: 'HafsUthmanic',
                          fontSize: 14,
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(Icons.close, color: contentColor, size: 18),
                        onPressed: () {
                          setState(() {
                            _showSettings = false;
                          });
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 8, color: Colors.white24),
                  Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: containerBgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: borderColor, width: 1),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedFont,
                        isExpanded: true,
                        dropdownColor: containerBgColor,
                        style: TextStyle(color: contentColor, fontSize: 13),
                        items: availableFonts.map((font) {
                          return DropdownMenuItem(
                            value: font,
                            child: Text(getFontName(font), style: TextStyle(fontFamily: font, fontSize: 13, color: contentColor)),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() => _selectedFont = newValue);
                            _saveQuranSettings();
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: containerBgColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: borderColor, width: 1),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedFontWeight,
                              isExpanded: true,
                              dropdownColor: containerBgColor,
                              style: TextStyle(color: contentColor, fontSize: 12),
                              items: availableWeights.map((weight) {
                                return DropdownMenuItem(
                                  value: weight,
                                  child: Text(getWeightName(weight), style: TextStyle(fontSize: 12, color: contentColor)),
                                );
                              }).toList(),
                              onChanged: (String? newWeight) {
                                if (newWeight != null) {
                                  setState(() => selectedFontWeight = newWeight);
                                  _saveQuranSettings();
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 7,
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: containerBgColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: borderColor, width: 1),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(Icons.remove_circle_outline, color: contentColor, size: 18),
                                onPressed: () {
                                  setState(() => _currentFontSize = (_currentFontSize > 14) ? _currentFontSize - 1 : 14);
                                  _saveQuranSettings();
                                },
                              ),
                              Text("${_currentFontSize.toInt()}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: contentColor)),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(Icons.add_circle_outline, color: contentColor, size: 18),
                                onPressed: () {
                                  setState(() => _currentFontSize = (_currentFontSize < 40) ? _currentFontSize + 1 : 40);
                                  _saveQuranSettings();
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuranPage(int pageNum) {
    List<Map<String, dynamic>> verses = List<Map<String, dynamic>>.from(_pagesMap[pageNum] ?? []);
    List<Widget> pageElements = [];
    List<Map<String, dynamic>> currentSurahVerses = [];

    for (int i = 0; i < verses.length; i++) {
      var v = verses[i];
      if (v['ayah_num'].toString() == "1") {
        if (currentSurahVerses.isNotEmpty) {
          // الآية التالية هي أول آية في سورة جديدة، إذن هذه الكتلة تنتهي بنهاية سورة
          pageElements.add(_buildVersesBlock(currentSurahVerses, isSurahEnd: true));
          currentSurahVerses = [];
        }
        pageElements.add(_buildSurahHeaderCard(v['name_ar'] ?? "", int.tryParse(v['surah_num'].toString()) ?? 1));
      }
      currentSurahVerses.add(v);
    }
    if (currentSurahVerses.isNotEmpty) {
      final List<Map<String, dynamic>>? nextPageVerses = _pagesMap[pageNum + 1];
      final bool nextPageStartsSurah = nextPageVerses != null &&
          nextPageVerses.isNotEmpty &&
          nextPageVerses.first['ayah_num'].toString() == "1";
      final bool isLastPageOfMushaf = (pageNum >= 604);
      pageElements.add(_buildVersesBlock(currentSurahVerses, isSurahEnd: nextPageStartsSurah || isLastPageOfMushaf));
    }
    pageElements.add(const SizedBox(height: 50));
    final bool isSpecialPage = (pageNum == 1 || pageNum == 2);
    final String frameAsset = isSpecialPage ? 'assets/images/28.png' : 'assets/images/29.png';
    // 🌟 الصفحات العادية بإطار ذهبي مرسوم؛ صفحتا 1 و2 تبقيان بإطارهما المزخرف الأصلي
    final bool usePaintedFrame = _usePaintedPageFrame && !isSpecialPage;
    final EdgeInsets pagePadding = isSpecialPage
        ? const EdgeInsets.fromLTRB(25.0, 40.0, 25.0, 45.0)
        : (usePaintedFrame
        ? const EdgeInsets.fromLTRB(9.5, 13.0, 9.5, 14.0)
        : const EdgeInsets.fromLTRB(8.0, 15.0, 8.0, 35.0));

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(usePaintedFrame ? 3.0 : 5.0),
              child: usePaintedFrame
                  ? CustomPaint(painter: _PageFramePainter(theme: _currentTheme, bookOnRight: pageNum.isOdd))
                  : Image.asset(frameAsset, fit: BoxFit.fill),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: pagePadding,
              child: _QuranPageBody(
                pageController: _pageController,
                isHorizontal: _isHorizontalScroll,
                children: pageElements,
              ),
            ),
          ),
          // 🌟 رقم الصفحة داخل كتاب مفتوح: الصفحة الفردية يمين (اليمنى مظلَّلة)، والزوجية يسار (اليسرى مظلَّلة)
          Positioned(
            bottom: _pageBookBottom,
            right: pageNum.isOdd ? _pageBookSideGap : null,
            left: pageNum.isOdd ? null : _pageBookSideGap,
            child: _buildPageNumberBook(
              "$pageNum",
              shadeRight: pageNum.isOdd,
              // الثيمات الداكنة والأخضر والملوّن صفحاتها داكنة (نصها أبيض)، فتأخذ الكتاب الذهبي والرقم الأبيض
              accent: _currentTheme != 'classic' ? const Color(0xFFFFD700) : const Color(0xFF817522),
              numberColor: _currentTheme != 'classic' ? Colors.white : const Color(0xFF3E2723),
              backdrop: usePaintedFrame ? _pagePanelColorsFor(_currentTheme).last : null, // يقطع خط الإطار خلف الكتاب
            ),
          ),
        ],
      ),
    );
  }

  // مقاسات وموضع كتاب رقم الصفحة (عدّلها لتناسب الإطار)
  static const double _pageBookBottom = 12;
  static const double _pageBookSideGap = 14;
  static const double _pageBookWidth = 66;
  static const double _pageBookHeight = 44;
  // اجعلها false للعودة لصورة الإطار القديمة (29.png) وترويسة السورة القديمة (30.png)
  static const bool _usePaintedPageFrame = true;

  Widget _buildPageNumberBook(String text, {required bool shadeRight, required Color accent, required Color numberColor, Color? backdrop}) {
    return SizedBox(
      width: _pageBookWidth,
      height: _pageBookHeight,
      child: CustomPaint(
        painter: _OpenBookPainter(color: accent, shadeRight: shadeRight, backdrop: backdrop),
        // الرقم في وسط الصفحة المظلَّلة لوضوح التباين
        child: Align(
          alignment: Alignment(shadeRight ? 0.5 : -0.5, 0.0),
          child: SizedBox(
            width: _pageBookWidth * 0.52,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: TextStyle(
                  fontFamily: 'DigitalKhat',
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                  color: numberColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  FontWeight _getTextWeight() {
    switch (selectedFontWeight) {
      case 'Bold': return FontWeight.bold;
      case 'blackBold': return FontWeight.w900;
      case 'Normal':
      default: return FontWeight.normal;
    }
  }

  // عدد آيات كل سورة (114 سورة، المجموع 6236)
  static const List<int> _surahAyahCounts = [
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128, 111, 110, 98, 135,
    112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73, 54, 45, 83, 182, 88, 75, 85,
    54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60, 49, 62, 55, 78, 96, 29, 22, 24, 13,
    14, 11, 11, 18, 12, 12, 30, 52, 52, 44, 28, 28, 20, 56, 40, 31, 50, 40, 46, 42,
    29, 19, 36, 25, 22, 17, 19, 26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11,
    11, 8, 3, 9, 5, 4, 7, 3, 6, 3, 5, 4, 5, 6,
  ];

  // لتغيير السلوك: TextAlign.center = توسيط السطر الأخير
  static const TextAlign _surahLastLineAlign = TextAlign.center;

  // يفرد الـ spans المتداخلة إلى قائمة أوراق مع الحفاظ على الأنماط
  void _flattenSpans(InlineSpan span, TextStyle? inherited, List<InlineSpan> out) {
    if (span is TextSpan) {
      final TextStyle? style = inherited == null ? span.style : inherited.merge(span.style);
      if (span.text != null && span.text!.isNotEmpty) {
        out.add(TextSpan(text: span.text, style: style, recognizer: span.recognizer));
      }
      if (span.children != null) {
        for (final c in span.children!) {
          _flattenSpans(c, style, out);
        }
      }
    } else {
      out.add(span); // WidgetSpan يُحسب كحرف واحد
    }
  }

  // يعيد الجزء الذي يبدأ من موضع نصي معيّن
  List<InlineSpan> _spansFromOffset(List<InlineSpan> leaves, int offset) {
    final List<InlineSpan> result = [];
    int pos = 0;
    for (final leaf in leaves) {
      final int len = (leaf is TextSpan) ? (leaf.text?.length ?? 0) : 1;
      final int end = pos + len;
      if (end <= offset) {
        // قبل نقطة القسم: تجاهله
      } else if (pos >= offset) {
        result.add(leaf);
      } else if (leaf is TextSpan) {
        result.add(TextSpan(text: leaf.text!.substring(offset - pos), style: leaf.style, recognizer: leaf.recognizer));
      }
      pos = end;
    }
    return result;
  }

  // مستشعر الضغط المطوّل لعلامة الآية (يُنشأ مرة واحدة لكل آية ويُتلف في dispose)
  LongPressGestureRecognizer _ayahRecognizerFor(Map<String, dynamic> v) {
    final String key = "${v['surah_num']}:${v['ayah_num']}";
    final rec = _ayahRecognizers.putIfAbsent(key, () => LongPressGestureRecognizer());
    rec.onLongPress = () {
      HapticFeedback.heavyImpact();
      _showAyahOptionsBottomSheet(v);
    };
    return rec;
  }

  // true = يُوسَّط السطر الأخير في كل صفحة (حتى في منتصف السورة)، false = في نهاية السورة فقط
  static const bool _centerLastLineOfEveryPage = true;

  // نص الآيات: محاذاة كاملة لكل الأسطر، والسطر الأخير يُوسَّط:
  // - في نهاية كل سورة.
  // - وفي نهاية كل صفحة (حتى في منتصف السورة) إذا كان _centerLastLineOfEveryPage = true.
  Widget _buildVersesText({required TextSpan span, required bool isEndOfSurah}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxW = constraints.maxWidth;

        Widget plain([TextAlign align = TextAlign.justify]) => RichText(
          textAlign: align,
          textDirection: ui.TextDirection.rtl,
          text: span,
        );

        final TextPainter tp = TextPainter(
          text: span,
          textDirection: ui.TextDirection.rtl,
          textAlign: TextAlign.justify,
        )..layout(maxWidth: maxW);

        final lines = tp.computeLineMetrics();
        if (lines.isEmpty || !maxW.isFinite) {
          tp.dispose();
          return plain();
        }

        final last = lines.last;

        // لا حاجة لأي معالجة: يبقى العرض الأصلي
        if (!isEndOfSurah && !_centerLastLineOfEveryPage) {
          tp.dispose();
          return plain();
        }

        // سطر واحد فقط: يُوسَّط كاملاً
        if (lines.length == 1) {
          tp.dispose();
          return plain(_surahLastLineAlign);
        }

        final int totalLen = span.toPlainText(includePlaceholders: true).length;
        final double fullH = tp.height;
        final prev = lines[lines.length - 2];
        final double lastTop = last.baseline - last.ascent;
        final double prevBottom = prev.baseline + prev.descent;
        final double clipH = ((prevBottom + lastTop) / 2).clamp(0.0, fullH);
        final double gap = (lastTop - clipH).clamp(0.0, double.infinity);
        // بداية السطر الأخير: نسأل الـ TextPainter عن حدود السطر الذي يحوي آخر حرف
        final int splitOffset = tp.getLineBoundary(TextPosition(offset: totalLen - 1)).start;
        tp.dispose();

        if (splitOffset <= 0 || splitOffset >= totalLen) {
          debugPrint("آخر سطر: تعذّر التقسيم splitOffset=$splitOffset totalLen=$totalLen lines=${lines.length}");
          return plain();
        }

        final List<InlineSpan> leaves = [];
        _flattenSpans(span, null, leaves);
        final List<InlineSpan> lastLineSpans = _spansFromOffset(leaves, splitOffset);
        if (lastLineSpans.isEmpty) {
          debugPrint("آخر سطر: لا توجد spans للسطر الأخير splitOffset=$splitOffset");
          return plain();
        }

        final Widget lastLineWidget = RichText(
          textAlign: _surahLastLineAlign,
          textDirection: ui.TextDirection.rtl,
          text: TextSpan(children: lastLineSpans),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // كل الأسطر ما عدا الأخير: نفس النص المحاذى تماماً، مقصوص عند بداية السطر الأخير
            SizedBox(
              height: clipH,
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: fullH,
                  child: plain(),
                ),
              ),
            ),
            SizedBox(height: gap),
            lastLineWidget,
          ],
        );
      },
    );
  }

  Widget _buildVersesBlock(List<Map<String, dynamic>> versesList, {bool isSurahEnd = false}) {
    if (versesList.isEmpty) return const SizedBox.shrink();

    final bool isDark = (_currentTheme == 'dark');
    final bool isGreen = (_currentTheme == 'green');
    final bool isColorful = (_currentTheme == 'colorful');
    final bool isThemeDarkOrGreenOrColorful = isDark || isGreen || isColorful;




    // 🌟 اشتقاق الألوان لحظياً وديناميكياً حسب الثيم الحالي لضمان التحديث الفوري
    final Color dynamicCardColor = switch (_currentTheme) {
      'dark' => const Color(0xFF1F1F1F),
      'green' => const Color(0xFF16331A),
      'colorful' => const Color(0xFF1E293B),
      _ => Colors.white,
    };

    final Color dynamicShadowColor = switch (_currentTheme) {
      'dark' => const Color(0xFF333333),
      'green' => const Color(0xFF1B5E20),
      'colorful' => const Color(0xFF1E3A8A),
      _ => const Color(0xFF5D4037),
    };

    int surahNum = versesList.first['surah_num'] ?? 0;
    bool isStartOfSurah = versesList.any((v) => v['ayah_num'] == 1);
    bool showBasmalahHeader = (surahNum != 1 && surahNum != 9 && isStartOfSurah);
    // هل يحتوي هذا المقطع على آخر آية في السورة؟ (لتوسيط السطر الأخير)
    final int lastAyahOfSurah = (surahNum >= 1 && surahNum <= 114) ? _surahAyahCounts[surahNum - 1] : -1;
    final bool isEndOfSurah = isSurahEnd || versesList.any((v) => v['ayah_num'].toString() == lastAyahOfSurah.toString());

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4.0),
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(border: Border.all(color: dynamicShadowColor, width: 1.5), borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: dynamicCardColor, // 🌟 يتغير لحظياً مع اختيار الثيم
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: dynamicShadowColor.withValues(alpha: 0.08), blurRadius: 6, spreadRadius: 1)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showBasmalahHeader)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Center(
                  child: Text(
                    ":",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'BesmallahFont',
                      fontSize: 50.0,
                      color: isThemeDarkOrGreenOrColorful ? const Color(0xFFFFD700) : const Color(0xFF817E5E),
                      height: 0.5,
                    ),
                  ),
                ),
              ),
            _buildVersesText(
              isEndOfSurah: isEndOfSurah,
              span: TextSpan(
                children: versesList.map<InlineSpan>((v) { // 🌟 هنا نستخدم versesList القادمة كمعامل للدالة
                  String text = v['text'] ?? "";
                  int ayahNum = v['ayah_num'] ?? 0;
                  final bool playingNow = _audio.isCurrent(v['surah_num'], v['ayah_num']);
                  final int rubKind = _rubKindOf((v['surah_num'] as num?)?.toInt() ?? 0, ayahNum); // نوع بداية الربع أو -1

                  return TextSpan(
                    style: playingNow ? TextStyle(backgroundColor: quranHighlightFor(_currentTheme)) : null,
                    children: [
                      // 🌟 استدعاء دالة التلوين المتقدمة مع تمرير _currentTheme الحالي
                      ..._buildHighlightedTextSpans(
                        text,
                        isThemeDarkOrGreenOrColorful,
                        _currentFontSize,
                        _selectedFont,
                        _currentTheme,
                        rubKind: rubKind,
                      ),

                      // رقم الآية: TextSpan عادي (بدل WidgetSpan) ليبقى ترتيب الأرقام صحيحاً في النص RTL
                      ..._ayahMarkerSpans(ayahNum, isThemeDarkOrGreenOrColorful, _ayahRecognizerFor(v)),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🌟 فاصل الآية: القوسان ذهبيان أكبر، والرقم أصغر بلون مغاير (كلها TextSpan للحفاظ على ترتيب RTL)
  List<InlineSpan> _ayahMarkerSpans(int ayahNum, bool darkish, GestureRecognizer? recognizer) {
    final Color bracketColor = darkish ? const Color(0xFFFFD700) : const Color(0xFFC5953B);
    final Color numberColor = darkish ? const Color(0xFFFFF3C4) : const Color(0xFF5D4037);
    TextStyle style(double factor, Color color) => TextStyle(
      inherit: false,
      fontFamily: 'ScheherazadeBold',
      fontSize: _currentFontSize * factor,
      color: color,
      fontWeight: FontWeight.bold,
    );
    return [
      TextSpan(text: "\u200F﴿", style: style(0.9, bracketColor), recognizer: recognizer),
      TextSpan(text: "$ayahNum", style: style(0.62, numberColor), recognizer: recognizer),
      TextSpan(text: "﴾\u200F ", style: style(0.9, bracketColor), recognizer: recognizer),
    ];
  }

  // 🌟 ترويسة السورة المرسومة: حلقة ذهبية، لوحة بتدرج الثيم، واسم السورة بين زخرفتين
  Widget _buildPaintedSurahHeader(String displayName, bool isArabic) {
    final List<Color> panel = _surahPlaqueColorsFor(_currentTheme);
    final bool darkish = _currentTheme != 'classic';
    final Color nameColor = darkish ? const Color(0xFFFFD700) : const Color(0xFF5D4037);

    Widget fadeLine(bool fromRight) => Expanded(
      child: Container(
        height: 1.3,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: fromRight ? Alignment.centerRight : Alignment.centerLeft,
            end: fromRight ? Alignment.centerLeft : Alignment.centerRight,
            colors: [const Color(0xFFD4AF37).withValues(alpha: 0.0), const Color(0xFFD4AF37)],
          ),
        ),
      ),
    );
    Widget diamond() => Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: const Color(0xFFD4AF37),
          border: Border.all(color: const Color(0xFF8B6508), width: 0.7),
        ),
      ),
    );

    return Container(
      margin: const EdgeInsets.only(top: 4.0, bottom: 2.0, left: 10.0, right: 10.0),
      padding: const EdgeInsets.all(2.2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _kGoldRing),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: panel),
        ),
        child: Row(
          children: [
            fadeLine(true),
            const SizedBox(width: 8),
            diamond(),
            const SizedBox(width: 10),
            Flexible(
              flex: 0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    displayName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: isArabic ? 'SurahNameV2' : 'ScheherazadeBold',
                      fontSize: isArabic ? 40 : 18,
                      height: 1.2,
                      color: nameColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            diamond(),
            const SizedBox(width: 8),
            fadeLine(false),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahHeaderCard(String surahName, int surahNumber) {
    final currentLocale = Localizations.localeOf(context).languageCode;
    final bool isDark = (_currentTheme == 'dark');
    final bool isGreen = (_currentTheme == 'green');

    String displayName;
    if (currentLocale == 'ar') {
      displayName = surahNumber == 102 ? String.fromCharCode(0xE102) : String.fromCharCode(0xE000 + surahNumber);
    } else {
      displayName = (surahNumber >= 1 && surahNumber <= englishSurahNames.length) ? englishSurahNames[surahNumber - 1] : "Surah $surahNumber";
    }

    if (_usePaintedPageFrame) return _buildPaintedSurahHeader(displayName, currentLocale == 'ar');

    return Container(
      margin: const EdgeInsets.only(top: 2.0, bottom: 0.5, left: 10.0, right: 10.0),
      height: 65,
      decoration: const BoxDecoration(
        image: DecorationImage(image: AssetImage('assets/images/30.png'), fit: BoxFit.fill),
      ),
      alignment: Alignment.center,
      child: SizedBox(
        width: 200,
        height: 50,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 0.0),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF252525).withValues(alpha: 0.95)
                : (isGreen ? const Color(0xFF16331A).withValues(alpha: 0.95) : Colors.white.withValues(alpha: 0.85)),
            borderRadius: BorderRadius.circular(6.0),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 1, offset: Offset(0, 1))],
          ),
          child: Text(
            displayName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: currentLocale == 'ar' ? 'SurahNameV2' : 'ScheherazadeBold',
              fontSize: currentLocale == 'ar' ? 45 : 18,
              color: (isDark || isGreen) ? const Color(0xFFFFD700) : shadowColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
  // تصميم عنصر القائمة المضغوط المطابق للنافذة الجانبية
  Widget _buildCompactMenuOption({required IconData icon, required String title, required Color color, required VoidCallback onTap}) {
    // 🌟 إذا لم يكن الثيم كلاسيكي (أي أنه أخضر عميق أو داكن)، فالنص أبيض ناصع 100%
    final bool isNotClassic = _currentTheme != 'classic';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.25)),
              color: color.withValues(alpha: 0.04),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 10),
                // 🌟 النص يظهر أبيض ناصعاً وواضحاً جداً في الثيمين الداكن والأخضر العميق
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isNotClassic ? Colors.white : shadowColor,
                      fontFamily: _uiFont,
                    ),
                  ),
                ),
                // 🌟 السهم الجانبي متكيف بوضوح تام
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: (isNotClassic ? Colors.white70 : shadowColor).withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // نافذة مستقلة للتفسير مع زر التحميل أوفلاين
  // نافذة مستقلة للتفسير أوسع قليلاً وأكثر راحة للقراءة
  // نافذة مستقلة للتفسير (تأخذ عرض أوسع 94% من الشاشة ومحسنة الأداء)
  // ---------------------------------------------------------------------------
  // مساعدات عرض التفسير: اسم الكتاب + تنظيف النص وتقسيمه إلى فقرات موحّدة
  // ---------------------------------------------------------------------------
  String _tafseerBookLabel(TafseerBook b, Map<String, String> opt, String locale) {
    if (b.id == 'muyassar') return opt['muyassar']!;
    if (b.id == 'jalalayn') return opt['jalalayn']!;
    return (locale == 'ar' || b.en.isEmpty) ? b.name : b.en;
  }

  List<String> _tafseerParagraphs(String raw) {
    String t = raw
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll(RegExp(r'<\s*br\s*/?\s*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</\s*p\s*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&');
    t = t.replaceAll(RegExp(r'[ \t\u00A0]+'), ' ');
    return t
        .split('\n')
        .map((String l) => l.trim())
        .where((String l) => l.isNotEmpty)
        .toList();
  }

  void _showTafseerDialog(int surahNum, int ayahNum, String cleanText, String defaultTafseer, Map<String, String> opt) {
    final bool isDark = _currentTheme == 'dark';
    final bool isGreen = _currentTheme == 'green';
    final bool isThemeDarkOrGreen = isDark || isGreen;
    final String currentLocale = Localizations.localeOf(context).languageCode;

    final Color dialogBg = isThemeDarkOrGreen ? (isDark ? const Color(0xFF1E1E1E) : const Color(0xFF16331A)) : cardColor;
    final Color dialogBorder = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;
    final Color textColor = isThemeDarkOrGreen ? Colors.white : shadowColor;
    final Color tafseerTextColor = isThemeDarkOrGreen ? Colors.white : Colors.black87;
    final Color accent = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;

    String selectedType = QuranDbHelper.tafseerBooks.any((TafseerBook b) => b.id == defaultTafseer)
        ? defaultTafseer
        : 'muyassar';
    bool isDownloading = false;
    double downloadProgress = 0.0;

    // الـ Future يُنشأ مرة واحدة لكل كتاب (وليس عند كل إعادة بناء)
    Future<String> fetchTafseer(String type) async {
      try {
        final String? res = await QuranDbHelper.getTafseer(surahNum, ayahNum, type);
        return res ?? opt['not_available']!;
      } catch (e) {
        throw Exception('فشل التحميل: $e');
      }
    }

    Future<String> tafseerFuture = fetchTafseer(selectedType);

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: dialogBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: dialogBorder, width: 1.5)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            opt['tafseer']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: accent, fontFamily: _uiFont),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            isDownloading
                                ? SizedBox(
                              width: 35,
                              height: 35,
                              child: Center(child: Text("${(downloadProgress * 100).toStringAsFixed(0)}%", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textColor))),
                            )
                                : IconButton(
                              icon: Icon(Icons.download_rounded, size: 20, color: isThemeDarkOrGreen ? const Color(0xFFFFD700) : const Color(0xFF8B6508)),
                              tooltip: opt['download_offline'],
                              onPressed: () async {
                                setDialogState(() { isDownloading = true; downloadProgress = 0.0; });
                                try {
                                  await QuranDbHelper.downloadFullBook(
                                    bookId: selectedType,
                                    onProgress: (prog) {
                                      if (dialogContext.mounted) setDialogState(() => downloadProgress = prog);
                                    },
                                  );
                                  if (dialogContext.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ تم تنزيل التفسير أوفلاين بنجاح!"), backgroundColor: Colors.green));
                                  }
                                } catch (e) {
                                  if (dialogContext.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ خطأ: $e"), backgroundColor: Colors.red));
                                  }
                                } finally {
                                  if (dialogContext.mounted) setDialogState(() => isDownloading = false);
                                }
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.close, size: 18, color: isThemeDarkOrGreen ? Colors.white70 : shadowColor),
                              onPressed: () => Navigator.pop(dialogContext),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 10),

                    // اختيار الكتاب: قائمة منسدلة تضم كل الكتب
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: accent.withValues(alpha: 0.7), width: 1.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedType,
                          isExpanded: true,
                          dropdownColor: dialogBg,
                          iconEnabledColor: accent,
                          menuMaxHeight: 320,
                          borderRadius: BorderRadius.circular(12),
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: textColor, fontFamily: _uiFont),
                          items: [
                            for (final TafseerBook b in QuranDbHelper.tafseerBooks)
                              DropdownMenuItem<String>(
                                value: b.id,
                                child: Text(_tafseerBookLabel(b, opt, currentLocale)),
                              ),
                          ],
                          onChanged: isDownloading
                              ? null
                              : (String? v) {
                            if (v == null) return;
                            setDialogState(() {
                              selectedType = v;
                              tafseerFuture = fetchTafseer(v);
                            });
                            SharedPreferences.getInstance().then((SharedPreferences sp) => sp.setString('selected_tafseer', v));
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isThemeDarkOrGreen ? Colors.white10 : shadowColor.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isThemeDarkOrGreen ? Colors.white24 : Colors.transparent),
                      ),
                      child: Text(
                        "$cleanText ﴿$ayahNum﴾",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: _selectedFont,
                          fontSize: 15,
                          color: isThemeDarkOrGreen ? Colors.amber[200] : shadowColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // عرض التفسير: فقرات منظّفة وموحّدة التنسيق لكل الكتب
                    Flexible(
                      child: FutureBuilder<String>(
                        future: tafseerFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: CircularProgressIndicator(color: accent),
                              ),
                            );
                          }
                          if (snapshot.hasError) {
                            return Center(
                              child: Text(
                                "تعذر تحميل التفسير. تحقق من قاعدة البيانات.",
                                style: TextStyle(color: Colors.redAccent, fontSize: 13, fontFamily: _uiFont),
                              ),
                            );
                          }

                          final List<String> paragraphs = _tafseerParagraphs(snapshot.data ?? opt['not_available']!);

                          return SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (int i = 0; i < paragraphs.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 10),
                                  Text(
                                    paragraphs[i],
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.justify,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontFamily: 'ScheherazadeBold',
                                      height: 1.85,
                                      color: tafseerTextColor,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // نافذة خيارات النسخ والمشاركة
  void _showCopyShareOptions(BuildContext context, String cleanText, int ayahNum, int surahNum, String currentLocale, Map<String, String> opt) {
    // 🌟 فحص الثيم الحالي (داكن أو أخضر عميق) لتحديد الألوان بدقة
    final bool isDark = _currentTheme == 'dark';
    final bool isGreen = _currentTheme == 'green';
    final bool isThemeDarkOrGreen = isDark || isGreen;

    final Color dialogBg = isThemeDarkOrGreen ? (isDark ? const Color(0xFF1E1E1E) : const Color(0xFF16331A)) : cardColor;
    final Color dialogBorder = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;
    final Color titleColor = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;
    final Color textColor = isThemeDarkOrGreen ? Colors.white : shadowColor;
    final Color subtitleColor = isThemeDarkOrGreen ? Colors.white70 : Colors.grey;
    final Color iconColor = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;

    const List<String> arabicSurahNames = [
      "الفاتحة", "البقرة", "آل عمران", "النساء", "المائدة", "الأنعام", "الأعراف", "الأنفال", "التوبة", "يونس",
      "هود", "يوسف", "الرعد", "إبراهيم", "الحجر", "النحل", "الإسراء", "الكهف", "مريم", "طه",
      "الأنبياء", "الحج", "المؤمنون", "النور", "الفرقان", "الشعراء", "النمل", "القصص", "العنكبوت", "الروم",
      "لقمان", "السجدة", "الأحزاب", "سبأ", "فاطر", "يس", "الصافات", "ص", "الزمر", "غافر",
      "فصلت", "الشورى", "الزخرف", "الدخان", "الجاثية", "الأحقاف", "محمد", "الفتح", "الحجرات", "ق",
      "الذاريات", "الطور", "النجم", "القمر", "الرحمن", "الواقعة", "الحديد", "المجادلة", "الحشر", "الممتحنة",
      "الصف", "الجمعة", "المنافقون", "التغابن", "الطلاق", "التحريم", "الملك", "القلم", "الحاقة", "المعارج",
      "نوح", "الجن", "المزمل", "الممدثر", "القيامة", "الإنسان", "المرسلات", "النبأ", "النازعات", "عبس",
      "التكوير", "الانفطار", "المطففين", "الانشقاق", "البروج", "الطارق", "الأعلى", "الغاشية", "الفجر", "البلد",
      "الشمس", "الليل", "الضحى", "الشرح", "التين", "العلق", "القدر", "البينة", "الزلزال", "العاديات",
      "القارعة", "التكاثر", "العصر", "الهمزة", "الفيل", "قريش", "الماعون", "الكوثر", "الكافرون", "النصر",
      "المسد", "الإخلاص", "الفلق", "الناس"
    ];

    String surahTitle = currentLocale == 'ar'
        ? (surahNum >= 1 && surahNum <= arabicSurahNames.length ? arabicSurahNames[surahNum - 1] : "سورة رقم $surahNum")
        : (surahNum >= 1 && surahNum <= englishSurahNames.length ? englishSurahNames[surahNum - 1] : "Surah $surahNum");

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: dialogBg, // 🌟 خلفية متكيفة مع الثيمين الداكن والأخضر العميق
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: dialogBorder, width: 1.5), // 🌟 إطار ذهبي فاخر
          ),
          title: Text(
            opt['copy_share']!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: titleColor,
              fontFamily: _uiFont,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.copy, color: iconColor),
                title: Text(
                  opt['copy_text']!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor, // 🌟 نص أبيض ناصع في الداكن والأخضر العميق
                  ),
                ),
                subtitle: Text(
                  "$surahTitle • آية $ayahNum",
                  style: TextStyle(fontSize: 11, color: subtitleColor),
                ),
                onTap: () {
                  Navigator.pop(dialogContext);
                  Clipboard.setData(ClipboardData(text: "$cleanText ﴿$ayahNum﴾\n《 $surahTitle • آية $ayahNum 》"));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(opt['copy_toast']!), duration: const Duration(seconds: 1)),
                  );
                },
              ),
              Divider(height: 1, color: isThemeDarkOrGreen ? Colors.white24 : Colors.black12),
              ListTile(
                leading: const Icon(Icons.image_outlined, color: Color(0xFFC5953B)),
                title: Text(
                  opt['share_card']!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor, // 🌟 نص أبيض ناصع في الداكن والأخضر العميق
                  ),
                ),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _showAyahCardDialog(cleanText, ayahNum, surahNum);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSurahIndex() {
    final currentLocale = Localizations.localeOf(context).languageCode;
    final bool isDark = (_currentTheme == 'dark');
    final bool isGreen = (_currentTheme == 'green');
    final bool isThemeDarkOrGreen = isDark || isGreen;

    final Color contentColor = isThemeDarkOrGreen ? Colors.white : shadowColor;
    final Color accentColor = isThemeDarkOrGreen ? const Color(0xFFD4AF37) : const Color(0xFF8B6508);
    final Color avatarBgColor = isThemeDarkOrGreen ? Colors.white24 : shadowColor;

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor, // خلفية متكيفة
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (BuildContext sheetContext) => Directionality(
        textDirection: ui.TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(currentLocale == 'ar' ? "فهرس السور" : "Surah Index", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : contentColor)),
              Divider(color: contentColor.withValues(alpha: 0.3)),
              Expanded(
                child: ListView.builder(
                  itemCount: 114,
                  itemBuilder: (context, index) {
                    var surah = _allSurahs.isNotEmpty && index < _allSurahs.length ? _allSurahs[index] : {};
                    int sNum = index + 1;
                    int pageNum = surah['page'] ?? 1;

                    String displayName = currentLocale == 'ar'
                        ? (sNum == 102 ? String.fromCharCode(0xE102) : String.fromCharCode(0xE000 + sNum))
                        : (sNum >= 1 && sNum <= englishSurahNames.length ? englishSurahNames[sNum - 1] : "Surah $sNum");

                    return ListTile(
                      leading: CircleAvatar(backgroundColor: avatarBgColor, child: Text("$sNum", style: const TextStyle(color: Colors.white, fontSize: 12))),
                      title: Text(
                        displayName,
                        style: TextStyle(
                          fontFamily: currentLocale == 'ar' ? 'SurahNameV2' : 'ScheherazadeBold',
                          fontSize: currentLocale == 'ar' ? 25 : 18,
                          color: contentColor,
                          fontWeight: currentLocale == 'ar' ? FontWeight.normal : FontWeight.bold,
                        ),
                      ),
                      trailing: Text("$pageNum", style: TextStyle(fontWeight: FontWeight.bold, color: accentColor)),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _jumpToValidPage(pageNum);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _getJuzNumber(int page) {
    final List<int> juzPages = [
      1, 22, 42, 62, 82, 102, 122, 142, 162, 182,
      202, 222, 242, 262, 282, 302, 322, 342, 362, 382,
      402, 422, 442, 462, 482, 502, 522, 542, 562, 582
    ];

    for (int i = juzPages.length - 1; i >= 0; i--) {
      if (page >= juzPages[i]) {
        return i + 1;
      }
    }
    return 1;
  }


  // دالة مساعدة لتلوين الكلمات المستهدفة (اسم الجلالة، أسماء الله الحسنى، محمد، وأكثر الكلمات تكراراً)
  static final RegExp _harakatRegex = RegExp(r'[\u064B-\u065F\u0670]');

  // 🌟 آيات السجدة: علامة السجدة ۩ (U+06E9) موجودة أصلاً في نص الآية في القاعدة.
  // لكل ثيم لون مميز للآية (كلماتها العادية) ولون آخر بارز للعلامة نفسها.
  static const String _sajdahMark = '\u06E9';
  static const Map<String, Color> _sajdahAyahColors = {
    'classic': Color(0xFFB3261E),  // قرمزي على الخلفية البيضاء
    'dark': Color(0xFFF48FB1),     // وردي فاتح على الداكن
    'green': Color(0xFFFF8A80),    // مرجاني على الأخضر الداكن
    'colorful': Color(0xFFFFB74D), // كهرماني على الأزرق الداكن
  };
  static const Map<String, Color> _sajdahMarkColors = {
    'classic': Color(0xFF1565C0),  // أزرق عميق
    'dark': Color(0xFFB388FF),     // بنفسجي
    'green': Color(0xFFE040FB),    // أرجواني ساطع
    'colorful': Color(0xFFFF6E6E), // أحمر فاتح
  };

  // 🌟 تمييز بداية كل ربع: العلامة ۞ وأول كلمات الآية بلون خاص بنوع الربع في كل ثيم
  // الترتيب: [بداية الحزب (وبداية الجزء)، ربع الحزب، نصف الحزب، ثلاثة أرباع الحزب]
  static const Map<String, List<Color>> _rubKindColors = {
    'classic': [Color(0xFF6A1B9A), Color(0xFF00796B), Color(0xFFE65100), Color(0xFF1565C0)],  // أرجواني، أخضر مزرق، برتقالي، أزرق
    'dark': [Color(0xFFB2FF59), Color(0xFFEA80FC), Color(0xFF82B1FF), Color(0xFFFF6E6E)],     // ليموني، أوركيد، أزرق فاتح، مرجاني
    'green': [Color(0xFFB39DDB), Color(0xFF90CAF9), Color(0xFFF48FB1), Color(0xFFE6EE9C)],    // لافندر، سماوي، وردي، ليموني باهت
    'colorful': [Color(0xFFC792EA), Color(0xFFF1FA8C), Color(0xFFFFAB91), Color(0xFF82AAFF)], // بنفسجي، أصفر، خوخي، أزرق
  };
  static const int _rubHighlightWords = 3; // عدد الكلمات الملوّنة بعد العلامة (غيّرها إلى 2 لكلمتين)
  static const String _hizbSignMark = '\u06DE'; // علامة ۞
  // الرقم المطلق لأول آية في الربع -> ترتيب الربع (0..239)
  static final Map<int, int> _rubIndexByAyahId = {
    for (int i = 0; i < _rubStartAyahIds.length; i++) _rubStartAyahIds[i]: i,
  };

  // نوع الربع الذي تبدأ به الآية: 0 بداية حزب، 1 ربع، 2 نصف، 3 ثلاثة أرباع، أو -1 إن لم تكن بداية ربع
  int _rubKindOf(int surah, int ayah) {
    if (surah < 1 || surah > 114 || ayah < 1) return -1;
    final int? idx = _rubIndexByAyahId[_surahOffsets[surah - 1] + ayah];
    return idx == null ? -1 : idx % 4;
  }

  // ===========================================================================
  // 🌟 شريط الحزب العائم: رقم الحزب وربعه ونصفه وثلاثة أرباعه
  // ===========================================================================
  // الرقم المطلق لأول آية في كل ربع حزب (240 ربعاً). الرقم المطلق = ترتيب الآية في المصحف
  // من 1 إلى 6236 (يساوي عمود id في جدول ayahs). القائمة من بيانات حفص الرسمية، وقورنت بعلامات
  // ۞ في قاعدتك، فالقاعدة تحوي 199 علامة فقط من 240 (تنقص علامات الأرباع التي تبدأ بأول السورة).
  static const List<int> _rubStartAyahIds = [
    1, 33, 51, 67, 82, 99, 113, 131, 149, 165,
    184, 196, 210, 226, 240, 250, 260, 270, 279, 290,
    308, 326, 345, 368, 386, 406, 426, 446, 464, 479,
    494, 505, 517, 529, 551, 567, 581, 593, 607, 628,
    641, 656, 670, 681, 696, 710, 720, 736, 751, 766,
    778, 802, 825, 848, 863, 884, 900, 916, 930, 940,
    955, 985, 1001, 1019, 1042, 1071, 1096, 1110, 1125, 1143,
    1161, 1182, 1201, 1221, 1236, 1254, 1269, 1281, 1295, 1310,
    1328, 1346, 1357, 1375, 1390, 1417, 1435, 1454, 1479, 1497,
    1514, 1534, 1557, 1581, 1603, 1626, 1649, 1673, 1697, 1712,
    1726, 1742, 1760, 1778, 1803, 1852, 1902, 1931, 1952, 1976,
    1991, 2012, 2030, 2052, 2079, 2099, 2128, 2157, 2172, 2191,
    2215, 2239, 2272, 2309, 2349, 2403, 2431, 2459, 2484, 2512,
    2534, 2566, 2596, 2614, 2633, 2655, 2674, 2709, 2748, 2792,
    2812, 2826, 2844, 2856, 2876, 2908, 2933, 2984, 3043, 3113,
    3160, 3186, 3215, 3241, 3264, 3281, 3303, 3328, 3341, 3366,
    3386, 3410, 3440, 3463, 3491, 3514, 3534, 3551, 3564, 3584,
    3593, 3616, 3630, 3652, 3675, 3701, 3733, 3765, 3810, 3871,
    3933, 3991, 4022, 4066, 4090, 4111, 4134, 4154, 4174, 4199,
    4227, 4243, 4265, 4285, 4299, 4323, 4349, 4382, 4431, 4485,
    4511, 4531, 4555, 4578, 4601, 4613, 4626, 4657, 4706, 4759,
    4810, 4855, 4902, 4980, 5054, 5091, 5105, 5118, 5137, 5157,
    5178, 5192, 5218, 5230, 5242, 5272, 5324, 5394, 5448, 5495,
    5552, 5610, 5673, 5759, 5830, 5885, 5949, 6024, 6091, 6155,
  ];

  // عدد الآيات قبل كل سورة (لتحويل سورة/آية إلى الرقم المطلق)
  static final List<int> _surahOffsets = () {
    final List<int> out = [];
    int sum = 0;
    for (final int c in _surahAyahCounts) {
      out.add(sum);
      sum += c;
    }
    return out;
  }();

  final Map<int, _HizbPageInfo> _hizbPageCache = {};

  // 🌟 الشريط يظهر لثوانٍ عند فتح صفحة فيها علامة حزب/ربع/نصف/ثلاثة أرباع ثم يختفي
  bool _hizbBarVisible = false;
  List<int> _hizbBarMarks = const [];
  Timer? _hizbBarTimer;
  static const Duration _hizbBarShowFor = Duration(seconds: 4);
  // أيقونة التطبيق في الشريط. يجب أن يكون الملف مذكوراً في قسم assets في pubspec.yaml
  // (هذه صورة المقدمة للأيقونة التكيفية 31.png، وخلفيتها #2C2C2C كما في إعداد أيقونة التشغيل)
  static const String _appIconAsset = 'assets/images/31.png';
  static const Color _appIconBackground = Color(0xFF2C2C2C);
  static const double _appIconZoom = 1.5; // صور الأيقونة التكيفية فيها هوامش، فنكبّرها قليلاً

  void _triggerHizbBar() {
    _hizbBarTimer?.cancel();
    if (!mounted) return;
    final _HizbPageInfo? info = _hizbInfoForPage(_currentPage);
    if (info == null || info.marks.isEmpty) {
      if (_hizbBarVisible) setState(() => _hizbBarVisible = false);
      return;
    }
    setState(() {
      _hizbBarMarks = info.marks;
      _hizbBarVisible = true;
    });
    _hizbBarTimer = Timer(_hizbBarShowFor, () {
      if (mounted) setState(() => _hizbBarVisible = false);
    });
  }

  // يظهر الشريط أو يختفي (يمكن ربطه بإعداد لاحقاً)
  static const bool _showHizbBar = true;

  _HizbPageInfo? _hizbInfoForPage(int page) {
    final _HizbPageInfo? cached = _hizbPageCache[page];
    if (cached != null) return cached;

    final List<Map<String, dynamic>>? verses = _pagesMap[page];
    if (verses == null || verses.isEmpty) return null;

    int firstId = 1 << 30;
    int lastId = 0;
    for (final Map<String, dynamic> v in verses) {
      final int s = (v['surah_num'] as num?)?.toInt() ?? 0;
      final int a = (v['ayah_num'] as num?)?.toInt() ?? 0;
      if (s < 1 || s > 114 || a < 1) continue;
      final int id = _surahOffsets[s - 1] + a;
      if (id < firstId) firstId = id;
      if (id > lastId) lastId = id;
    }
    if (lastId == 0) return null;

    // الربع الذي تبدأ به الصفحة: آخر ربع يبدأ عند آية <= أول آية في الصفحة
    int k = 0;
    for (int i = 0; i < _rubStartAyahIds.length; i++) {
      if (_rubStartAyahIds[i] <= firstId) {
        k = i;
      } else {
        break;
      }
    }

    // علامات الأرباع الواقعة داخل هذه الصفحة
    final List<int> marks = [
      for (int i = 0; i < _rubStartAyahIds.length; i++)
        if (_rubStartAyahIds[i] >= firstId && _rubStartAyahIds[i] <= lastId) i,
    ];

    final _HizbPageInfo info = _HizbPageInfo(hizb: k ~/ 4 + 1, segment: k % 4, marks: marks);
    _hizbPageCache[page] = info;
    return info;
  }

  // قوالب النصوص (kind: 0 بداية الحزب، 1 ربع الحزب، 2 نصف الحزب، 3 ثلاثة أرباع الحزب)
  static const Map<String, List<String>> _hizbKindTemplates = {
    'ar': ['الحزب {n}', 'ربع الحزب {n}', 'نصف الحزب {n}', 'ثلاثة أرباع الحزب {n}'],
    'en': ['Hizb {n}', '¼ Hizb {n}', '½ Hizb {n}', '¾ Hizb {n}'],
    'fr': ['Hizb {n}', '¼ du Hizb {n}', '½ du Hizb {n}', '¾ du Hizb {n}'],
    'hi': ['हिज़्ब {n}', 'हिज़्ब {n} का चौथाई', 'हिज़्ब {n} का आधा', 'हिज़्ब {n} के तीन चौथाई'],
  };
  String _hizbDigits(int n, String lang) {
    final String s = n.toString();
    if (lang != 'ar') return s;
    const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s.split('').map((String ch) => ar[int.parse(ch)]).join();
  }

  Widget _buildHizbBar() {
    if (_hizbBarMarks.isEmpty) return const SizedBox.shrink();

    final String lang = Localizations.localeOf(context).languageCode;
    final List<String> kinds = _hizbKindTemplates[lang] ?? _hizbKindTemplates['ar']!;

    final bool isDarkTheme = _currentTheme != 'classic';
    final Color pillColor = switch (_currentTheme) {
      'dark' => const Color(0xFF1F1F1F),
      'green' => const Color(0xFF16331A),
      'colorful' => const Color(0xFF1E293B),
      _ => Colors.white,
    };
    final Color borderColor = switch (_currentTheme) {
      'dark' => const Color(0xFF555555),
      'green' => const Color(0xFF2E7D32),
      'colorful' => const Color(0xFF3B5BDB),
      _ => const Color(0xFF8D6E63),
    };
    final Color textColor = isDarkTheme ? Colors.white : const Color(0xFF3E2723);
    final Color accentColor = isDarkTheme ? const Color(0xFFFFD700) : const Color(0xFFB8860B);

    final List<InlineSpan> spans = [];
    for (int i = 0; i < _hizbBarMarks.length; i++) {
      final int k = _hizbBarMarks[i];
      final int hizb = k ~/ 4 + 1;
      final int kind = k % 4;
      if (i > 0) {
        spans.add(TextSpan(
          text: '   •   ',
          style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, color: textColor.withValues(alpha: 0.5)),
        ));
      }
      spans.add(TextSpan(text: '۞ ', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 17, color: accentColor)));
      spans.add(TextSpan(
        text: kinds[kind].replaceAll('{n}', _hizbDigits(hizb, lang)),
        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, height: 1.3, color: textColor, fontWeight: FontWeight.w800),
      ));
    }

    final Widget appIcon = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        color: _appIconBackground,
        child: Transform.scale(
          scale: _appIconZoom,
          child: Image.asset(
            _appIconAsset,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stack) {
              debugPrint('تعذّر تحميل أيقونة الشريط ($_appIconAsset): $error');
              return Icon(Icons.menu_book_rounded, size: 18, color: accentColor);
            },
          ),
        ),
      ),
    );

    return Positioned(
      bottom: 40,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: AnimatedSlide(
          offset: _hizbBarVisible ? Offset.zero : const Offset(0, 1.8),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: _hizbBarVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 350),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: pillColor.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: borderColor, width: 1.2),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: ui.TextDirection.rtl,
                  children: [
                    appIcon,
                    const SizedBox(width: 10),
                    Text.rich(
                      TextSpan(children: spans),
                      textDirection: ui.TextDirection.rtl,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<InlineSpan> _buildHighlightedTextSpans(String text, bool isThemeDarkOrGreenOrColorful, double fontSize, String selectedFont, String currentTheme, {int rubKind = -1}) {
    const List<String> divineNames = ['الله', 'اللَّه', 'للَّه', 'باللَّه', 'واللَّه', 'فاللَّه', 'لله', 'بالله', 'والله', 'فالله'];
    const List<String> husnaNames = ['الرحمن', 'الرحيم', 'السميع', 'البصير', 'العليم', 'الحكيم', 'الغفور', 'اللطيف', 'الخبير', 'العظيم'];
    const List<String> top5Frequent = ['من', 'في', 'على', 'أن', 'لا'];

    List<String> words = text.split(' ');
    List<InlineSpan> spans = [];

    // 🌟 آية سجدة؟ (تحتوي على العلامة ۩)
    final bool isSajdah = text.contains(_sajdahMark);
    final Color sajdahAyahColor = _sajdahAyahColors[currentTheme] ?? _sajdahAyahColors['classic']!;
    final Color sajdahMarkColor = _sajdahMarkColors[currentTheme] ?? _sajdahMarkColors['classic']!;

    // 🌟 بداية ربع: نضع علامة ۞ ملونة في أول الآية (نزيل أي علامة موجودة في النص لنوحّد مكانها
    // ونكمّل الأرباع التي تنقصها العلامة في القاعدة)، ثم نلوّن أول كلمات الآية بلون نوع الربع
    final bool isRubStart = rubKind >= 0;
    final Color rubColor = isRubStart
        ? (_rubKindColors[currentTheme] ?? _rubKindColors['classic']!)[rubKind]
        : Colors.transparent;
    if (isRubStart) {
      words = text.replaceAll(_hizbSignMark, ' ').split(' ').where((String w) => w.trim().isNotEmpty).toList();
      spans.add(TextSpan(
        text: '$_hizbSignMark ',
        style: TextStyle(fontFamily: selectedFont, fontSize: fontSize, height: 2.2, color: rubColor, fontWeight: FontWeight.w900),
      ));
    }

    // 🌟 التصحيح هنا: استخدام String بدلاً من int
    for (int wi = 0; wi < words.length; wi++) {
      final String word = words[wi];
      String cleanWord = word.replaceAll(_harakatRegex, '');

      bool isAllah = divineNames.any((name) => word.contains(name) || cleanWord.contains('الله'));
      bool isHusna = husnaNames.any((name) => cleanWord.contains(name));
      bool isFrequent = top5Frequent.any((freq) => cleanWord == freq);

      Color textColor;
      FontWeight fontWeight;

      if (isAllah) {
        if (currentTheme == 'colorful') {
          textColor = const Color(0xFF00FFFF);
        } else if (currentTheme == 'classic') {
          textColor = const Color(0xFFD4AF37);
        } else {
          textColor = const Color(0xFFFFD700);
        }
        fontWeight = FontWeight.w900;
      } else if (isHusna) {
        if (currentTheme == 'colorful') {
          textColor = const Color(0xFFFF79C6);
        } else {
          textColor = isThemeDarkOrGreenOrColorful ? const Color(0xFFFFB86C) : const Color(0xFF8B4513);
        }
        fontWeight = FontWeight.bold;
      } else if (isFrequent) {
        if (currentTheme == 'colorful') {
          textColor = const Color(0xFF50FA7B);
        } else {
          textColor = isThemeDarkOrGreenOrColorful ? const Color(0xFF8BE9FD) : const Color(0xFF556B2F);
        }
        fontWeight = FontWeight.w600;
      } else {
        textColor = isSajdah
            ? sajdahAyahColor
            : (isThemeDarkOrGreenOrColorful ? Colors.white : const Color(0xFF1A1A1A));
        fontWeight = _getTextWeight();
      }

      // 🌟 كلمات بداية الربع: لون الربع يغلب اللون العادي والكلمات الشائعة، وتبقى ألوان الجلالة وأسماء الله الحسنى
      if (isRubStart && wi < _rubHighlightWords && !isAllah && !isHusna) {
        textColor = rubColor;
        fontWeight = FontWeight.w900;
      }

      // 🌟 الكلمة التي تحمل علامة السجدة: نفصل العلامة ونلوّنها بلون بارز
      if (isSajdah && word.contains(_sajdahMark)) {
        final int markIndex = word.indexOf(_sajdahMark);
        final String beforeMark = word.substring(0, markIndex);
        final String afterMark = word.substring(markIndex + 1);

        if (beforeMark.isNotEmpty) {
          spans.add(TextSpan(
            text: beforeMark,
            style: TextStyle(fontFamily: selectedFont, fontSize: fontSize, height: 2.2, color: textColor, fontWeight: fontWeight),
          ));
        }
        spans.add(TextSpan(
          text: _sajdahMark,
          style: TextStyle(
            fontFamily: selectedFont,
            fontSize: fontSize * 1.2,
            height: 2.2,
            color: sajdahMarkColor,
            fontWeight: FontWeight.w900,
          ),
        ));
        spans.add(TextSpan(
          text: "$afterMark ",
          style: TextStyle(fontFamily: selectedFont, fontSize: fontSize, height: 2.2, color: textColor, fontWeight: fontWeight),
        ));
        continue;
      }

      spans.add(
        TextSpan(
          text: "$word ",
          style: TextStyle(
            fontFamily: selectedFont,
            fontSize: fontSize,
            height: 2.2,
            color: textColor,
            fontWeight: fontWeight,
          ),
        ),
      );
    }

    return spans;
  }
}


// ==========================================
// جسم صفحة المصحف: تمرير داخلي ذكي لا يعطّل تمرير الصفحات
// ==========================================
class _QuranPageBody extends StatefulWidget {
  final List<Widget> children;
  final PageController pageController;
  final bool isHorizontal;

  const _QuranPageBody({
    required this.children,
    required this.pageController,
    required this.isHorizontal,
  });

  @override
  State<_QuranPageBody> createState() => _QuranPageBodyState();
}

class _QuranPageBodyState extends State<_QuranPageBody> {
  final ScrollController _controller = ScrollController();
  bool _canScroll = true;
  bool _chained = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // هل محتوى الصفحة أطول من الشاشة؟ (يحدث مع الخطوط الكبيرة)
  void _measure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final can = _controller.position.maxScrollExtent > 0.5;
      if (can != _canScroll) setState(() => _canScroll = can);
    });
  }

  // عند الوصول لحافة النص نمرّر السحب إلى PageView ليتحرك للصفحة التالية/السابقة
  bool _onScroll(ScrollNotification n) {
    if (widget.isHorizontal) return false;
    final pc = widget.pageController;
    if (!pc.hasClients) return false;

    if (n is OverscrollNotification && n.dragDetails != null) {
      final pos = pc.position;
      pos.jumpTo((pos.pixels + n.overscroll).clamp(pos.minScrollExtent, pos.maxScrollExtent));
      _chained = true;
    } else if (n is ScrollEndNotification && _chained) {
      _chained = false;
      final page = pc.page ?? 0.0;
      final v = n.dragDetails?.primaryVelocity ?? 0.0;
      final int target = v < -300 ? page.ceil() : (v > 300 ? page.floor() : page.round());
      pc.animateToPage(
        target.clamp(0, 603),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    _measure();

    final ScrollPhysics physics = widget.isHorizontal
        ? const BouncingScrollPhysics()
        : (_canScroll ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics());

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: ListView(
        controller: _controller,
        physics: physics,
        children: widget.children,
      ),
    );
  }
}


// معلومات الحزب لصفحة من المصحف
class _HizbPageInfo {
  final int hizb;       // رقم الحزب الذي تبدأ به الصفحة (1..60)
  final int segment;    // الربع الحالي داخل الحزب (0..3)
  final List<int> marks; // فهارس علامات الأرباع الواقعة داخل الصفحة (0..239)

  const _HizbPageInfo({required this.hizb, required this.segment, required this.marks});
}

// رسم كتاب مفتوح: صفحتان بحافة علوية منحنية وانخفاض خفيف عند المنتصف، مع سماكة الأوراق أسفله.
// نصف الكتاب (الأيمن أو الأيسر) مظلَّل ليدل على جهة الصفحة الحالية.
class _OpenBookPainter extends CustomPainter {
  final Color color;
  final bool shadeRight;
  final Color? backdrop; // لون خلفية الصفحة لقطع خط الإطار خلف الكتاب
  const _OpenBookPainter({required this.color, required this.shadeRight, this.backdrop});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;

    final Path leftPage = Path()
      ..moveTo(cx, h * 0.24)
      ..quadraticBezierTo(w * 0.30, -h * 0.02, w * 0.03, h * 0.10)
      ..lineTo(w * 0.03, h * 0.78)
      ..quadraticBezierTo(w * 0.30, h * 0.64, cx, h * 0.88)
      ..close();
    final Path rightPage = Path()
      ..moveTo(cx, h * 0.24)
      ..quadraticBezierTo(w * 0.70, -h * 0.02, w * 0.97, h * 0.10)
      ..lineTo(w * 0.97, h * 0.78)
      ..quadraticBezierTo(w * 0.70, h * 0.64, cx, h * 0.88)
      ..close();

    if (backdrop != null) {
      final Paint back = Paint()..color = backdrop!;
      canvas.drawPath(leftPage, back);
      canvas.drawPath(rightPage, back);
    }

    // الصفحة الحالية مظلَّلة بقوة، والأخرى بشفافية خفيفة جداً
    final Paint shaded = Paint()..color = color.withValues(alpha: 0.38);
    final Paint light = Paint()..color = color.withValues(alpha: 0.07);
    canvas.drawPath(leftPage, shadeRight ? light : shaded);
    canvas.drawPath(rightPage, shadeRight ? shaded : light);

    // سماكة الأوراق: خط ثانٍ أسفل الحافة السفلية
    final Path thickness = Path()
      ..moveTo(w * 0.03, h * 0.90)
      ..quadraticBezierTo(w * 0.30, h * 0.76, cx, h * 1.0)
      ..quadraticBezierTo(w * 0.70, h * 0.76, w * 0.97, h * 0.90);
    canvas.drawPath(
      thickness,
      Paint()
        ..color = color.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.2,
    );

    final Paint outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.4;
    canvas.drawPath(leftPage, outline);
    canvas.drawPath(rightPage, outline);
  }

  @override
  bool shouldRepaint(covariant _OpenBookPainter old) => old.color != color || old.shadeRight != shadeRight || old.backdrop != backdrop;
}

// ==========================================
// 🌟 إطار الصفحة الذهبي المرسوم (ألوان الذهب نفسها المستخدمة في بطاقات الأجزاء)
// ==========================================
const List<Color> _kGoldRing = [Color(0xFFFFE08A), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFF4D77B), Color(0xFFD4AF37)];

// ألوان لوحة الشريط العلوي وترويسة السورة لكل ثيم: [أعلى، أسفل]
List<Color> _surahPlaqueColorsFor(String theme) {
  switch (theme) {
    case 'dark':
      return const [Color(0xFF2E2E2E), Color(0xFF1A1A1A)];
    case 'green':
      return const [Color(0xFF1F4D2C), Color(0xFF123019)];
    case 'colorful':
      return const [Color(0xFF1E293B), Color(0xFF0F172A)];
    default:
      return const [Color(0xFFFFFDF8), Color(0xFFF1E6CC)];
  }
}

// ألوان خلفية لوحة الصفحة لكل ثيم: [أعلى، أسفل]
List<Color> _pagePanelColorsFor(String theme) {
  switch (theme) {
    case 'dark':
      return const [Color(0xFF1C1C1C), Color(0xFF151515)];
    case 'green':
      return const [Color(0xFF173A22), Color(0xFF0F2A18)];
    case 'colorful':
      return const [Color(0xFF172033), Color(0xFF0F172A)];
    default:
      return const [Color(0xFFFFFDF7), Color(0xFFF6EDD9)];
  }
}

class _PageFramePainter extends CustomPainter {
  final String theme;
  final bool bookOnRight; // الكتاب يشغل أحد الركنين السفليين، فلا نرسم زخرفة هناك
  const _PageFramePainter({required this.theme, required this.bookOnRight});

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final bool darkish = theme != 'classic';
    final List<Color> panel = _pagePanelColorsFor(theme);

    // لوحة الصفحة
    final RRect outer = RRect.fromRectAndRadius(rect.deflate(1.4), const Radius.circular(14));
    canvas.drawRRect(
      outer,
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: panel).createShader(rect),
    );

    // الحلقة الذهبية الخارجية
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _kGoldRing).createShader(rect),
    );

    // الخط الداخلي الرفيع
    final RRect inner = RRect.fromRectAndRadius(rect.deflate(4.4), const Radius.circular(7));
    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = const Color(0xFFD4AF37).withValues(alpha: darkish ? 0.85 : 0.7),
    );

    // معينات ذهبية في الأركان (منتصف قوس الخط الداخلي)
    final double d = 4.4 + 7 * (1 - 0.7071);
    final List<Offset> corners = [
      Offset(d, d),
      Offset(size.width - d, d),
      if (bookOnRight) Offset(d, size.height - d) else Offset(size.width - d, size.height - d),
    ];
    for (final Offset c in corners) {
      final Path diamond = Path()
        ..moveTo(c.dx, c.dy - 4)
        ..lineTo(c.dx + 4, c.dy)
        ..lineTo(c.dx, c.dy + 4)
        ..lineTo(c.dx - 4, c.dy)
        ..close();
      canvas.drawPath(diamond, Paint()..color = const Color(0xFFD4AF37));
      canvas.drawPath(
        diamond,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = const Color(0xFF8B6508),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PageFramePainter old) => old.theme != theme || old.bookOnRight != bookOnRight;
}