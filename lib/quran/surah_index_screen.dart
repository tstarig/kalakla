import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_localizations.dart';
import '../core/db_helper.dart';
import 'quran_screen.dart';
import 'quran_theme.dart';
import 'quran_widgets.dart';

// ===========================================================================
// شاشة فهرس السور والمرجعيات
// ===========================================================================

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
    final String theme = await qLoadTheme();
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

  Widget _buildTabs(QPalette p, String surahsText, String bookmarksText) {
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
                Icon(icon, size: 20, color: selected ? qOnGold : p.gold),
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
                      color: selected ? qOnGold : p.text,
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

  Widget _buildHeader(QPalette p, String lang, String surahsText, String bookmarksText) {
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
          qOrnamentDivider(p),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String currentLocale = Localizations.localeOf(context).languageCode;
    final Map<String, String> t = qTr(currentLocale);
    final QPalette p = QPalette.of(_theme);

    return Directionality(
      textDirection: currentLocale == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        body: Stack(
          children: [
            Positioned.fill(child: qBackground(p)),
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

// ===========================================================================
// محتوى قائمة السور
// ===========================================================================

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

// ===========================================================================
// شاشة المرجعيات
// ===========================================================================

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
    final String theme = await qLoadTheme();
    if (mounted) setState(() => _theme = theme);
  }

  Future<List<int>> _getBookmarksList() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> bookmarksStr = prefs.getStringList('saved_bookmarks_list') ?? [];
    List<int> bookmarks = parseValidBookmarkPages(bookmarksStr);
    bookmarks.sort();
    return bookmarks;
  }

  Future<void> _removeBookmark(int pageNum) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> bookmarksStr = prefs.getStringList('saved_bookmarks_list') ?? [];
    List<int> bookmarks = parseValidBookmarkPages(bookmarksStr);

    bookmarks.remove(pageNum);
    List<String> updatedStr = bookmarks.map((e) => e.toString()).toList();
    await prefs.setStringList('saved_bookmarks_list', updatedStr);

    setState(() {});
  }

  Widget _buildEmptyState(QPalette p, Map<String, String> t) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            qMedallion(p, icon: Icons.bookmark_border_rounded, size: 84),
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

  Widget _buildBookmarkCard(QPalette p, int savedPage, String lang, Map<String, String> t) {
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
            decoration: qCardDecoration(p),
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            child: Row(
              children: [
                qMedallion(p, icon: Icons.bookmark_rounded, size: 50),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t['bm_title']!.replaceAll('{p}', qDigits(savedPage, lang)),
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
    final Map<String, String> t = qTr(currentLocale);
    final QPalette p = QPalette.of(_theme);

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
