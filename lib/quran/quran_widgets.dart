import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'quran_theme.dart';

// ===========================================================================
// جسم صفحة المصحف: تمرير داخلي ذكي لا يعطّل تمرير الصفحات
// ===========================================================================

class QuranPageBody extends StatefulWidget {
  final List<Widget> children;
  final PageController pageController;
  final bool isHorizontal;

  const QuranPageBody({
    super.key,
    required this.children,
    required this.pageController,
    required this.isHorizontal,
  });

  @override
  State<QuranPageBody> createState() => _QuranPageBodyState();
}

class _QuranPageBodyState extends State<QuranPageBody> {
  final ScrollController _controller = ScrollController();
  bool _canScroll = true;
  bool _chained = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // هل محتوى الصفحة أطول من الشاشة؟ (يحدث مع الخطوط الكبيرة)
  void _measure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final can = _controller.position.maxScrollExtent > 0.5;
      if (can != _canScroll) setState(() => _canScroll = can);
    });
  }

  // عند الوصول لحافة النص نمرّر السحب إلى PageView ليتحرك للصفحة التالية/السابقة
  bool _onScroll(ScrollNotification n) {
    if (widget.isHorizontal) return false;
    final pc = widget.pageController;
    if (!pc.hasClients) return false;

    if (n is OverscrollNotification && n.dragDetails != null) {
      final pos = pc.position;
      pos.jumpTo((pos.pixels + n.overscroll).clamp(pos.minScrollExtent, pos.maxScrollExtent));
      _chained = true;
    } else if (n is ScrollEndNotification && _chained) {
      _chained = false;
      final page = pc.page ?? 0.0;
      final v = n.dragDetails?.primaryVelocity ?? 0.0;
      final int target = v < -300 ? page.ceil() : (v > 300 ? page.floor() : page.round());
      pc.animateToPage(
        target.clamp(0, 603),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    _measure();

    final ScrollPhysics physics = widget.isHorizontal
        ? const BouncingScrollPhysics()
        : (_canScroll ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics());

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: ListView(
        controller: _controller,
        physics: physics,
        children: widget.children,
      ),
    );
  }
}


// معلومات الحزب لصفحة من المصحف
class HizbPageInfo {
  final int hizb;       // رقم الحزب الذي تبدأ به الصفحة (1..60)
  final int segment;    // الربع الحالي داخل الحزب (0..3)
  final List<int> marks; // فهارس علامات الأرباع الواقعة داخل الصفحة (0..239)

  const HizbPageInfo({required this.hizb, required this.segment, required this.marks});
}

// ===========================================================================
// زخارف مشتركة (ميدالية، فاصل، خلفية)
// ===========================================================================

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

// ===========================================================================
// رسومات: كتاب رقم الصفحة، إطار الصفحة، ألوان اللوحات
// ===========================================================================

// رسم كتاب مفتوح: صفحتان بحافة علوية منحنية وانخفاض خفيف عند المنتصف، مع سماكة الأوراق أسفله.
// نصف الكتاب (الأيمن أو الأيسر) مظلَّل ليدل على جهة الصفحة الحالية.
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
