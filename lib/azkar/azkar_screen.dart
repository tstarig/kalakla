import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../core/app_localizations.dart';
import '../core/db_helper.dart';
import 'azkar_common.dart';
import 'azkar_details_page.dart';
import 'subcategory_menu_page.dart';

export 'azkar_details_page.dart';
export 'subcategory_menu_page.dart';
export 'zekr_counter_item.dart';

// شاشة الأذكار الرئيسية (الأقسام + البحث). تعيد تصدير بقية صفحات الأذكار حتى تبقى الاستيرادات القديمة تعمل.

const Map<String, Map<String, String>> _aTexts = {
  'ar': {'search': 'ابحث في الأذكار...', 'empty': 'لا توجد نتائج مطابقة', 'items': 'ذكر'},
  'en': {'search': 'Search azkar...', 'empty': 'No matching results', 'items': 'items'},
  'fr': {'search': 'Rechercher...', 'empty': 'Aucun résultat', 'items': 'éléments'},
  'hi': {'search': 'खोजें...', 'empty': 'कोई परिणाम नहीं', 'items': 'आइटम'},
};

// ==========================================
// 1. شاشة الأذكار الرئيسية (AzkarScreen)
// ==========================================
class AzkarScreen extends StatefulWidget {
  const AzkarScreen({super.key});

  @override
  State<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends State<AzkarScreen> {
  String _currentTheme = 'classic';
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  String? _futureLang;
  Future<List<String>>? _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _loadThemeSettings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadThemeSettings() async {
    final String theme = await azkarLoadTheme();
    if (mounted) setState(() => _currentTheme = theme);
  }

  Future<void> _openCategory(BuildContext context, String mainCategory, String translatedCategory) async {
    List<String> subCategories = await QuranDbHelper.getSubCategories(mainCategory);
    if (!context.mounted) return;

    if (subCategories.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SubCategoryMenuPage(
            mainTitle: mainCategory,
            subCategories: subCategories,
          ),
        ),
      );
    } else {
      final list = await QuranDbHelper.getAzkarByCategory(mainCategory);
      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AzkarDetailsPage(
            title: translatedCategory,
            azkarList: list,
          ),
        ),
      );
    }
  }

  Widget _buildSearchField(AzkarPalette p, String hint) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [p.tileA, p.tileB]),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _query = v.trim()),
          style: TextStyle(fontFamily: kAzkarUiFont, color: p.text, fontSize: 14),
          cursorColor: p.gold,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontFamily: kAzkarUiFont, color: p.muted, fontSize: 13),
            prefixIcon: Icon(Icons.search_rounded, color: p.gold),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
              icon: Icon(Icons.close_rounded, color: p.muted, size: 20),
              onPressed: () {
                _searchController.clear();
                setState(() => _query = '');
              },
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final AzkarPalette p = AzkarPalette.of(_currentTheme);
    final Map<String, String> t = _aTexts[lang] ?? _aTexts['ar']!;

    // نعيد جلب الأقسام فقط عند تغيّر اللغة، لا مع كل إعادة بناء
    if (_futureLang != lang || _categoriesFuture == null) {
      _futureLang = lang;
      _categoriesFuture = QuranDbHelper.getAzkarCategories();
    }

    return Directionality(
      textDirection: lang == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        body: Stack(
          children: [
            Positioned.fill(child: azkarBackground(p)),
            SafeArea(
              child: Column(
                children: [
                  azkarHeader(context, p, title: localizations?.translate('azkar_title') ?? "الأذكار"),
                  _buildSearchField(p, t['search']!),
                  Expanded(
                    child: FutureBuilder<List<String>>(
                      key: ValueKey(lang),
                      future: _categoriesFuture,
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Center(child: CircularProgressIndicator(color: p.gold));
                        }

                        final List<MapEntry<String, String>> entries = snapshot.data!
                            .map((c) => MapEntry(c, localizations != null ? localizations.translateCategory(c) : c))
                            .where((e) => _query.isEmpty || e.value.toLowerCase().contains(_query.toLowerCase()) || e.key.contains(_query))
                            .toList();

                        if (entries.isEmpty) {
                          return Center(
                            child: Text(t['empty']!, style: TextStyle(fontFamily: kAzkarUiFont, color: p.muted, fontSize: 14)),
                          );
                        }

                        return ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(16, 6, 16, MediaQuery.of(context).padding.bottom + 30),
                          itemCount: entries.length,
                          itemBuilder: (context, i) {
                            final String mainCategory = entries[i].key;
                            final String translatedCategory = entries[i].value;
                            return azkarListRow(
                              context,
                              p,
                              leading: azkarMedallion(p, icon: azkarCategoryIcon(mainCategory), size: 50),
                              title: translatedCategory,
                              onTap: () => _openCategory(context, mainCategory, translatedCategory),
                            );
                          },
                        );
                      },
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
