import 'package:flutter/material.dart';
import '../../core/db_helper.dart';
import '../theme/quran_palette.dart';
import '../theme/quran_texts.dart';
import '../widgets/quran_decor.dart';
import '../quran_screen.dart';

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
    final String theme = await qLoadTheme();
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

  Widget _buildSurahCard(QPalette p, int surahNum, int pageNum, String lang) {
    final Map<String, String> t = qTr(lang);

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
    final bool meccan = known ? kSurahMeccan[surahNum - 1] : true;
    final int ayahCount = known ? kSurahAyahTotals[surahNum - 1] : 0;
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
            decoration: qCardDecoration(p),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Row(
              children: [
                qMedallion(p, label: qDigits(surahNum, lang), size: 54, fontSize: surahNum >= 100 ? 15 : 18),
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
                              "${qDigits(ayahCount, lang)} ${t['ayahs']}",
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
                        qDigits(pageNum, lang),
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
    final QPalette p = QPalette.of(_theme);

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _surahsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: p.gold));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              qTr(currentLocale)['empty_db']!,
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
