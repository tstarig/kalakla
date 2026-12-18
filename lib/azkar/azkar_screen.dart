import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:screenshot/screenshot.dart';
import '../core/app_localizations.dart';
import '../core/db_helper.dart';
import '../core/translation_helper.dart';

import '../main.dart';

// ==========================================
// 🌟 أدوات التصميم المشتركة (نفس لغة المصحف والسبحة والمواقيت)
// ==========================================
class _APalette {
  final Color bg;
  final Color overlay;
  final Color pattern;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const _APalette({
    required this.bg,
    required this.overlay,
    required this.pattern,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  static _APalette of(String theme) {
    switch (theme) {
      case 'dark':
        return const _APalette(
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
        return const _APalette(
          bg: Color(0xFFC8E6C9),
          overlay: Color(0xE6A5D6A7),
          pattern: Color(0x1A1B5E20),
          gold: Color(0xFF9A7B16),
          tileA: Color(0xFFFFFFFF),
          tileB: Color(0xFFD7EDD8),
          text: Color(0xFF1B3A1F),
          muted: Color(0xFF4E6B52),
        );
      case 'colorful':
        return const _APalette(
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
        return const _APalette(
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

const Color _aOnGold = Color(0xFF3E2A12);
const List<Color> _aGoldGradient = [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)];
const List<Color> _aGoldRing = [Color(0xFFFFE08A), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFF4D77B), Color(0xFFD4AF37)];
const String _aUiFont = 'KSARegularBold';

// زخرفة هندسية (نجوم ثمانية) باهتة خلف المحتوى
class _AStarPainter extends CustomPainter {
  final Color color;
  const _AStarPainter(this.color);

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
  bool shouldRepaint(covariant _AStarPainter oldDelegate) => oldDelegate.color != color;
}

bool _aIsRtl(BuildContext context) => Directionality.of(context) == ui.TextDirection.rtl;

Widget _aBackground(_APalette p) {
  return Stack(
    children: [
      Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
      Positioned.fill(child: Container(color: p.overlay)),
      Positioned.fill(
        child: IgnorePointer(
          child: RepaintBoundary(child: CustomPaint(painter: _AStarPainter(p.pattern))),
        ),
      ),
    ],
  );
}

Widget _aOrnamentDivider(_APalette p) {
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

// زر دائري بحلقة ذهبية
Widget _aRoundButton(_APalette p, IconData icon, VoidCallback onTap, {double size = 44, double iconSize = 20}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Ink(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [p.tileA, p.tileB]),
          border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.3),
        ),
        child: Icon(icon, size: iconSize, color: p.gold),
      ),
    ),
  );
}

// ميدالية ذهبية بأيقونة أو رقم
Widget _aMedallion(_APalette p, {IconData? icon, String? label, double size = 48, bool filled = false}) {
  return SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: _aGoldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
        ),
        Container(
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? null : p.tileA,
            gradient: filled
                ? const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)], begin: Alignment.topLeft, end: Alignment.bottomRight)
                : null,
          ),
        ),
        if (icon != null)
          Icon(icon, size: size * 0.46, color: filled ? _aOnGold : p.gold)
        else
          Text(
            label ?? '',
            style: TextStyle(fontFamily: _aUiFont, fontSize: size * 0.36, fontWeight: FontWeight.bold, height: 1.0, color: filled ? _aOnGold : p.gold),
          ),
      ],
    ),
  );
}

Widget _aGoldButton(String label, VoidCallback onTap, {bool expand = false}) {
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
          child: Text(label, style: const TextStyle(fontFamily: _aUiFont, fontSize: 15, fontWeight: FontWeight.bold, color: _aOnGold)),
        ),
      ),
    ),
  );
  return expand ? SizedBox(width: double.infinity, child: btn) : btn;
}

// حاوية بإطار ذهبي متدرج: تُستخدم للنوافذ والبطاقات المميزة
Widget _aGoldFramed({required _APalette p, required Widget child, double radius = 24, EdgeInsets padding = const EdgeInsets.all(16)}) {
  return Container(
    padding: const EdgeInsets.all(2.5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _aGoldRing),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), offset: const Offset(0, 6), blurRadius: 12)],
    ),
    child: Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius - 2.5),
        gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
      ),
      child: child,
    ),
  );
}

// الشريط العلوي: رجوع + عنوان ذهبي + عنصر اختياري (قائمة...)
Widget _aHeader(BuildContext context, _APalette p, {required String title, double titleSize = 30, Widget? trailing}) {
  final bool rtl = _aIsRtl(context);
  return Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
    child: Row(
      children: [
        _aRoundButton(p, rtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded, () => Navigator.maybePop(context)),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ).createShader(bounds),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Zakhrfa',
                      fontSize: titleSize,
                      color: Colors.white,
                      shadows: const [Shadow(color: Color(0x55000000), offset: Offset(0, 2), blurRadius: 3)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        trailing ?? const SizedBox(width: 44),
      ],
    ),
  );
}

// أيقونة مناسبة لكل قسم بحسب كلمات في اسمه (العربية كما في قاعدة البيانات)
IconData _aCategoryIcon(String name) {
  bool has(List<String> keys) => keys.any(name.contains);
  if (has(['الصباح', 'المساء'])) return Icons.wb_twilight_rounded;
  if (has(['النوم', 'المنام', 'الأحلام', 'الرؤيا'])) return Icons.bedtime_rounded;
  if (has(['الاستيقاظ', 'الاستيقاظ'])) return Icons.wb_sunny_rounded;
  if (has(['الوضوء'])) return Icons.water_drop_rounded;
  if (has(['المسجد', 'الأذان', 'الاذان'])) return Icons.mosque_rounded;
  if (has(['الصلاة', 'الركوع', 'السجود', 'التشهد', 'القنوت', 'الاستفتاح'])) return Icons.self_improvement_rounded;
  if (has(['الطعام', 'الأكل', 'الشراب', 'الصيام', 'الإفطار', 'الافطار'])) return Icons.restaurant_rounded;
  if (has(['السفر', 'الركوب'])) return Icons.flight_takeoff_rounded;
  if (has(['المنزل', 'البيت'])) return Icons.home_rounded;
  if (has(['الخلاء'])) return Icons.wc_rounded;
  if (has(['اللباس', 'الثوب'])) return Icons.checkroom_rounded;
  if (has(['الهم', 'الكرب', 'الحزن', 'الغم'])) return Icons.favorite_rounded;
  if (has(['المريض', 'المرض', 'الرقية', 'الألم', 'الوجع'])) return Icons.healing_rounded;
  if (has(['الاستخارة'])) return Icons.explore_rounded;
  if (has(['الحج', 'العمرة', 'الطواف', 'عرفة'])) return Icons.location_on_rounded;
  if (has(['الاستغفار', 'التوبة'])) return Icons.volunteer_activism_rounded;
  if (has(['ختم', 'القرآن', 'قرآن'])) return Icons.menu_book_rounded;
  if (has(['الريح', 'المطر', 'الرعد', 'الاستسقاء'])) return Icons.thunderstorm_rounded;
  if (has(['الميت', 'الجنازة', 'القبر', 'التعزية'])) return Icons.spa_rounded;
  if (has(['المولود', 'الأطفال', 'الزواج'])) return Icons.child_care_rounded;
  if (has(['الدعاء', 'دعاء'])) return Icons.front_hand_rounded;
  return Icons.auto_stories_rounded;
}

