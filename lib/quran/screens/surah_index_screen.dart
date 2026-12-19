import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/app_localizations.dart';
import '../theme/quran_palette.dart';
import '../theme/quran_texts.dart';
import '../widgets/quran_decor.dart';
import 'bookmarks_screen.dart';
import 'surah_list_content.dart';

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

// ==========================================
// 2. محتوى قائمة السور (SurahListContent)
// ==========================================
