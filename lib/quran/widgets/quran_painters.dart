import 'package:flutter/material.dart';

class OpenBookPainter extends CustomPainter {
  final Color color;
  final bool shadeRight;
  final Color? backdrop; // لون خلفية الصفحة لقطع خط الإطار خلف الكتاب
  const OpenBookPainter({required this.color, required this.shadeRight, this.backdrop});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;

    final Path leftPage = Path()
      ..moveTo(cx, h * 0.24)
      ..quadraticBezierTo(w * 0.30, -h * 0.02, w * 0.03, h * 0.10)
      ..lineTo(w * 0.03, h * 0.78)
      ..quadraticBezierTo(w * 0.30, h * 0.64, cx, h * 0.88)
      ..close();
    final Path rightPage = Path()
      ..moveTo(cx, h * 0.24)
      ..quadraticBezierTo(w * 0.70, -h * 0.02, w * 0.97, h * 0.10)
      ..lineTo(w * 0.97, h * 0.78)
      ..quadraticBezierTo(w * 0.70, h * 0.64, cx, h * 0.88)
      ..close();

    if (backdrop != null) {
      final Paint back = Paint()..color = backdrop!;
      canvas.drawPath(leftPage, back);
      canvas.drawPath(rightPage, back);
    }

    // الصفحة الحالية مظلَّلة بقوة، والأخرى بشفافية خفيفة جداً
    final Paint shaded = Paint()..color = color.withValues(alpha: 0.38);
    final Paint light = Paint()..color = color.withValues(alpha: 0.07);
    canvas.drawPath(leftPage, shadeRight ? light : shaded);
    canvas.drawPath(rightPage, shadeRight ? shaded : light);

    // سماكة الأوراق: خط ثانٍ أسفل الحافة السفلية
    final Path thickness = Path()
      ..moveTo(w * 0.03, h * 0.90)
      ..quadraticBezierTo(w * 0.30, h * 0.76, cx, h * 1.0)
      ..quadraticBezierTo(w * 0.70, h * 0.76, w * 0.97, h * 0.90);
    canvas.drawPath(
      thickness,
      Paint()
        ..color = color.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.2,
    );

    final Paint outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.4;
    canvas.drawPath(leftPage, outline);
    canvas.drawPath(rightPage, outline);
  }

  @override
  bool shouldRepaint(covariant OpenBookPainter old) => old.color != color || old.shadeRight != shadeRight || old.backdrop != backdrop;
}

// ==========================================
// 🌟 إطار الصفحة الذهبي المرسوم (ألوان الذهب نفسها المستخدمة في بطاقات الأجزاء)
// ==========================================
const List<Color> kGoldRing = [Color(0xFFFFE08A), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFF4D77B), Color(0xFFD4AF37)];

// ألوان لوحة الشريط العلوي وترويسة السورة لكل ثيم: [أعلى، أسفل]
List<Color> surahPlaqueColorsFor(String theme) {
  switch (theme) {
    case 'dark':
      return const [Color(0xFF2E2E2E), Color(0xFF1A1A1A)];
    case 'green':
      return const [Color(0xFF1F4D2C), Color(0xFF123019)];
    case 'colorful':
      return const [Color(0xFF1E293B), Color(0xFF0F172A)];
    default:
      return const [Color(0xFFFFFDF8), Color(0xFFF1E6CC)];
  }
}

// ألوان خلفية لوحة الصفحة لكل ثيم: [أعلى، أسفل]
List<Color> pagePanelColorsFor(String theme) {
  switch (theme) {
    case 'dark':
      return const [Color(0xFF1C1C1C), Color(0xFF151515)];
    case 'green':
      return const [Color(0xFF173A22), Color(0xFF0F2A18)];
    case 'colorful':
      return const [Color(0xFF172033), Color(0xFF0F172A)];
    default:
      return const [Color(0xFFFFFDF7), Color(0xFFF6EDD9)];
  }
}

class PageFramePainter extends CustomPainter {
  final String theme;
  final bool bookOnRight; // الكتاب يشغل أحد الركنين السفليين، فلا نرسم زخرفة هناك
  const PageFramePainter({required this.theme, required this.bookOnRight});

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final bool darkish = theme != 'classic';
    final List<Color> panel = pagePanelColorsFor(theme);

    // لوحة الصفحة
    final RRect outer = RRect.fromRectAndRadius(rect.deflate(1.4), const Radius.circular(14));
    canvas.drawRRect(
      outer,
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: panel).createShader(rect),
    );

    // الحلقة الذهبية الخارجية
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: kGoldRing).createShader(rect),
    );

    // الخط الداخلي الرفيع
    final RRect inner = RRect.fromRectAndRadius(rect.deflate(4.4), const Radius.circular(7));
    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = const Color(0xFFD4AF37).withValues(alpha: darkish ? 0.85 : 0.7),
    );

    // معينات ذهبية في الأركان (منتصف قوس الخط الداخلي)
    final double d = 4.4 + 7 * (1 - 0.7071);
    final List<Offset> corners = [
      Offset(d, d),
      Offset(size.width - d, d),
      if (bookOnRight) Offset(d, size.height - d) else Offset(size.width - d, size.height - d),
    ];
    for (final Offset c in corners) {
      final Path diamond = Path()
        ..moveTo(c.dx, c.dy - 4)
        ..lineTo(c.dx + 4, c.dy)
        ..lineTo(c.dx, c.dy + 4)
        ..lineTo(c.dx - 4, c.dy)
        ..close();
      canvas.drawPath(diamond, Paint()..color = const Color(0xFFD4AF37));
      canvas.drawPath(
        diamond,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = const Color(0xFF8B6508),
      );
    }
  }

  @override
  bool shouldRepaint(covariant PageFramePainter old) => old.theme != theme || old.bookOnRight != bookOnRight;
}