const Map<String, Map<String, String>> _aTexts = {
  'ar': {'search': 'ابحث في الأذكار...', 'empty': 'لا توجد نتائج مطابقة', 'items': 'ذكر'},
  'en': {'search': 'Search azkar...', 'empty': 'No matching results', 'items': 'items'},
  'fr': {'search': 'Rechercher...', 'empty': 'Aucun résultat', 'items': 'éléments'},
  'hi': {'search': 'खोजें...', 'empty': 'कोई परिणाम नहीं', 'items': 'आइटम'},
};

String _aDigits(int n, String lang) {
  final String s = n.toString();
  if (lang != 'ar') return s;
  const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return s.split('').map((String ch) => ar[int.parse(ch)]).join();
}

// صف قائمة بتصميم الفهرس: ميدالية + عنوان + سهم
Widget _aListRow(BuildContext context, _APalette p, {required Widget leading, required String title, required VoidCallback onTap}) {
  final bool rtl = _aIsRtl(context);
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), offset: const Offset(0, 3), blurRadius: 8)],
          ),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: _aUiFont, fontSize: 16, fontWeight: FontWeight.bold, color: p.text, height: 1.4),
                ),
              ),
              const SizedBox(width: 8),
              Icon(rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: p.gold, size: 26),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<String> _aLoadTheme() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('app_theme') ?? 'classic';
}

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
    final String theme = await _aLoadTheme();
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

  Widget _buildSearchField(_APalette p, String hint) {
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
          style: TextStyle(fontFamily: _aUiFont, color: p.text, fontSize: 14),
          cursorColor: p.gold,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontFamily: _aUiFont, color: p.muted, fontSize: 13),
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
    final _APalette p = _APalette.of(_currentTheme);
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
            Positioned.fill(child: _aBackground(p)),
            SafeArea(
              child: Column(
                children: [
                  _aHeader(context, p, title: localizations?.translate('azkar_title') ?? "الأذكار"),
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
                            child: Text(t['empty']!, style: TextStyle(fontFamily: _aUiFont, color: p.muted, fontSize: 14)),
                          );
                        }

                        return ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(16, 6, 16, MediaQuery.of(context).padding.bottom + 30),
                          itemCount: entries.length,
                          itemBuilder: (context, i) {
                            final String mainCategory = entries[i].key;
                            final String translatedCategory = entries[i].value;
                            return _aListRow(
                              context,
                              p,
                              leading: _aMedallion(p, icon: _aCategoryIcon(mainCategory), size: 50),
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
    final String theme = await _aLoadTheme();
    if (mounted) setState(() => _currentTheme = theme);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final _APalette p = _APalette.of(_currentTheme);

    String translatedMainTitle = localizations != null
        ? localizations.translateCategory(widget.mainTitle)
        : widget.mainTitle;

    return Directionality(
      textDirection: lang == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        body: Stack(
          children: [
            Positioned.fill(child: _aBackground(p)),
            SafeArea(
              child: Column(
                children: [
                  _aHeader(context, p, title: translatedMainTitle, titleSize: 26),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 4),
                    child: _aOrnamentDivider(p),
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
                          number: _aDigits(index + 1, lang),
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
  final _APalette palette;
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
    return _aListRow(
      context,
      widget.palette,
      leading: _aMedallion(widget.palette, label: widget.number, size: 46),
      title: _displayTitle,
      onTap: widget.onTap,
    );
  }
}

// ==========================================
// 3. صفحة تفاصيل الأذكار (AzkarDetailsPage)
// ==========================================
class AzkarDetailsPage extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> azkarList;

  const AzkarDetailsPage({super.key, required this.title, required this.azkarList});

  @override
  State<AzkarDetailsPage> createState() => _AzkarDetailsPageState();
}

class _AzkarDetailsPageState extends State<AzkarDetailsPage> {
  double _fontSize = 22.0;
  String _fontFamily = 'ScheherazadeBold';
  String _selectedFontWeight = 'Normal';

  bool _showSettings = false;
  bool _isFullScreen = false;
  String _translatedTitle = "";

  bool _isHorizontalZekrList = false;
  late PageController _zekrPageController;
  late ScrollController _verticalListController;
  int _currentIndex = 0;
  double _verticalScrollProgress = 0.0;
  bool _hasTriggeredCompletion = false;

  String _currentTheme = 'classic';

  static const String _uiFont = _aUiFont;

  Future<void> _changeAppTheme(String newTheme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme', newTheme);

    await _loadThemeSettings(); // تحديث الألوان في الشاشة الحالية فوراً

    if (mounted) {
      NourAlHudaApp.setTheme(context, newTheme);
    }
  }

  final List<String> availableFonts = [
    'ScheherazadeBold',
    'Zakhrfa',
    'MeQuran',
    'HafsUthmanic',
    'KSARegularBold',
  ];

  final List<String> availableWeights = [
    'Normal',
    'Bold',
    'blackBold',
  ];

  @override
  void initState() {
    super.initState();
    _zekrPageController = PageController();
    _verticalListController = ScrollController();
    _verticalListController.addListener(_handleVerticalScroll);

    _loadThemeSettings();
    _loadPermanentSettings();
    _loadTitleTranslation();
    _loadZekrListPreference();
  }

  @override
  void dispose() {
    _zekrPageController.dispose();
    _verticalListController.removeListener(_handleVerticalScroll);
    _verticalListController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _handleVerticalScroll() {
    if (!_verticalListController.hasClients) return;
    final position = _verticalListController.position;

    if (position.maxScrollExtent <= 0) {
      if (_verticalScrollProgress != 0.0) {
        setState(() { _verticalScrollProgress = 0.0; });
      }
      return;
    }

    final progress = (position.pixels / position.maxScrollExtent).clamp(0.0, 1.0);
    if (mounted) {
      setState(() { _verticalScrollProgress = progress; });
    }

    if (position.pixels >= position.maxScrollExtent - 20) {
      _showCompletionRewardDialog();
    }
  }

  int get _completedAzkar {
    if (widget.azkarList.isEmpty) return 0;
    final total = widget.azkarList.length;
    final completed = (_verticalScrollProgress * total).round();
    return completed.clamp(0, total);
  }

  int get _remainingAzkar {
    if (widget.azkarList.isEmpty) return 0;
    final total = widget.azkarList.length;
    return (total - _completedAzkar).clamp(0, total);
  }

  // شارة التقدّم في القائمة العمودية: المنجز | المتبقي
  Widget _buildVerticalProgressInfo(_APalette p) {
    if (_isHorizontalZekrList || widget.azkarList.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentLocale = Localizations.localeOf(context).languageCode;
    const progressDict = {
      'ar': {'completed': 'المنجز', 'remaining': 'المتبقي'},
      'en': {'completed': 'Completed', 'remaining': 'Remaining'},
      'fr': {'completed': 'Terminé', 'remaining': 'Restant'},
      'hi': {'completed': 'पूरा हुआ', 'remaining': 'शेष'},
    };
    final t = progressDict[currentLocale] ?? progressDict['ar']!;

    return Positioned(
      left: 12,
      bottom: 40,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(colors: _aGoldRing, begin: Alignment.topLeft, end: Alignment.bottomRight),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: p.tileA.withValues(alpha: 0.96),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_rounded, size: 16, color: p.gold),
                const SizedBox(width: 6),
                Text(
                  '${t['completed']}: ${_aDigits(_completedAzkar, currentLocale)} | ${t['remaining']}: ${_aDigits(_remainingAzkar, currentLocale)}',
                  style: TextStyle(color: p.text, fontSize: 11.5, fontWeight: FontWeight.bold, fontFamily: _uiFont),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCompletionRewardDialog() {
    if (_hasTriggeredCompletion) return;
    if (!mounted) return;
    _hasTriggeredCompletion = true;

    HapticFeedback.heavyImpact();
    final lang = Localizations.localeOf(context).languageCode;
    final _APalette p = _APalette.of(_currentTheme);
    const completionTexts = {
      'ar': {
        'title': 'مبارك إتمام الورد! 🌟',
        'content': 'تقبل الله طاعتك وأسعد قلبك بذكره. لقد أتممت قراءة الأذكار كاملة بخشوع وبصيرة.',
        'action': 'الحمد لله',
      },
      'en': {
        'title': 'Blessed Completion! 🌟',
        'content': 'May Allah accept your obedience and gladden your heart with His remembrance.',
        'action': 'Alhamdulillah',
      },
      'fr': {
        'title': 'Complétion bénie ! 🌟',
        'content': 'Qu\'Allah accepte votre obéissance et réjouisse votre cœur.',
        'action': 'Louange à Allah',
      },
      'hi': {
        'title': 'धन्य समाप्ति! 🌟',
        'content': 'अल्लाह आपकी इबादत कबूल करे।',
        'action': 'अल्हम्दुलिल्लाह',
      },
    };
    final t = completionTexts[lang] ?? completionTexts['ar']!;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: _aGoldFramed(
            p: p,
            radius: 28,
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _aMedallion(p, icon: Icons.workspace_premium, size: 66),
                const SizedBox(height: 14),
                Text(
                  t['title']!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.gold, fontFamily: _uiFont, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 10),
                _aOrnamentDivider(p),
                const SizedBox(height: 12),
                Text(
                  t['content']!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: p.text, fontFamily: _uiFont, height: 1.8),
                ),
                const SizedBox(height: 18),
                _aGoldButton(t['action']!, () => Navigator.pop(dialogContext)),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _loadZekrListPreference() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _isHorizontalZekrList = prefs.getBool('zekr_list_horizontal_scroll') ?? false;
    });
  }

  Future<void> _toggleZekrListDirection() async {
    final prefs = await SharedPreferences.getInstance();
    final bool newDirection = !_isHorizontalZekrList;
    if (newDirection) {
      _zekrPageController.dispose();
      _zekrPageController = PageController();
    }
    if (!mounted) return;
    setState(() {
      _isHorizontalZekrList = newDirection;
      _currentIndex = 0;
      _verticalScrollProgress = 0.0;
      _hasTriggeredCompletion = false;
    });
    if (!newDirection && _verticalListController.hasClients) {
      _verticalListController.jumpTo(0);
    }
    await prefs.setBool('zekr_list_horizontal_scroll', _isHorizontalZekrList);
    HapticFeedback.selectionClick();
  }

  Future<void> _loadThemeSettings() async {
    final String theme = await _aLoadTheme();
    if (!mounted) return;
    setState(() {
      _currentTheme = theme;
    });
  }

  Future<void> _loadTitleTranslation() async {
    final prefs = await SharedPreferences.getInstance();
    String lang = prefs.getString('selected_language') ?? 'ar';
    if (lang == 'ar') {
      if (!mounted) return;
      setState(() { _translatedTitle = widget.title; });
    } else {
      String translated = await TranslationHelper.translateText(widget.title, lang);
      if (!mounted) return;
      setState(() { _translatedTitle = translated; });
    }
  }

  Future<void> _loadPermanentSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _fontSize = prefs.getDouble('permanent_azkar_font_size') ?? 22.0;
      String? savedFont = prefs.getString('permanent_azkar_font');
      if (savedFont != null && availableFonts.contains(savedFont)) {
        _fontFamily = savedFont;
      }
      _selectedFontWeight = prefs.getString('permanent_azkar_weight') ?? 'Normal';
    });
  }

  Future<void> _savePermanentSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('permanent_azkar_font_size', _fontSize);
    await prefs.setString('permanent_azkar_font', _fontFamily);
    await prefs.setString('permanent_azkar_weight', _selectedFontWeight);
  }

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

  FontWeight _getTextWeight() {
    switch (_selectedFontWeight) {
      case 'Bold': return FontWeight.bold;
      case 'blackBold': return FontWeight.w900;
      default: return FontWeight.normal;
    }
  }

  // القائمة المتفرعة (الثلاث نقاط) بنفس العناصر السابقة
  Widget _buildMenuButton(_APalette p) {
    final currentLang = Localizations.localeOf(context).languageCode;

    final menuTexts = switch (currentLang) {
      'en' => {
        'fs_enter': 'Fullscreen',
        'fs_exit': 'Exit Fullscreen',
        'dir_h': 'Horizontal (Pages)',
        'dir_v': 'Vertical (List)',
        'show_set': 'Font Settings',
        'hide_set': 'Hide Settings',
        'theme_menu': 'App Theme',
        'theme_classic': 'Classic',
        'theme_dark': 'Dark',
        'theme_green': 'Green',
        'theme_colorful': 'Colorful',
      },
      'fr' => {
        'fs_enter': 'Plein écran',
        'fs_exit': 'Quitter le plein écran',
        'dir_h': 'Horizontal (Pages)',
        'dir_v': 'Vertical (Liste)',
        'show_set': 'Paramètres de police',
        'hide_set': 'Masquer les paramètres',
        'theme_menu': 'Thème',
        'theme_classic': 'Classique',
        'theme_dark': 'Sombre',
        'theme_green': 'Vert',
        'theme_colorful': 'Coloré',
      },
      'hi' => {
        'fs_enter': 'पूर्ण स्क्रीन',
        'fs_exit': 'पूर्ण स्क्रीन से बाहर निकलें',
        'dir_h': 'क्षैतिज (पेज)',
        'dir_v': 'लंबवत (सूची)',
        'show_set': 'फ़ॉन्ट सेटिंग्स',
        'hide_set': 'सेटिंग्स छुपाएं',
        'theme_menu': 'ऐप थीम',
        'theme_classic': 'क्लासिक',
        'theme_dark': 'डार्क',
        'theme_green': 'हरा',
        'theme_colorful': 'रंगीन',
      },
      _ => {
        'fs_enter': 'ملء الشاشة',
        'fs_exit': 'خروج من ملء الشاشة',
        'dir_h': 'عرض أفقي',
        'dir_v': 'عرض عمودي',
        'show_set': 'إعدادات الخط',
        'hide_set': 'إخفاء إعدادات الخط',
        'theme_menu': 'المظهر',
        'theme_classic': 'كلاسيك',
        'theme_dark': 'داكن',
        'theme_green': 'أخضر',
        'theme_colorful': 'ملوّن',
      },
    };

    final TextStyle itemStyle = TextStyle(color: p.text, fontFamily: _uiFont, fontWeight: FontWeight.bold, fontSize: 13);
    final MenuStyle menuStyle = MenuStyle(
      backgroundColor: WidgetStatePropertyAll(p.tileA),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.gold.withValues(alpha: 0.7), width: 1.4),
        ),
      ),
    );

    return MenuAnchor(
      style: menuStyle,
      builder: (BuildContext context, MenuController controller, Widget? child) {
        return _aRoundButton(p, Icons.more_vert_rounded, () {
          if (controller.isOpen) {
            controller.close();
          } else {
            controller.open();
          }
        });
      },
      menuChildren: <Widget>[
        MenuItemButton(
          leadingIcon: Icon(_isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen, size: 20, color: p.gold),
          onPressed: () => _toggleFullScreen(),
          child: Text(menuTexts[_isFullScreen ? 'fs_exit' : 'fs_enter']!, style: itemStyle),
        ),
        MenuItemButton(
          leadingIcon: Icon(_isHorizontalZekrList ? Icons.view_agenda_rounded : Icons.view_carousel_rounded, size: 20, color: p.gold),
          onPressed: () => _toggleZekrListDirection(),
          child: Text(menuTexts[_isHorizontalZekrList ? 'dir_v' : 'dir_h']!, style: itemStyle),
        ),
        MenuItemButton(
          leadingIcon: Icon(_showSettings ? Icons.close : Icons.format_size, size: 20, color: p.gold),
          onPressed: () => setState(() { _showSettings = !_showSettings; }),
          child: Text(menuTexts[_showSettings ? 'hide_set' : 'show_set']!, style: itemStyle),
        ),
        Divider(height: 1, color: p.gold.withValues(alpha: 0.3)),
        SubmenuButton(
          menuStyle: menuStyle,
          leadingIcon: Icon(Icons.palette_outlined, size: 20, color: p.gold),
          menuChildren: <Widget>[
            MenuItemButton(
              leadingIcon: Icon(Icons.circle, color: Colors.grey.shade400, size: 16),
              onPressed: () => _changeAppTheme('classic'),
              child: Text(menuTexts['theme_classic']!, style: itemStyle),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.circle, color: Colors.black, size: 16),
              onPressed: () => _changeAppTheme('dark'),
              child: Text(menuTexts['theme_dark']!, style: itemStyle),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.circle, color: Colors.green, size: 16),
              onPressed: () => _changeAppTheme('green'),
              child: Text(menuTexts['theme_green']!, style: itemStyle),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.circle, color: Colors.deepPurpleAccent, size: 16),
              onPressed: () => _changeAppTheme('colorful'),
              child: Text(menuTexts['theme_colorful']!, style: itemStyle),
            ),
          ],
          child: Text(menuTexts['theme_menu']!, style: itemStyle),
        ),
      ],
    );
  }

  // شريط التقدّم الأفقي (وضع الصفحات): تعبئة ذهبية + رقم الذكر الحالي
  Widget _buildHorizontalProgress(_APalette p, String lang) {
    final int total = widget.azkarList.length;
    final double value = total == 0 ? 0 : (_currentIndex + 1) / total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                color: p.gold.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: value),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: v.clamp(0.0, 1.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${_aDigits(total == 0 ? 0 : _currentIndex + 1, lang)} / ${_aDigits(total, lang)}',
            style: TextStyle(fontFamily: _uiFont, fontSize: 12, fontWeight: FontWeight.bold, color: p.gold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    final _APalette p = _APalette.of(_currentTheme);
    final int total = widget.azkarList.length;

    return Directionality(
      textDirection: lang == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        // الزر العائم يظهر فقط عند تفعيل ملء الشاشة للخروج السريع
        floatingActionButton: _isFullScreen
            ? _aRoundButton(p, Icons.fullscreen_exit, _toggleFullScreen, size: 46, iconSize: 22)
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        body: Stack(
          children: [
            Positioned.fill(child: _aBackground(p)),
            SafeArea(
              child: Column(
                children: [
                  if (!_isFullScreen)
                    _aHeader(
                      context,
                      p,
                      title: _translatedTitle.isEmpty ? widget.title : _translatedTitle,
                      titleSize: 26,
                      trailing: _buildMenuButton(p),
                    ),
                  Expanded(
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            if (_isHorizontalZekrList) _buildHorizontalProgress(p, lang),
                            Expanded(
                              child: _isHorizontalZekrList
                                  ? PageView.builder(
                                controller: _zekrPageController,
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                itemCount: total,
                                onPageChanged: (index) {
                                  setState(() { _currentIndex = index; });
                                  if (index == total - 1) {
                                    _showCompletionRewardDialog();
                                  }
                                },
                                itemBuilder: (context, index) {
                                  return Center(
                                    child: SingleChildScrollView(
                                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 95),
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: MediaQuery.of(context).size.width * 0.94,
                                          maxHeight: MediaQuery.of(context).size.height * 0.78,
                                        ),
                                        child: Directionality(
                                          textDirection: ui.TextDirection.rtl,
                                          child: ZekrCounterItem(
                                            item: widget.azkarList[index],
                                            fontSize: _fontSize,
                                            fontFamily: _fontFamily,
                                            textWeight: _getTextWeight(),
                                            currentTheme: _currentTheme,
                                            index: index + 1,
                                            total: total,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              )
                                  : ListView.builder(
                                controller: _verticalListController,
                                padding: const EdgeInsets.only(top: 10, bottom: 120, left: 12, right: 12),
                                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                                cacheExtent: 1200,
                                itemCount: total,
                                addAutomaticKeepAlives: true,
                                addRepaintBoundaries: true,
                                itemBuilder: (context, index) {
                                  return Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: MediaQuery.of(context).size.width * 0.94,
                                        ),
                                        child: Directionality(
                                          textDirection: ui.TextDirection.rtl,
                                          child: ZekrCounterItem(
                                            item: widget.azkarList[index],
                                            fontSize: _fontSize,
                                            fontFamily: _fontFamily,
                                            textWeight: _getTextWeight(),
                                            currentTheme: _currentTheme,
                                            inList: true,
                                            index: index + 1,
                                            total: total,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        _buildVerticalProgressInfo(p),

                        if (_showSettings)
                          Positioned.fill(
                            child: GestureDetector(
                              onTap: () => setState(() => _showSettings = false),
                              child: Container(color: Colors.transparent),
                            ),
                          ),

                        if (_showSettings) _buildQuickSettings(p),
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

  Widget _buildQuickSettings(_APalette p) {
    final localizations = AppLocalizations.of(context);
    final String currentLang = localizations?.locale.languageCode ?? 'ar';

    String currentFontVal = availableFonts.contains(_fontFamily) ? _fontFamily : availableFonts.first;
    String currentWeightVal = availableWeights.contains(_selectedFontWeight) ? _selectedFontWeight : 'Normal';

    Map<String, String> fontsMap = switch (currentLang) {
      'en' => {'ScheherazadeBold': 'Scheherazade Bold', 'Zakhrfa': 'Zakhrfa', 'MeQuran': 'Madinah Quran', 'HafsUthmanic': 'Hafs Uthmanic', 'KSARegularBold': 'KSA Regular Bold'},
      'fr' => {'ScheherazadeBold': 'Scheherazade Gras', 'Zakhrfa': 'Zakhrfa', 'MeQuran': 'Coran de Médine', 'HafsUthmanic': 'Hafs Uthmanic', 'KSARegularBold': 'KSA Gras'},
      'hi' => {'ScheherazadeBold': 'शेहरजाद बोल्ड', 'Zakhrfa': 'ज़ख़्रफ़', 'MeQuran': 'मदीना कुरान', 'HafsUthmanic': 'हाफ्स उस्मानी', 'KSARegularBold': 'केएसए बोल्ड'},
      _ => {'ScheherazadeBold': 'شهرزاد', 'Zakhrfa': 'زخرف', 'MeQuran': 'المدينة', 'HafsUthmanic': 'حفص', 'KSARegularBold': 'خط KSA'},
    };

    Map<String, String> weightsMap = switch (currentLang) {
      'en' => {'Normal': 'Normal', 'Bold': 'Bold', 'blackBold': 'Heavy'},
      'fr' => {'Normal': 'Normal', 'Bold': 'Gras', 'blackBold': 'Lourd'},
      'hi' => {'Normal': 'सामान्य', 'Bold': 'बोल्ड', 'blackBold': 'गाढ़ा'},
      _ => {'Normal': 'عادي', 'Bold': 'عريض', 'blackBold': 'غامق'},
    };

    Widget field(Widget child) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: p.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.gold.withValues(alpha: 0.4), width: 1.1),
      ),
      child: child,
    );

    return Positioned(
      top: 5,
      left: 10,
      right: 10,
      child: _aGoldFramed(
        p: p,
        radius: 24,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.format_size_rounded, color: p.gold, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      localizations?.translate('settings_title') ?? 'إعدادات الخط',
                      style: TextStyle(fontWeight: FontWeight.bold, color: p.gold, fontFamily: _uiFont, fontSize: 15),
                    ),
                  ],
                ),
                _aRoundButton(p, Icons.close_rounded, () => setState(() => _showSettings = false), size: 34, iconSize: 18),
              ],
            ),
            const SizedBox(height: 8),
            _aOrnamentDivider(p),
            const SizedBox(height: 10),
            field(
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: currentFontVal,
                  isExpanded: true,
                  dropdownColor: p.tileA,
                  iconEnabledColor: p.gold,
                  style: TextStyle(color: p.text, fontFamily: currentFontVal, fontSize: 15),
                  items: availableFonts.map((font) {
                    return DropdownMenuItem(
                      value: font,
                      child: Text(fontsMap[font] ?? font, style: TextStyle(fontFamily: font, color: p.text)),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() { _fontFamily = v; });
                      _savePermanentSettings();
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: field(
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: currentWeightVal,
                        isExpanded: true,
                        dropdownColor: p.tileA,
                        iconEnabledColor: p.gold,
                        style: TextStyle(color: p.text, fontFamily: _uiFont, fontSize: 14),
                        items: availableWeights.map((w) {
                          return DropdownMenuItem(
                            value: w,
                            child: Text(weightsMap[w] ?? w, style: TextStyle(color: p.text, fontFamily: _uiFont)),
                          );
                        }).toList(),
                        onChanged: (w) {
                          if (w != null) {
                            setState(() { _selectedFontWeight = w; });
                            _savePermanentSettings();
                          }
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _aRoundButton(p, Icons.remove_rounded, () {
                  setState(() { _fontSize = (_fontSize > 14) ? _fontSize - 1 : 14; });
                  _savePermanentSettings();
                }, size: 38, iconSize: 20),
                SizedBox(
                  width: 40,
                  child: Text(
                    _aDigits(_fontSize.toInt(), currentLang),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold, color: p.text, fontSize: 17, fontFamily: _uiFont),
                  ),
                ),
                _aRoundButton(p, Icons.add_rounded, () {
                  setState(() { _fontSize = (_fontSize < 40) ? _fontSize + 1 : 40; });
                  _savePermanentSettings();
                }, size: 38, iconSize: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 4. عنصر العداد (ZekrCounterItem)
// ==========================================
class ZekrCounterItem extends StatefulWidget {
  final dynamic item;
  final double fontSize;
  final String fontFamily;
  final FontWeight textWeight;
  final String currentTheme;
  final bool inList;
  final int? index; // ترتيب الذكر داخل القسم (اختياري)
  final int? total;

  const ZekrCounterItem({
    super.key,
    required this.item,
    required this.fontSize,
    required this.fontFamily,
    required this.textWeight,
    required this.currentTheme,
    this.inList = false,
    this.index,
    this.total,
  });

  @override
  State<ZekrCounterItem> createState() => _ZekrCounterItemState();
}

class _ZekrCounterItemState extends State<ZekrCounterItem> with AutomaticKeepAliveClientMixin {
  late int count;
  late int _initialCount; // العدد الأصلي لحساب نسبة الإنجاز
  String _cachedProcessedText = ""; // 🌟 المتغير المخزن للنص المشكّل والجاهز لتجنب إعادة الحساب
  bool isLoading = true;
  String? _lastLoadedLang; // 🌟 تتبع اللغة الأخيرة لتجنب تكرار الترجمة بلا مبرر

  final ScrollController _textScrollController = ScrollController();
  final ScreenshotController _screenshotController = ScreenshotController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    var rawCount = widget.item['count'] ?? "1";
    count = int.tryParse(rawCount.toString()) ?? 1;
    _initialCount = count;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadTranslationAndProcess();
  }

  @override
  void dispose() {
    _textScrollController.dispose();
    super.dispose();
  }

  bool _hasQuranicVerse(String text) {
    return text.contains('﴿') && text.contains('﴾');
  }

  // 🌟 تنفيذ دالة التشكيل والتنظيف مرة واحدة وتخزينها
  String _processZekrText(String text) {
    if (_hasQuranicVerse(text)) return text;

    String cleanedText = text
        .replaceAll(RegExp(r'الل[هـ]\s*[\u200B\u200C]?\s*[مـ]', caseSensitive: false), 'اللهم')
        .replaceAll(RegExp(r'الله\s+م', caseSensitive: false), 'اللهم')
        .replaceAll(RegExp(r'اللّه\s+م', caseSensitive: false), 'اللهم')
        .replaceAll(RegExp(r'اللَّ?ه\s*م', caseSensitive: false), 'اللهم')
        .replaceAll(RegExp(r'اللَّه\s*م', caseSensitive: false), 'اللهم');

    return cleanedText
        .replaceAll('اللهم', 'اللَّهُمَّ')
        .replaceAll('الله', 'اللَّه')
        .replaceAll('اللّه', 'اللَّه')
        .replaceAll('لله', 'لِلَّهِ')
        .replaceAll('لِلّه', 'لِلَّهِ')
        .replaceAll('لا اله الا الله', 'لَا إِلَهَ إِلَّا اللَّه')
        .replaceAll('لا إله إلا الله', 'لَا إِلَهَ إِلَّا اللَّه')
        .replaceAll('محمد', 'مُحَمَّد')
        .replaceAll('رسول الله', 'رَسُولُ اللَّه')
        .replaceAll('سبحان الله وبحمده', 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ')
        .replaceAll('سبحان الله العظيم', 'سُبْحَانَ اللَّهِ الْعَظِيم')
        .replaceAll('استغفر الله', 'أَسْتَغْفِرُ اللَّه')
        .replaceAll('لاحول ولاقوة الا بالله', 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّه')
        .replaceAll('لا حول ولا قوة إلا بالله', 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّه')
        .replaceAll('حسبي الله لا إله إلا هو عليه توكلت وهو رب العرش العظيم', 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيم')
        .replaceAll('رضيت بالله رباً وبالاسلام ديناً وبمحمد صلى الله عليه وسلم نبياً', 'رَضِيتُ بِاللَّهِ رَبّاً، وَبِالْإِسْلَامِ دِيناً، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيّاً');
  }

  List<InlineSpan> _buildFormattedTextSpans(String text, TextStyle baseStyle, Color defaultHighlightColor, String theme) {
    if (theme != 'colorful') {
      const String harakat = r'[\u064B-\u065F\u0670]*';
      final RegExp standardRegex = RegExp(
        r'(?<![\u0621-\u064A])'
        r'(?:[وفبك]?)'
        r'(?:'
        'ا$harakat' 'ل$harakat' 'ل$harakat' 'ه$harakat' 'م$harakat'
            '|' 'ا$harakat' 'ل$harakat' 'ل$harakat' 'ه$harakat'
            '|' 'ل$harakat' 'ل$harakat' 'ه$harakat'
            ')'
        r'(?![\u0621-\u064A])',
        caseSensitive: false,
      );

      final standardMatches = standardRegex.allMatches(text);
      if (standardMatches.isEmpty) {
        return [TextSpan(text: text, style: baseStyle)];
      }

      final List<InlineSpan> spans = [];
      int currentIndex = 0;

      for (final match in standardMatches) {
        final String matchedText = match.group(0) ?? '';
        if (matchedText.isEmpty) continue;

        if (match.start > currentIndex) {
          spans.add(TextSpan(text: text.substring(currentIndex, match.start), style: baseStyle));
        }
        spans.add(TextSpan(
            text: matchedText,
            style: baseStyle.copyWith(color: defaultHighlightColor, fontWeight: FontWeight.bold)
        ));
        currentIndex = match.end;
      }

      if (currentIndex < text.length) {
        spans.add(TextSpan(text: text.substring(currentIndex), style: baseStyle));
      }
      return spans;
    }

    const String h = r'[\u064B-\u065F\u0670]*';
    final RegExp colorfulRegex = RegExp(
      r'(?<![\u0621-\u064A])'
      r'(?:'
      'س$h' 'ب$h' 'ح$h' 'ا$h' 'ن$h' '\\s+' 'ا$h' 'ل$h' 'ل$h' 'ه$h'
          '|' 'ا$h' 'ل$h' 'ح$h' 'م$h' 'د$h' '\\s*' '(?:ل$h)?' 'ا$h' 'ل$h' 'ل$h' 'ه$h'
          '|' 'أ$h' 'س$h' 'ت$h' 'غ$h' 'ف$h' 'ر$h' '\\s+' 'ا$h' 'ل$h' 'ل$h' 'ه$h'
          '|' 'ا$h' 'ل$h' 'ل$h' 'ه$h' '\\s+' 'أ$h' 'ك$h' 'ب$h' 'ر$h'
          '|' '[وفبك]?' 'ا$h' 'ل$h' 'ل$h' 'ه$h' 'م$h'
          '|' '(?:س$h' 'ي$h' 'د$h' 'ن$h' 'ا$h' '\\s+)?' 'm$h' 'ح$h' 'م$h' 'د$h'
          '|' 'أ$h' 'ع$h' 'و$h' 'ذ$h'
          '|' 'ي$h' '\\s*' 'ر$h' 'ب$h'
          '|' 'ا$h' 'ل$h' 'ل$h' 'ه$h'
          '|' 'ل$h' 'ل$h' 'ه$h'
          ')'
      r'(?![\u0621-\u064A])',
      caseSensitive: false,
    );

    final matches = colorfulRegex.allMatches(text);
    if (matches.isEmpty) {
      return [TextSpan(text: text, style: baseStyle)];
    }

    final List<Color> multiColors = [
      defaultHighlightColor,
      const Color(0xFF00E5FF),
      const Color(0xFFFF4081),
      const Color(0xFF69F0AE),
      const Color(0xFFFFD700),
    ];

    final List<InlineSpan> spans = [];
    int currentIndex = 0;
    int colorIndex = 0;

    for (final match in matches) {
      final String matchedText = match.group(0) ?? '';
      if (matchedText.isEmpty) continue;

      if (match.start > currentIndex) {
        spans.add(TextSpan(text: text.substring(currentIndex, match.start), style: baseStyle));
      }

      Color dynamicColor = multiColors[colorIndex % multiColors.length];
      colorIndex++;

      spans.add(TextSpan(
        text: matchedText,
        style: baseStyle.copyWith(
            color: dynamicColor,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(color: dynamicColor.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 1))
            ]
        ),
      ));

      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      spans.add(TextSpan(text: text.substring(currentIndex), style: baseStyle));
    }
    return spans;
  }

  // 🌟 تحديث دالة التحميل والترجمة مع شرط عدم إعادة الترجمة إلا عند تغير اللغة
  Future<void> _loadTranslationAndProcess() async {
    final String rawText = widget.item['text'] ?? "";
    final prefs = await SharedPreferences.getInstance();
    String currentLang = prefs.getString('selected_language') ?? 'ar';

    // إذا لم تتغير اللغة والنص مُجهّز مسبقاً، فلا داعي لإعادة تكرار العمليات
    if (_lastLoadedLang == currentLang && _cachedProcessedText.isNotEmpty) {
      return;
    }

    _lastLoadedLang = currentLang;
    String finalTranslatedText = rawText;

    if (!_hasQuranicVerse(rawText) && currentLang != 'ar') {
      try {
        String translated = await TranslationHelper.translateText(rawText, currentLang);
        if (translated.isNotEmpty) {
          finalTranslatedText = translated;
        }
      } catch (e) {
        debugPrint("خطأ في ترجمة الذكر: $e");
      }
    }

    // تجهيز ومعالجة النص (التشكيل) مرة واحدة فقط وحفظه في الـ Cache
    final processed = _processZekrText(finalTranslatedText);

    if (mounted) {
      setState(() {
        _cachedProcessedText = processed;
        isLoading = false;
      });
    }
  }

  Future<void> _captureAndShareCard(BuildContext context) async {
    try {
      final imageBytes = await _screenshotController.capture(pixelRatio: 3.0);
      if (imageBytes == null) return;

      final directory = await getTemporaryDirectory();
      final imagePath = await File('${directory.path}/nour_alhuda_card.png').create();
      await imagePath.writeAsBytes(imageBytes);

      if (!context.mounted) return;
      Navigator.pop(context);

      await Share.shareXFiles(
        [XFile(imagePath.path)],
        text: "✨ بطاقة مباركة من تطبيق (نور الهدى)\nحمل التطبيق الآن ليكون رفيقك اليومي.",
      );
    } catch (e) {
      debugPrint("خطأ في التقاط ومشاركة البطاقة: $e");
    }
  }

  // نافذة خيارات النسخ والمشاركة بتصميم المصحف
  void _showCopyOptionsDialog(BuildContext context, String content) {
    final lang = Localizations.localeOf(context).languageCode;
    final _APalette p = _APalette.of(widget.currentTheme);
    final Map<String, Map<String, String>> texts = {
      'ar': {
        'title': 'خيارات النسخ والمشاركة',
        'copy_text': 'نسخ النص منسقاً',
        'card_opt': 'عرض ومشاركة كبطاقة صورة أنيقة',
        'copied': '✅ تم نسخ النص بنجاح',
        'header': 'ذكر مبارك:\n\n',
        'footer': '\n\nحمل تطبيق نور الهدى',
        'card_title': 'ذكر مبارك',
      },
      'en': {
        'title': 'Copy & Share Options',
        'copy_text': 'Copy formatted text',
        'card_opt': 'View & share as stylish image card',
        'copied': '✅ Copied successfully',
        'header': 'Blessed Zikr:\n\n',
        'footer': '\n\nDownload Nour Al-Huda app',
        'card_title': 'Blessed Zikr',
      },
      'fr': {
        'title': 'Options de copie et partage',
        'copy_text': 'Copier le texte formaté',
        'card_opt': 'Voir et partager en image',
        'copied': '✅ Copié avec succès',
        'header': 'Zikr béni :\n\n',
        'footer': '\n\nTéléchargez l\'application Nour Al-Huda',
        'card_title': 'Invocation bénie',
      },
      'hi': {
        'title': 'कॉपी और शेयर विकल्प',
        'copy_text': 'स्वरूपित पाठ कॉपी करें',
        'card_opt': 'स्टाइलिश छवि कार्ड के रूप में देखें/शेयर करें',
        'copied': '✅ सफलतापूर्वक कॉपी किया गया',
        'header': 'धन्य ज़िक्र:\n\n',
        'footer': '\n\nनूर अल-हुदा ऐप डाउनलोड करें',
        'card_title': 'धन्य ज़िक्र',
      },
    };
    final t = texts[lang] ?? texts['ar']!;

    Widget option(IconData icon, String label, VoidCallback onTap) {
      return InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.gold.withValues(alpha: 0.4), width: 1.1),
            color: p.gold.withValues(alpha: 0.07),
          ),
          child: Row(
            children: [
              _aMedallion(p, icon: icon, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label, style: TextStyle(fontFamily: _aUiFont, fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
              ),
            ],
          ),
        ),
      );
    }

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: _aGoldFramed(
            p: p,
            radius: 26,
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(t['title']!, textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: p.gold, fontFamily: _aUiFont)),
                const SizedBox(height: 8),
                _aOrnamentDivider(p),
                const SizedBox(height: 8),
                option(Icons.copy_rounded, t['copy_text']!, () {
                  Navigator.pop(dialogContext);
                  final fullText = "${t['header']}$content${t['footer']}";
                  Clipboard.setData(ClipboardData(text: fullText));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t['copied']!), backgroundColor: Colors.green, duration: const Duration(seconds: 1)),
                  );
                }),
                option(Icons.image_outlined, t['card_opt']!, () {
                  Navigator.pop(dialogContext);
                  _showShareCardBottomSheet(context, t['card_title']!, content);
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showShareCardBottomSheet(BuildContext context, String title, String content) {
    final lang = Localizations.localeOf(context).languageCode;
    final _APalette p = _APalette.of(widget.currentTheme);
    final Map<String, Map<String, String>> texts = {
      'ar': {
        'modal_title': '✨ بطاقة المشاركة',
        'card_title': 'ذكر مبارك',
        'companion': 'رفيقك اليومي للذكر والقرآن 💎',
        'share_btn': 'مشاركة البطاقة كصورة',
      },
      'en': {
        'modal_title': '✨ Share Card',
        'card_title': 'Blessed Zikr',
        'companion': 'Your daily companion for Zikr & Quran 💎',
        'share_btn': 'Share card as image',
      },
      'fr': {
        'modal_title': '✨ Carte de partage',
        'card_title': 'Invocation bénie',
        'companion': 'Votre compagnon quotidien 💎',
        'share_btn': 'Partager la carte',
      },
      'hi': {
        'modal_title': '✨ शेयर कार्ड',
        'card_title': 'धन्य ज़िक्र',
        'companion': 'ज़िक्र और कुरान के लिए आपका दैनिक साथी 💎',
        'share_btn': 'छवि के रूप में कार्ड शेयर करें',
      },
    };
    final t = texts[lang] ?? texts['ar']!;
    final displayCardTitle = t['card_title']!;

    // بطاقة الصورة المُشارَكة: ثابتة بألوان فاتحة ليبقى شكلها موحّداً مهما كان ثيم التطبيق
    const _APalette cardPalette = _APalette(
      bg: Color(0xFFFDF5E6),
      overlay: Color(0xDBF6EEDF),
      pattern: Color(0x1F8D6E63),
      gold: Color(0xFFB88426),
      tileA: Color(0xFFFFFFFF),
      tileB: Color(0xFFF4EBDA),
      text: Color(0xFF2E1A16),
      muted: Color(0xFF7A6A5E),
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return Container(
          padding: const EdgeInsets.only(top: 2.5),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _aGoldRing),
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(t['modal_title']!, style: TextStyle(fontSize: 22, color: p.gold, fontFamily: 'Zakhrfa')),
                      _aRoundButton(p, Icons.close_rounded, () => Navigator.pop(sheetContext), size: 36, iconSize: 18),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _aOrnamentDivider(p),
                  const SizedBox(height: 14),
                  Flexible(
                    child: Screenshot(
                      controller: _screenshotController,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _aGoldRing),
                        ),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(21),
                            gradient: const LinearGradient(colors: [Color(0xFFFFFDF8), Color(0xFFF1E6CC)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                          ),
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              children: [
                                Text(displayCardTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFB88426), fontFamily: _aUiFont), textAlign: TextAlign.center),
                                const SizedBox(height: 8),
                                _aOrnamentDivider(cardPalette),
                                const SizedBox(height: 12),
                                Text(content, style: const TextStyle(fontSize: 17, height: 1.9, color: Color(0xFF2E1A16), fontWeight: FontWeight.w600, fontFamily: 'HafsUthmanic'), textAlign: TextAlign.center),
                                const SizedBox(height: 12),
                                _aOrnamentDivider(cardPalette),
                                const SizedBox(height: 8),
                                Text(t['companion']!, style: const TextStyle(fontSize: 11, color: Color(0xFF7A6A5E), fontStyle: FontStyle.italic), textAlign: TextAlign.center),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _aGoldButton(t['share_btn']!, () => _captureAndShareCard(sheetContext), expand: true),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _textWrapper({required Widget child}) {
    if (widget.inList) return child;
    return Expanded(
      child: Center(
        child: Scrollbar(
          controller: _textScrollController,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _textScrollController,
            physics: const BouncingScrollPhysics(),
            child: child,
          ),
        ),
      ),
    );
  }

  // زر نسخ/مشاركة صغير بحلقة ذهبية
  Widget _smallIcon(_APalette p, IconData icon, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: _aRoundButton(p, icon, onTap, size: 42, iconSize: 20),
    );
  }

  // زر العدّ: كبسولة تمتلئ ذهبياً بنسبة الإنجاز
  Widget _buildCounterPill(_APalette p, String label, double doneFraction) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        if (count > 0) {
          HapticFeedback.mediumImpact();
          setState(() => count--);
        }
      },
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: p.gold.withValues(alpha: count == 0 ? 0.35 : 0.8), width: 1.5),
          color: p.gold.withValues(alpha: 0.10),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22.5),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: doneFraction),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: v.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          const Color(0xFFFFE082).withValues(alpha: 0.55),
                          const Color(0xFFC5953B).withValues(alpha: 0.55),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: _aUiFont,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: count == 0 ? p.muted : p.text,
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
    super.build(context);

    final String theme = widget.currentTheme;
    final _APalette p = _APalette.of(theme);
    final String lang = Localizations.localeOf(context).languageCode;

    final Color textColor = p.text;
    final Color highlightColor = p.gold;

    final String rawText = widget.item['text'] ?? "";
    bool isQuranic = _hasQuranicVerse(rawText);

    // 🌟 اعتماد النص المشكّل المخزّن مؤقتاً مباشرة دون إعادة حساب متكررة
    String currentZekrText = isLoading || _cachedProcessedText.isEmpty ? rawText : _cachedProcessedText;

    final double doneFraction = _initialCount <= 0 ? 1.0 : ((_initialCount - count) / _initialCount).clamp(0.0, 1.0);
    final AppLocalizations? loc = AppLocalizations.of(context);
    final String pillLabel = count == 0
        ? (loc?.translate('done_msg') ?? "تم بحمد الله")
        : "${loc?.translate('remaining_label') ?? "المتبقي: "}${_aDigits(count, lang)}";

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: _aGoldRing),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.14), offset: const Offset(0, 6), blurRadius: 10),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(23.5),
          gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                mainAxisSize: widget.inList ? MainAxisSize.min : MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.index != null && widget.total != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1.2,
                            decoration: BoxDecoration(gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.0), p.gold.withValues(alpha: 0.7)])),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '۞ ${_aDigits(widget.index!, lang)} / ${_aDigits(widget.total!, lang)}',
                            style: const TextStyle(fontFamily: _aUiFont, fontSize: 12, fontWeight: FontWeight.bold, color: _aOnGold),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1.2,
                            decoration: BoxDecoration(gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.7), p.gold.withValues(alpha: 0.0)])),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  _textWrapper(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6.0),
                      child: Builder(
                        builder: (context) {
                          String processingText = currentZekrText;
                          List<String> virtueList = [];

                          final RegExp asteriskRegex = RegExp(r'\*(.*?)\*');
                          final Iterable<RegExpMatch> asteriskMatches = asteriskRegex.allMatches(processingText);

                          for (final match in asteriskMatches) {
                            final text = match.group(1)?.trim();
                            if (text != null && text.isNotEmpty) {
                              virtueList.add(text);
                            }
                          }
                          processingText = processingText.replaceAll(asteriskRegex, '').trim();
                          final String fullVirtueText = virtueList.join('\n');

                          final RegExp quoteRegex = RegExp(r'"(.*?)"');
                          List<Widget> contentWidgets = [];

                          List<String> parts = processingText.split(quoteRegex);
                          Iterable<RegExpMatch> quoteMatches = quoteRegex.allMatches(processingText);
                          List<String> titles = quoteMatches.map((m) => m.group(1)?.trim() ?? '').toList();

                          for (int i = 0; i < parts.length; i++) {
                            if (i > 0 && (i - 1) < titles.length && titles[i - 1].isNotEmpty) {
                              contentWidgets.add(
                                Padding(
                                  padding: const EdgeInsets.only(top: 14.0, bottom: 6.0),
                                  child: Text(
                                    titles[i - 1],
                                    textAlign: TextAlign.right,
                                    textDirection: ui.TextDirection.rtl,
                                    style: TextStyle(
                                      fontFamily: widget.fontFamily,
                                      fontSize: widget.fontSize * 1.1,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                      decorationColor: p.muted,
                                      color: count == 0 ? Colors.grey : textColor,
                                    ),
                                  ),
                                ),
                              );
                            }

                            String partText = parts[i].trim();
                            if (partText.isNotEmpty) {
                              contentWidgets.add(
                                isQuranic
                                    ? RichText(
                                  textAlign: TextAlign.center,
                                  textDirection: ui.TextDirection.rtl,
                                  text: TextSpan(
                                    children: partText.split(RegExp(r'(?=﴿)|(?<=﴾)')).map((part) {
                                      bool isVerse = part.startsWith('﴿') && part.endsWith('﴾');
                                      return TextSpan(
                                        text: isVerse ? " $part " : part,
                                        style: TextStyle(
                                          fontFamily: isVerse ? 'HafsUthmanic' : widget.fontFamily,
                                          fontSize: isVerse ? widget.fontSize * 1.35 : widget.fontSize,
                                          fontWeight: isVerse ? FontWeight.w900 : widget.textWeight,
                                          color: count == 0
                                              ? Colors.grey
                                              : (isVerse ? highlightColor : textColor),
                                          height: 2.7,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                )
                                    : RichText(
                                  textAlign: TextAlign.center,
                                  textDirection: ui.TextDirection.rtl,
                                  text: TextSpan(
                                      children: _buildFormattedTextSpans(
                                        partText,
                                        TextStyle(
                                          fontFamily: widget.fontFamily,
                                          fontSize: widget.fontSize * 1.2,
                                          fontWeight: widget.textWeight,
                                          color: count == 0 ? Colors.grey : textColor,
                                          height: 2.7,
                                        ),
                                        highlightColor,
                                        theme,
                                      )
                                  ),
                                ),
                              );
                            }
                          }

                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ...contentWidgets,
                              if (fullVirtueText.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                Center(
                                  child: Container(
                                      width: 70,
                                      height: 1.5,
                                      color: highlightColor.withValues(alpha: 0.4)
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  fullVirtueText,
                                  textAlign: TextAlign.center,
                                  textDirection: ui.TextDirection.rtl,
                                  style: TextStyle(
                                    fontFamily: 'ScheherazadeBold',
                                    fontSize: (widget.fontSize * 0.85).clamp(14.0, 20.0),
                                    fontWeight: FontWeight.bold,
                                    color: p.muted,
                                    height: 1.8,
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _smallIcon(p, Icons.copy_rounded, "نسخ أو مشاركة", () => _showCopyOptionsDialog(context, currentZekrText)),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: _buildCounterPill(p, pillLabel, doneFraction),
                        ),
                      ),
                      _smallIcon(p, Icons.share_rounded, "مشاركة كبطاقة", () => _showShareCardBottomSheet(context, "ذكر مبارك", currentZekrText)),
                    ],
                  ),
                ],
              ),
            ),
            // عند اكتمال العدّ: تغشية خفيفة وعلامة إنجاز ذهبية (لا تمنع أزرار النسخ والمشاركة)
            if (count == 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      color: p.tileA.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(23.5),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 40),
                        child: _aMedallion(p, icon: Icons.check_rounded, size: 78, filled: true),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}