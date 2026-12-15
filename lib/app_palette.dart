import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// لوحة ألوان موحّدة للشاشات الجديدة (نفس ألوان الرئيسية والإعدادات والفهرس).
class AppPalette {
  final Color bg;
  final Color overlay;
  final Color pattern;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const AppPalette({
    required this.bg,
    required this.overlay,
    required this.pattern,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  static AppPalette of(String theme) {
    switch (theme) {
      case 'dark':
        return const AppPalette(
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
        return const AppPalette(
          bg: Color(0xFFE8F5E9),
          overlay: Color(0xD9E8F5E9),
          pattern: Color(0x1A1B5E20),
          gold: Color(0xFF9A7B16),
          tileA: Color(0xFFFFFFFF),
          tileB: Color(0xFFEAF5EA),
          text: Color(0xFF1B3A1F),
          muted: Color(0xFF4E6B52),
        );
      case 'colorful':
        return const AppPalette(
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
        return const AppPalette(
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

const Color appOnGold = Color(0xFF3E2A12);
const List<Color> appGoldGradient = [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)];

Future<String> loadAppTheme() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString('app_theme') ?? 'classic';
}

Future<String> loadAppLanguage() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString('selected_language') ?? 'ar';
}

/// خلفية موحّدة: الصورة + طبقة لون + زخرفة نجوم.
Widget appBackground(AppPalette p) {
  return Stack(
    children: [
      Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
      Positioned.fill(child: Container(color: p.overlay)),
      Positioned.fill(
        child: IgnorePointer(
          child: RepaintBoundary(child: CustomPaint(painter: AppStarPainter(p.pattern))),
        ),
      ),
    ],
  );
}

BoxDecoration appCardDecoration(AppPalette p, {double radius = 20}) {
  return BoxDecoration(
    gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), offset: const Offset(0, 4), blurRadius: 10)],
  );
}

/// ميدالية ذهبية بداخلها رقم أو أيقونة.
Widget appMedallion(AppPalette p, {String? label, IconData? icon, double size = 54, double fontSize = 18}) {
  return SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: appGoldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
        ),
        Container(margin: const EdgeInsets.all(3), decoration: BoxDecoration(shape: BoxShape.circle, color: p.tileA)),
        Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: size * 0.8, height: 1.0, color: p.gold.withValues(alpha: 0.16))),
        if (icon != null)
          Icon(icon, size: size * 0.42, color: p.gold)
        else
          Text(
            label ?? '',
            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: fontSize, fontWeight: FontWeight.bold, height: 1.0, color: p.gold),
          ),
      ],
    ),
  );
}

Widget appOrnamentDivider(AppPalette p) {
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

/// رأس موحّد: زر رجوع دائري + عنوان ذهبي (+ إجراء اختياري) + فاصل زخرفي.
Widget appHeader(BuildContext context, AppPalette p, String title, {Widget? action}) {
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
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Zakhrfa',
                      fontSize: 28,
                      color: Colors.white,
                      shadows: [Shadow(color: Color(0x55000000), offset: Offset(0, 2), blurRadius: 3)],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 44, height: 44, child: action),
          ],
        ),
        const SizedBox(height: 6),
        appOrnamentDivider(p),
      ],
    ),
  );
}

/// نجوم ثمانية هندسية باهتة.
class AppStarPainter extends CustomPainter {
  final Color color;
  const AppStarPainter(this.color);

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
    for (final double rot in const [0.0, math.pi / 4]) {
      final Path path = Path();
      for (int i = 0; i < 4; i++) {
        final double a = rot + math.pi / 4 + i * math.pi / 2;
        final double vx = c.dx + r * math.sqrt2 * math.cos(a);
        final double vy = c.dy + r * math.sqrt2 * math.sin(a);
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
  bool shouldRepaint(covariant AppStarPainter oldDelegate) => oldDelegate.color != color;
}
