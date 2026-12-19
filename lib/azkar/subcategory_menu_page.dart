import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../core/app_localizations.dart';
import '../core/db_helper.dart';
import '../core/translation_helper.dart';
import 'azkar_common.dart';
import 'azkar_details_page.dart';

// قائمة الأقسام الفرعية داخل قسم من الأذكار

// ==========================================
// 2. صفحة القائمة الفرعية (SubCategoryMenuPage)
// ==========================================
class SubCategoryMenuPage extends StatefulWidget {
  final String mainTitle;
  final List<String> subCategories;

  const SubCategoryMenuPage({
    super.key,
    required this.mainTitle,
    required this.subCategories,
  });

  @override
  State<SubCategoryMenuPage> createState() => _SubCategoryMenuPageState();
}

class _SubCategoryMenuPageState extends State<SubCategoryMenuPage> {
  String _currentTheme = 'classic';

  @override
  void initState() {
    super.initState();
    _loadThemeSettings();
  }

  Future<void> _loadThemeSettings() async {
    final String theme = await azkarLoadTheme();
    if (mounted) setState(() => _currentTheme = theme);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final AzkarPalette p = AzkarPalette.of(_currentTheme);

    String translatedMainTitle = localizations != null
        ? localizations.translateCategory(widget.mainTitle)
        : widget.mainTitle;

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
                  azkarHeader(context, p, title: translatedMainTitle, titleSize: 26),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 4),
                    child: azkarOrnamentDivider(p),
                  ),
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
                      itemCount: widget.subCategories.length,
                      itemBuilder: (context, index) {
                        String subCatTitle = widget.subCategories[index];

                        // 🌟 بودجت فرعي يحمّل الترجمة مرة واحدة فقط بـ initState ويحافظ عليها بالحالة
                        return _SubCategoryTile(
                          subCatTitle: subCatTitle,
                          languageCode: lang,
                          palette: p,
                          number: azkarDigits(index + 1, lang),
                          onTap: () async {
                            final list = await QuranDbHelper.getAzkarBySubCategory(widget.mainTitle, subCatTitle);
                            if (context.mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AzkarDetailsPage(
                                    title: subCatTitle,
                                    azkarList: list,
                                  ),
                                ),
                              );
                            }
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

// 🌟 بطاقة القائمة الفرعية مع ترجمة تُحمّل مرة واحدة فقط
class _SubCategoryTile extends StatefulWidget {
  final String subCatTitle;
  final String languageCode;
  final AzkarPalette palette;
  final String number;
  final VoidCallback onTap;

  const _SubCategoryTile({
    required this.subCatTitle,
    required this.languageCode,
    required this.palette,
    required this.number,
    required this.onTap,
  });

  @override
  State<_SubCategoryTile> createState() => _SubCategoryTileState();
}

class _SubCategoryTileState extends State<_SubCategoryTile> with AutomaticKeepAliveClientMixin {
  late String _displayTitle;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _displayTitle = widget.subCatTitle;
    _loadTranslation();
  }

  Future<void> _loadTranslation() async {
    if (widget.languageCode == 'ar') return;
    final String translated = await TranslationHelper.translateText(widget.subCatTitle, widget.languageCode);
    if (mounted) {
      setState(() { _displayTitle = translated; });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return azkarListRow(
      context,
      widget.palette,
      leading: azkarMedallion(widget.palette, label: widget.number, size: 46),
      title: _displayTitle,
      onTap: widget.onTap,
    );
  }
}
