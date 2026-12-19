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
import 'widgets/quran_page_body.dart';
import 'widgets/quran_painters.dart';
import 'utils/bookmark_utils.dart';
export 'screens/surah_index_screen.dart';
export 'screens/surah_list_content.dart';
export 'screens/bookmarks_screen.dart';

part 'parts/quran_page_dialogs.dart';
part 'parts/quran_page_settings.dart';
part 'parts/quran_page_hizb.dart';
part 'parts/quran_page_verses.dart';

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
    _currentPage = (widget.startPage >= 1 && widget.startPage <= quranTotalPages)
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
    if (pageNum < 1 || pageNum > quranTotalPages) return;
    if (!_pageController.hasClients) return;
    _pageController.jumpToPage(pageNum - 1);
  }

  Future<void> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    List<String> stringList = prefs.getStringList('saved_bookmarks_list') ?? [];
    setState(() {
      _savedBookmarks = parseValidBookmarkPages(stringList);
      _isCurrentPageBookmarked = _savedBookmarks.contains(_currentPage);
    });
  }

  Future<void> _toggleBookmark(int pageNum) async {
    if (pageNum < 1 || pageNum > quranTotalPages) return;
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
                      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: kGoldRing),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14.5),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: surahPlaqueColorsFor(_currentTheme), // نفس لوحة ترويسة السورة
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

  // مقاسات وموضع كتاب رقم الصفحة (عدّلها لتناسب الإطار)
  static const double _pageBookBottom = 12;
  static const double _pageBookSideGap = 14;
  static const double _pageBookWidth = 66;
  static const double _pageBookHeight = 44;
  // اجعلها false للعودة لصورة الإطار القديمة (29.png) وترويسة السورة القديمة (30.png)
  static const bool _usePaintedPageFrame = true;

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

  // true = يُوسَّط السطر الأخير في كل صفحة (حتى في منتصف السورة)، false = في نهاية السورة فقط
  static const bool _centerLastLineOfEveryPage = true;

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

  final Map<int, HizbPageInfo> _hizbPageCache = {};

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

  // يظهر الشريط أو يختفي (يمكن ربطه بإعداد لاحقاً)
  static const bool _showHizbBar = true;

  // قوالب النصوص (kind: 0 بداية الحزب، 1 ربع الحزب، 2 نصف الحزب، 3 ثلاثة أرباع الحزب)
  static const Map<String, List<String>> _hizbKindTemplates = {
    'ar': ['الحزب {n}', 'ربع الحزب {n}', 'نصف الحزب {n}', 'ثلاثة أرباع الحزب {n}'],
    'en': ['Hizb {n}', '¼ Hizb {n}', '½ Hizb {n}', '¾ Hizb {n}'],
    'fr': ['Hizb {n}', '¼ du Hizb {n}', '½ du Hizb {n}', '¾ du Hizb {n}'],
    'hi': ['हिज़्ब {n}', 'हिज़्ब {n} का चौथाई', 'हिज़्ब {n} का आधा', 'हिज़्ब {n} के तीन चौथाई'],
  };

}

// ==========================================
// جسم صفحة المصحف: تمرير داخلي ذكي لا يعطّل تمرير الصفحات
// ==========================================
