import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ===========================================================================
// ألوان وثيمات شاشات القرآن
// ===========================================================================

class QPalette {
  final Color bg;
  final Color overlay;
  final Color pattern;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const QPalette({
    required this.bg,
    required this.overlay,
    required this.pattern,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  static QPalette of(String theme) {
    switch (theme) {
      case 'dark':
        return const QPalette(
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
        return const QPalette(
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
        return const QPalette(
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
        return const QPalette(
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

const Color qOnGold = Color(0xFF3E2A12);
const List<Color> qGoldGradient = [
  Color(0xFFFFF3C4),
  Color(0xFFD4AF37),
  Color(0xFF8B6508),
];

BoxDecoration qCardDecoration(QPalette p, {double radius = 20}) {
  return BoxDecoration(
    gradient: LinearGradient(
      colors: [p.tileA, p.tileB],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.10),
        offset: const Offset(0, 4),
        blurRadius: 10,
      ),
    ],
  );
}

Future<String> qLoadTheme() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('app_theme') ?? 'classic';
}

// ===========================================================================
// النصوص وبيانات السور
// ===========================================================================

// أنواع السور (true = مكية) وعدد آياتها، بترتيب المصحف
const List<bool> kSurahMeccan = [true, false, false, false, false, true, true, false, false, true, true, true, false, true, true, true, true, true, true, true, true, false, true, false, true, true, true, true, true, true, true, true, false, true, true, true, true, true, true, true, true, true, true, true, true, true, false, false, false, true, true, true, true, true, false, true, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true, true, true, true, false, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, false, false, true, true, true, true, true, true, true, true, true, true, false, true, true, true, true];
const List<int> kSurahAyahTotals = [7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128, 111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73, 54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60, 49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, 44, 28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, 26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3, 6, 3, 5, 4, 5, 6];


const Map<String, Map<String, String>> qTexts = {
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

Map<String, String> qTr(String lang) => qTexts[lang] ?? qTexts['en']!;


String qDigits(int n, String lang) {
  final String s = n.toString();
  if (lang != 'ar') return s;
  const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return s.split('').map((String ch) => ar[int.parse(ch)]).join();
}

// ===========================================================================
// أدوات المرجعيات
// ===========================================================================

// مصحف المدينة الشائع يتكون من 604 صفحات.
const int quranTotalPages = 604;

List<int> parseValidBookmarkPages(List<String> values) {
  final pages = <int>{};
  for (final value in values) {
    final page = int.tryParse(value.trim());
    if (page != null && page >= 1 && page <= quranTotalPages) {
      pages.add(page);
    }
  }
  final result = pages.toList()..sort();
  return result;
}
