import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// أدوات التصميم المشتركة لشاشات الأذكار (الألوان، الخلفية، الأزرار، الرأس...)

// ==========================================
// 🌟 أدوات التصميم المشتركة (نفس لغة المصحف والسبحة والمواقيت)
// ==========================================
class AzkarPalette {
  final Color bg;
  final Color overlay;
  final Color pattern;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const AzkarPalette({
    required this.bg,
    required this.overlay,
    required this.pattern,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  static AzkarPalette of(String theme) {
    switch (theme) {
      case 'dark':
        return const AzkarPalette(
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
      // أخضر فاتح للخلفية + بلاطات نعناعية
        return const AzkarPalette(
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
        return const AzkarPalette(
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
        return const AzkarPalette(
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

const Color kAzkarOnGold = Color(0xFF3E2A12);
const List<Color> kAzkarGoldGradient = [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)];
const List<Color> kAzkarGoldRing = [Color(0xFFFFE08A), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFF4D77B), Color(0xFFD4AF37)];
const String kAzkarUiFont = 'KSARegularBold';

// زخرفة هندسية (نجوم ثمانية) باهتة خلف المحتوى
class AzkarStarPainter extends CustomPainter {
  final Color color;
  const AzkarStarPainter(this.color);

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
  bool shouldRepaint(covariant AzkarStarPainter oldDelegate) => oldDelegate.color != color;
}

bool azkarIsRtl(BuildContext context) => Directionality.of(context) == ui.TextDirection.rtl;

Widget azkarBackground(AzkarPalette p) {
  return Stack(
    children: [
      Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
      Positioned.fill(child: Container(color: p.overlay)),
      Positioned.fill(
        child: IgnorePointer(
          child: RepaintBoundary(child: CustomPaint(painter: AzkarStarPainter(p.pattern))),
        ),
      ),
    ],
  );
}

Widget azkarOrnamentDivider(AzkarPalette p) {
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
Widget azkarRoundButton(AzkarPalette p, IconData icon, VoidCallback onTap, {double size = 44, double iconSize = 20}) {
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
Widget azkarMedallion(AzkarPalette p, {IconData? icon, String? label, double size = 48, bool filled = false}) {
  return SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: kAzkarGoldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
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
          Icon(icon, size: size * 0.46, color: filled ? kAzkarOnGold : p.gold)
        else
          Text(
            label ?? '',
            style: TextStyle(fontFamily: kAzkarUiFont, fontSize: size * 0.36, fontWeight: FontWeight.bold, height: 1.0, color: filled ? kAzkarOnGold : p.gold),
          ),
      ],
    ),
  );
}

Widget azkarGoldButton(String label, VoidCallback onTap, {bool expand = false}) {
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
          child: Text(label, style: const TextStyle(fontFamily: kAzkarUiFont, fontSize: 15, fontWeight: FontWeight.bold, color: kAzkarOnGold)),
        ),
      ),
    ),
  );
  return expand ? SizedBox(width: double.infinity, child: btn) : btn;
}

// حاوية بإطار ذهبي متدرج: تُستخدم للنوافذ والبطاقات المميزة
Widget azkarGoldFramed({required AzkarPalette p, required Widget child, double radius = 24, EdgeInsets padding = const EdgeInsets.all(16)}) {
  return Container(
    padding: const EdgeInsets.all(2.5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: kAzkarGoldRing),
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
Widget azkarHeader(BuildContext context, AzkarPalette p, {required String title, double titleSize = 30, Widget? trailing}) {
  final bool rtl = azkarIsRtl(context);
  return Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
    child: Row(
      children: [
        azkarRoundButton(p, rtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded, () => Navigator.maybePop(context)),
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
IconData azkarCategoryIcon(String name) {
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

String azkarDigits(int n, String lang) {
  final String s = n.toString();
  if (lang != 'ar') return s;
  const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return s.split('').map((String ch) => ar[int.parse(ch)]).join();
}

// صف قائمة بتصميم الفهرس: ميدالية + عنوان + سهم
Widget azkarListRow(BuildContext context, AzkarPalette p, {required Widget leading, required String title, required VoidCallback onTap}) {
  final bool rtl = azkarIsRtl(context);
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
                  style: TextStyle(fontFamily: kAzkarUiFont, fontSize: 16, fontWeight: FontWeight.bold, color: p.text, height: 1.4),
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

Future<String> azkarLoadTheme() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('app_theme') ?? 'classic';
}