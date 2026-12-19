import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/quran_palette.dart';
import '../theme/quran_texts.dart';
import '../utils/bookmark_utils.dart';
import '../widgets/quran_decor.dart';
import '../quran_screen.dart';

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
// ==========================================
// 4. شاشة عرض صفحة المصحف (QuranPageScreen)
// ==========================================
