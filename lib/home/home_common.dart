import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// أدوات مشتركة للشاشة الرئيسية: ألوان الثيمات، الزخرفة، تأثير الظهور، الساعة الرقمية، والعدّاد التنازلي

class HomePalette {
  final Color overlay;     // طبقة فوق صورة الخلفية
  final Color pattern;     // لون الزخرفة الهندسية الباهتة
  final Color heroA;       // تدرج البطاقة الرئيسية
  final Color heroB;
  final Color gold;        // ذهبي للعناصر على الخلفيات الفاتحة/الداكنة
  final Color tileA;       // تدرج البلاطات
  final Color tileB;
  final Color text;
  final Color muted;

  const HomePalette({
    required this.overlay,
    required this.pattern,
    required this.heroA,
    required this.heroB,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  factory HomePalette.of(String theme) {
    switch (theme) {
      case 'dark':
        return const HomePalette(
          overlay: Color(0xEB101010),
          pattern: Color(0x14D4B24C),
          heroA: Color(0xFF2B2B2B),
          heroB: Color(0xFF141414),
          gold: Color(0xFFD4B24C),
          tileA: Color(0xFF262626),
          tileB: Color(0xFF1A1A1A),
          text: Color(0xFFF3ECDA),
          muted: Color(0xFFA8A08C),
        );
      case 'green':
        return const HomePalette(
          overlay: Color(0xDDDCEFE2),
          pattern: Color(0x262E7D4F),
          heroA: Color(0xFF1F6B27),
          heroB: Color(0xFF0B3010),
          gold: Color(0xFF8A6D1B),
          tileA: Color(0xFFDDF7E9),
          tileB: Color(0xFFA8E6C4),
          text: Color(0xFF0B3B26),
          muted: Color(0xFF3F6B55),
        );
      case 'colorful':
        return const HomePalette(
          overlay: Color(0xEB0F172A),
          pattern: Color(0x14FFD166),
          heroA: Color(0xFF1E3A8A),
          heroB: Color(0xFF0B1B4D),
          gold: Color(0xFFFFD166),
          tileA: Color(0xFF1E293B),
          tileB: Color(0xFF172033),
          text: Color(0xFFF1F5F9),
          muted: Color(0xFF94A3B8),
        );
      default:
        return const HomePalette(
          overlay: Color(0xDBF6EEDF),
          pattern: Color(0x1F8D6E63),
          heroA: Color(0xFF4E3B33),
          heroB: Color(0xFF2A1812),
          gold: Color(0xFFB88426),
          tileA: Color(0xFFFFFFFF),
          tileB: Color(0xFFF4EBDA),
          text: Color(0xFF2E1A16),
          muted: Color(0xFF7A6A5E),
        );
    }
  }
}

// ألوان ثابتة داخل البطاقة الرئيسية (خلفيتها داكنة في كل الثيمات)
const Color kHomeHeroGold = Color(0xFFFFD76A);
const Color kHomeHeroText = Color(0xFFFFF4D6);
const Color kHomeHeroMuted = Color(0xB3FFF4D6);

// زخرفة هندسية (نجوم ثمانية) باهتة تُرسم مرة واحدة خلف المحتوى
class HomeStarPatternPainter extends CustomPainter {
  final Color color;
  const HomeStarPatternPainter(this.color);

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
  bool shouldRepaint(covariant HomeStarPatternPainter oldDelegate) => oldDelegate.color != color;
}

// ظهور متدرج (تلاشٍ مع انزلاق خفيف) لأقسام الشاشة عند فتحها
class HomeReveal extends StatefulWidget {
  final int index;
  final Widget child;
  const HomeReveal({super.key, required this.index, required this.child});

  @override
  State<HomeReveal> createState() => _RevealState();
}

class _RevealState extends State<HomeReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  late final Animation<double> _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 90 * widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(_animation),
        child: widget.child,
      ),
    );
  }
}

// ساعة رقمية تحدّث نفسها كل ثانية دون إعادة بناء الشاشة كلها
class HomeLiveClock extends StatefulWidget {
  final TextStyle style;
  const HomeLiveClock({super.key, required this.style});

  @override
  State<HomeLiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<HomeLiveClock> {
  Timer? _timer;
  String _text = DateFormat('hh:mm:ss a', 'en').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final String s = DateFormat('hh:mm:ss a', 'en').format(DateTime.now());
      if (mounted && s != _text) setState(() => _text = s);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(_text, style: widget.style);
}

// عدّاد تنازلي إلى وقت الصلاة القادمة (HH:MM:SS)
class HomeCountdownText extends StatefulWidget {
  final DateTime target;
  final TextStyle style;
  final VoidCallback onReached;
  const HomeCountdownText({super.key, required this.target, required this.style, required this.onReached});

  @override
  State<HomeCountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<HomeCountdownText> {
  Timer? _timer;
  Duration _left = Duration.zero;
  bool _fired = false;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(covariant HomeCountdownText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _fired = false;
      _tick();
    }
  }

  void _tick() {
    final Duration d = widget.target.difference(DateTime.now());
    if (d.isNegative || d == Duration.zero) {
      if (!_fired) {
        _fired = true;
        widget.onReached();
      }
      if (mounted) setState(() => _left = Duration.zero);
      return;
    }
    if (mounted) setState(() => _left = d);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final int h = _left.inHours;
    final int m = _left.inMinutes.remainder(60);
    final int s = _left.inSeconds.remainder(60);
    return Text('${two(h)}:${two(m)}:${two(s)}', style: widget.style);
  }
}