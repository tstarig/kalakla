
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/quran_palette.dart';

// ميدالية ذهبية بداخلها رقم (أو أيقونة)
Widget qMedallion(QPalette p, {String? label, IconData? icon, double size = 54, double fontSize = 18}) {
  return SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: qGoldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
        ),
        Container(
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(shape: BoxShape.circle, color: p.tileA),
        ),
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

Widget qOrnamentDivider(QPalette p) {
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

// زخرفة هندسية (نجوم ثمانية) باهتة خلف المحتوى
class _QStarPainter extends CustomPainter {
  final Color color;
  const _QStarPainter(this.color);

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
        final double vx = c.dx + r * 1.4142135623730951 * _qCos(a);
        final double vy = c.dy + r * 1.4142135623730951 * _qSin(a);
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
  bool shouldRepaint(covariant _QStarPainter oldDelegate) => oldDelegate.color != color;
}

double _qCos(double x) => math.cos(x);
double _qSin(double x) => math.sin(x);

// خلفية موحّدة: الصورة + طبقة لون + زخرفة النجوم
Widget qBackground(QPalette p) {
  return Stack(
    children: [
      Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
      Positioned.fill(child: Container(color: p.overlay)),
      Positioned.fill(
        child: IgnorePointer(
          child: RepaintBoundary(child: CustomPaint(painter: _QStarPainter(p.pattern))),
        ),
      ),
    ],
  );
}