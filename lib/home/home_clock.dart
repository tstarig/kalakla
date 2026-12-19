import 'dart:async';
import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// الساعة التناظرية (تصميمان) ونافذة الساعة العائمة

// ===========================================================================
// 🕰️ الساعة التناظرية الكلاسيكية الخيالية
// - التصميم 1: كلاسيكية فاخرة (أرقام رومانية، نقش غيلوش، عقارب مزخرفة)
// - التصميم 2: ليلة خيالية (سماء نجوم وهلال، أرقام عربية متوهجة، عقارب مضيئة)
// الثانية تنساب بسلاسة، واللمس على الساعة يبدّل بين التصميمين.
// ===========================================================================

class _ClockPalette {
  final Color dialCenter;
  final Color dialEdge;
  final Color numeral;
  final Color tick;
  final Color guilloche;
  final Color handFill;
  final Color handEdge;
  final Color secondHand;
  final Color accent;

  const _ClockPalette({
    required this.dialCenter,
    required this.dialEdge,
    required this.numeral,
    required this.tick,
    required this.guilloche,
    required this.handFill,
    required this.handEdge,
    required this.secondHand,
    required this.accent,
  });
}

_ClockPalette _clockPaletteFor(int style, String theme) {
  if (style == 2) {
    return const _ClockPalette(
      dialCenter: Color(0xFF2A3A86),
      dialEdge: Color(0xFF070B22),
      numeral: Color(0xFFFFE08A),
      tick: Color(0xFFFFD166),
      guilloche: Color(0x30A9B8FF),
      handFill: Color(0xFFFFD84D),
      handEdge: Color(0xFF7A5A00),
      secondHand: Color(0xFF7DE3FF),
      accent: Color(0xFFFFD166),
    );
  }
  switch (theme) {
    case 'dark':
      return const _ClockPalette(
        dialCenter: Color(0xFF2C2C2C),
        dialEdge: Color(0xFF0E0E0E),
        numeral: Color(0xFFE9CB6A),
        tick: Color(0xFFD4B24C),
        guilloche: Color(0x28D4B24C),
        handFill: Color(0xFFE9CB6A),
        handEdge: Color(0xFF6B4A0B),
        secondHand: Color(0xFFFF6B5B),
        accent: Color(0xFFD4B24C),
      );
    case 'green':
      return const _ClockPalette(
        dialCenter: Color(0xFF237A2D),
        dialEdge: Color(0xFF0B3010),
        numeral: Color(0xFFFFE9A8),
        tick: Color(0xFFE0C36A),
        guilloche: Color(0x28FFE9A8),
        handFill: Color(0xFFFFE9A8),
        handEdge: Color(0xFF5B4308),
        secondHand: Color(0xFFFFB74D),
        accent: Color(0xFFE0C36A),
      );
    case 'colorful':
      return const _ClockPalette(
        dialCenter: Color(0xFF24489F),
        dialEdge: Color(0xFF0B1B4D),
        numeral: Color(0xFFFFE08A),
        tick: Color(0xFFFFD166),
        guilloche: Color(0x28FFD166),
        handFill: Color(0xFFFFE08A),
        handEdge: Color(0xFF6B4A0B),
        secondHand: Color(0xFFFF7A7A),
        accent: Color(0xFFFFD166),
      );
    default:
    // كلاسيك: وجه عاجي وعقارب فولاذية زرقاء بحواف ذهبية
      return const _ClockPalette(
        dialCenter: Color(0xFFFFFBF0),
        dialEdge: Color(0xFFE6D5A8),
        numeral: Color(0xFF3A2416),
        tick: Color(0xFF5D4037),
        guilloche: Color(0x2AB88426),
        handFill: Color(0xFF1F2A44),
        handEdge: Color(0xFFD4AF37),
        secondHand: Color(0xFFC62828),
        accent: Color(0xFFB88426),
      );
  }
}

class _FantasyClockPainter extends CustomPainter {
  final int style; // 1 كلاسيكية، 2 ليلة خيالية
  final String theme;

  _FantasyClockPainter({required this.style, required this.theme, required Listenable repaint}) : super(repaint: repaint);

  // الطبقة الثابتة (إطار + وجه + نقش + تدريج + أرقام) تُرسم مرة واحدة وتُعاد بعدها
  static final Map<String, ui.Picture> _staticCache = {};
  static final Map<String, TextPainter> _textCache = {};

  static TextPainter _text(String text, double size, Color color, String family, {bool bold = true}) {
    final String key = '$text|$size|${color.toARGB32()}|$family|$bold';
    return _textCache.putIfAbsent(key, () {
      return TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: color,
            fontSize: size,
            fontWeight: bold ? FontWeight.bold : FontWeight.w500,
            fontFamily: family,
            height: 1.0,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
    });
  }

  static void _drawText(Canvas canvas, String text, Offset center, double size, Color color, String family, {bool bold = true}) {
    final TextPainter tp = _text(text, size, color, family, bold: bold);
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  static Offset _polar(Offset c, double radius, double angleRad) {
    return Offset(c.dx + radius * math.sin(angleRad), c.dy - radius * math.cos(angleRad));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final _ClockPalette pal = _clockPaletteFor(style, theme);
    final Offset c = size.center(Offset.zero);
    final double r = math.min(size.width, size.height) / 2;
    final double faceR = r * 0.86;
    final DateTime now = DateTime.now();

    // الطبقة الثابتة
    final String key = '$style|$theme|${size.width.round()}';
    final ui.Picture picture = _staticCache.putIfAbsent(key, () {
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas rec = Canvas(recorder);
      _paintStatic(rec, size, pal);
      return recorder.endRecording();
    });
    canvas.drawPicture(picture);

    // نجوم تتلألأ في التصميم الليلي
    if (style == 2) {
      _paintTwinkles(canvas, c, faceR, pal, now);
    }

    // نافذة التاريخ (اليوم من الشهر)
    _paintDateWindow(canvas, c, faceR, pal, now);

    // العقارب
    _paintHands(canvas, c, faceR, pal, now);
  }

  // ------------------------------------------------------------------
  // الطبقة الثابتة
  // ------------------------------------------------------------------
  void _paintStatic(Canvas canvas, Size size, _ClockPalette pal) {
    final Offset c = size.center(Offset.zero);
    final double r = math.min(size.width, size.height) / 2;
    final double faceR = r * 0.86;

    _paintBezel(canvas, c, r);
    _paintFace(canvas, c, faceR, pal);
    if (style == 2) _paintNightSky(canvas, c, faceR, pal);
    _paintGuilloche(canvas, c, faceR, pal);
    _paintTrack(canvas, c, faceR, pal);
    _paintNumerals(canvas, c, faceR, pal);
    _paintEmblem(canvas, c, faceR, pal);
  }

  void _paintBezel(Canvas canvas, Offset c, double r) {
    final Rect rect = Rect.fromCircle(center: c, radius: r);

    canvas.drawCircle(
      c.translate(0, r * 0.035),
      r,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const SweepGradient(
          colors: [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFD4AF37), Color(0xFFFFF3C4)],
        ).createShader(rect),
    );

    final Paint engraved = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0xFF6B4A0B).withValues(alpha: 0.65);
    canvas.drawCircle(c, r * 0.985, engraved);
    canvas.drawCircle(c, r * 0.905, engraved);

    // أخدود داخلي يعطي عمقاً
    canvas.drawCircle(
      c,
      r * 0.885,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.035
        ..color = const Color(0xFF3E2A12).withValues(alpha: 0.55),
    );

    // لآلئ على الإطار
    for (int i = 0; i < 24; i++) {
      final double a = i * math.pi / 12;
      final Offset pos = _polar(c, r * 0.945, a);
      final double pr = (i % 2 == 0) ? r * 0.028 : r * 0.015;
      canvas.drawCircle(
        pos,
        pr,
        Paint()
          ..shader = const RadialGradient(colors: [Colors.white, Color(0xFFE8C96A)])
              .createShader(Rect.fromCircle(center: pos, radius: pr)),
      );
    }
  }

  void _paintFace(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    canvas.drawCircle(
      c,
      faceR,
      Paint()
        ..shader = RadialGradient(colors: [pal.dialCenter, pal.dialEdge], radius: 1.0)
            .createShader(Rect.fromCircle(center: c, radius: faceR)),
    );
    canvas.drawCircle(
      c,
      faceR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = pal.accent.withValues(alpha: 0.85),
    );
  }

  // سماء ليلية: سديم وهلال ونجوم
  void _paintNightSky(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: faceR - 1)));

    canvas.drawCircle(
      c.translate(-faceR * 0.35, faceR * 0.30),
      faceR * 0.55,
      Paint()
        ..color = const Color(0x553B1F6B)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    canvas.drawCircle(
      c.translate(faceR * 0.38, -faceR * 0.28),
      faceR * 0.45,
      Paint()
        ..color = const Color(0x4426B5D6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    );

    final math.Random rnd = math.Random(7);
    for (int i = 0; i < 70; i++) {
      final double rr = faceR * math.sqrt(rnd.nextDouble()) * 0.96;
      final double a = rnd.nextDouble() * math.pi * 2;
      final double s = 0.5 + rnd.nextDouble() * 1.3;
      final double al = 0.35 + rnd.nextDouble() * 0.6;
      canvas.drawCircle(
        Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a)),
        s,
        Paint()..color = Colors.white.withValues(alpha: al),
      );
    }

    // هلال ذهبي متوهج في الأعلى
    final Offset moonC = c.translate(0, -faceR * 0.43);
    final double mr = faceR * 0.12;
    canvas.drawCircle(
      moonC,
      mr * 1.25,
      Paint()
        ..color = const Color(0x66FFD166)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    final Path moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: moonC, radius: mr)),
      Path()..addOval(Rect.fromCircle(center: moonC.translate(mr * 0.42, -mr * 0.12), radius: mr * 0.86)),
    );
    canvas.drawPath(moon, Paint()..color = const Color(0xFFFFE08A));
    // نجمة صغيرة بجانب الهلال
    _drawStar4(canvas, moonC.translate(mr * 1.35, -mr * 0.15), mr * 0.42, Paint()..color = const Color(0xFFFFF3C4));

    canvas.restore();
  }

  void _drawStar4(Canvas canvas, Offset c, double r, Paint paint) {
    final Path p = Path();
    for (int i = 0; i < 8; i++) {
      final double a = i * math.pi / 4;
      final double rad = (i % 2 == 0) ? r : r * 0.32;
      final Offset v = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
      if (i == 0) {
        p.moveTo(v.dx, v.dy);
      } else {
        p.lineTo(v.dx, v.dy);
      }
    }
    p.close();
    canvas.drawPath(p, paint);
  }

  // نقش غيلوش: وردة من أشكال إهليلجية متقاطعة
  void _paintGuilloche(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = pal.guilloche;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    const int petals = 18;
    for (int k = 0; k < petals; k++) {
      canvas.save();
      canvas.rotate(k * math.pi / petals);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: faceR * 1.46, height: faceR * 0.52), line);
      canvas.restore();
    }
    for (int k = 0; k < 12; k++) {
      canvas.save();
      canvas.rotate(k * math.pi / 12);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: faceR * 0.86, height: faceR * 0.30), line);
      canvas.restore();
    }
    canvas.restore();

    canvas.drawCircle(c, faceR * 0.62, line);
    canvas.drawCircle(c, faceR * 0.30, line);
  }

  void _paintTrack(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = pal.tick.withValues(alpha: 0.55);
    canvas.drawCircle(c, faceR * 0.94, ring);
    canvas.drawCircle(c, faceR * 0.885, ring);

    final Paint tick = Paint()..strokeCap = StrokeCap.round;
    for (int i = 0; i < 60; i++) {
      final double a = i * math.pi / 30;
      final bool hour = i % 5 == 0;
      tick
        ..strokeWidth = hour ? 2.4 : 1.0
        ..color = (hour ? pal.accent : pal.tick).withValues(alpha: hour ? 1.0 : 0.6);
      final double len = hour ? faceR * 0.075 : faceR * 0.035;
      canvas.drawLine(_polar(c, faceR * 0.94, a), _polar(c, faceR * 0.94 - len, a), tick);
    }
  }

  void _paintNumerals(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    const List<String> roman = ['XII', 'I', 'II', 'III', 'IIII', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI'];
    const List<String> arabic = ['١٢', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩', '١٠', '١١'];

    for (int i = 0; i < 12; i++) {
      final Offset pos = _polar(c, faceR * 0.72, i * math.pi / 6);
      if (style == 2) {
        _drawText(canvas, arabic[i], pos, faceR * 0.17, pal.numeral, 'ScheherazadeBold');
      } else {
        _drawText(canvas, roman[i], pos, faceR * 0.135, pal.numeral, 'serif');
      }
    }
  }

  void _paintEmblem(Canvas canvas, Offset c, double faceR, _ClockPalette pal) {
    if (style == 1) {
      _drawText(canvas, 'نُورُ الْهُدَى', c.translate(0, -faceR * 0.36), faceR * 0.105, pal.accent, 'Zakhrfa');
      // زخرفة صغيرة أسفل المركز
      _drawText(canvas, '۞', c.translate(0, faceR * 0.40), faceR * 0.15, pal.accent.withValues(alpha: 0.85), 'HafsUthmanic');
    } else {
      _drawText(canvas, '۞', c.translate(0, faceR * 0.42), faceR * 0.15, pal.accent.withValues(alpha: 0.9), 'HafsUthmanic');
    }
  }

  // ------------------------------------------------------------------
  // الطبقة المتحركة
  // ------------------------------------------------------------------
  void _paintTwinkles(Canvas canvas, Offset c, double faceR, _ClockPalette pal, DateTime now) {
    final double t = now.millisecondsSinceEpoch / 1000.0;
    final math.Random rnd = math.Random(21);
    for (int i = 0; i < 14; i++) {
      final double rr = faceR * math.sqrt(rnd.nextDouble()) * 0.9;
      final double a = rnd.nextDouble() * math.pi * 2;
      final double phase = rnd.nextDouble() * 6.28;
      final double glow = 0.5 + 0.5 * math.sin(t * 1.6 + phase);
      final Offset pos = Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a));
      _drawStar4(canvas, pos, 1.6 + glow * 2.4, Paint()..color = Colors.white.withValues(alpha: 0.25 + glow * 0.7));
    }
  }

  void _paintDateWindow(Canvas canvas, Offset c, double faceR, _ClockPalette pal, DateTime now) {
    final Offset wc = c.translate(faceR * 0.47, 0);
    final Rect rect = Rect.fromCenter(center: wc, width: faceR * 0.25, height: faceR * 0.17);
    final RRect rr = RRect.fromRectAndRadius(rect, Radius.circular(faceR * 0.03));
    canvas.drawRRect(rr, Paint()..color = (style == 1 ? Colors.white : const Color(0xFF0B1230)).withValues(alpha: 0.88));
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = pal.accent,
    );
    _drawText(canvas, '${now.day}', wc, faceR * 0.105, style == 1 ? const Color(0xFF3A2416) : const Color(0xFFFFE08A), 'KSARegularBold');
  }

  void _paintHands(Canvas canvas, Offset c, double faceR, _ClockPalette pal, DateTime now) {
    final double sec = now.second + now.millisecond / 1000.0;
    final double min = now.minute + sec / 60.0;
    final double hour = (now.hour % 12) + min / 60.0;

    final double hourAngle = hour * math.pi / 6;
    final double minAngle = min * math.pi / 30;
    final double secAngle = sec * math.pi / 30;

    _drawHand(canvas, c, _hourHandPath(faceR), hourAngle, pal, glow: style == 2, ring: true, ringAt: -faceR * 0.31);
    _drawHand(canvas, c, _minuteHandPath(faceR), minAngle, pal, glow: style == 2, ring: false, ringAt: 0);

    // عقرب الثواني
    final Paint secPaint = Paint()
      ..color = pal.secondHand
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.translate(c.dx + 1.5, c.dy + 2.5);
    canvas.rotate(secAngle);
    canvas.drawLine(Offset(0, faceR * 0.2), Offset(0, -faceR * 0.88), Paint()..color = Colors.black.withValues(alpha: 0.25)..strokeWidth = 1.6..strokeCap = StrokeCap.round);
    canvas.restore();

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(secAngle);
    if (style == 2) {
      canvas.drawLine(
        Offset(0, faceR * 0.2),
        Offset(0, -faceR * 0.88),
        Paint()
          ..color = pal.secondHand.withValues(alpha: 0.55)
          ..strokeWidth = 4
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    canvas.drawLine(Offset(0, faceR * 0.2), Offset(0, -faceR * 0.88), secPaint);
    canvas.drawCircle(Offset(0, -faceR * 0.70), faceR * 0.032, Paint()..color = pal.secondHand);
    canvas.drawCircle(Offset(0, -faceR * 0.70), faceR * 0.014, Paint()..color = pal.dialCenter);
    canvas.drawCircle(Offset(0, faceR * 0.2), faceR * 0.04, Paint()..color = pal.secondHand);
    canvas.restore();

    // غطاء المركز
    final Rect capRect = Rect.fromCircle(center: c, radius: faceR * 0.065);
    canvas.drawCircle(
      c,
      faceR * 0.065,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF3C4), Color(0xFFB8860B), Color(0xFF6B4A0B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(capRect),
    );
    canvas.drawCircle(c, faceR * 0.026, Paint()..color = const Color(0xFF2E1A16));
  }

  Path _hourHandPath(double faceR) {
    final double r = faceR;
    return Path()
      ..moveTo(0, -0.52 * r)
      ..cubicTo(0.085 * r, -0.40 * r, 0.085 * r, -0.28 * r, 0.032 * r, -0.21 * r)
      ..lineTo(0.022 * r, 0)
      ..lineTo(0.034 * r, 0.13 * r)
      ..lineTo(-0.034 * r, 0.13 * r)
      ..lineTo(-0.022 * r, 0)
      ..lineTo(-0.032 * r, -0.21 * r)
      ..cubicTo(-0.085 * r, -0.28 * r, -0.085 * r, -0.40 * r, 0, -0.52 * r)
      ..close();
  }

  Path _minuteHandPath(double faceR) {
    final double r = faceR;
    return Path()
      ..moveTo(0, -0.80 * r)
      ..lineTo(0.034 * r, -0.62 * r)
      ..lineTo(0.016 * r, -0.54 * r)
      ..lineTo(0.030 * r, -0.42 * r)
      ..lineTo(0.020 * r, 0)
      ..lineTo(0.028 * r, 0.17 * r)
      ..lineTo(-0.028 * r, 0.17 * r)
      ..lineTo(-0.020 * r, 0)
      ..lineTo(-0.030 * r, -0.42 * r)
      ..lineTo(-0.016 * r, -0.54 * r)
      ..lineTo(-0.034 * r, -0.62 * r)
      ..close();
  }

  void _drawHand(Canvas canvas, Offset c, Path path, double angle, _ClockPalette pal,
      {required bool glow, required bool ring, required double ringAt}) {
    // الظل
    canvas.save();
    canvas.translate(c.dx + 2.5, c.dy + 3.5);
    canvas.rotate(angle);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.restore();

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);

    if (glow) {
      canvas.drawPath(
        path,
        Paint()
          ..color = pal.handFill.withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }

    canvas.drawPath(path, Paint()..color = pal.handFill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeJoin = StrokeJoin.round
        ..color = pal.handEdge,
    );

    if (ring) {
      canvas.drawCircle(
        Offset(0, ringAt),
        6.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = style == 1 ? pal.handEdge : const Color(0xFF7A5A00),
      );
      canvas.drawCircle(Offset(0, ringAt), 2.2, Paint()..color = style == 1 ? pal.handEdge : const Color(0xFF7A5A00));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FantasyClockPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.theme != theme;
}

// ===========================================================================
// نافذة الساعة: بطاقة فاخرة، واللمس على الساعة يبدّل تصميمها
// ===========================================================================
class FloatingClockDialogContent extends StatefulWidget {
  final String initialStyle;
  final int clockVariant;

  const FloatingClockDialogContent({super.key, required this.initialStyle, this.clockVariant = 1});

  @override
  State<FloatingClockDialogContent> createState() => _FloatingClockDialogContentState();
}

class _FloatingClockDialogContentState extends State<FloatingClockDialogContent> with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  late Timer _dialogTimer;
  String _theme = 'classic';
  late int _variant;

  @override
  void initState() {
    super.initState();
    _variant = widget.clockVariant == 2 ? 2 : 1;
    _loadTheme();
    // محرك رسم مستمر لانسياب عقرب الثواني
    _ticker = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
    _dialogTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _theme = prefs.getString('app_theme') ?? 'classic');
  }

  @override
  void dispose() {
    _dialogTimer.cancel();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;

    Color cardA;
    Color cardB;
    Color gold;
    Color textColor;
    switch (_theme) {
      case 'dark':
        cardA = const Color(0xFF262626);
        cardB = const Color(0xFF141414);
        gold = const Color(0xFFD4B24C);
        textColor = const Color(0xFFF3ECDA);
        break;
      case 'green':
        cardA = const Color(0xFFFFFFFF);
        cardB = const Color(0xFFDCEEDD);
        gold = const Color(0xFF9A7B16);
        textColor = const Color(0xFF1B3A1F);
        break;
      case 'colorful':
        cardA = const Color(0xFF1E293B);
        cardB = const Color(0xFF111A2E);
        gold = const Color(0xFFFFD166);
        textColor = const Color(0xFFF1F5F9);
        break;
      default:
        cardA = const Color(0xFFFFFFFF);
        cardB = const Color(0xFFF4EBDA);
        gold = const Color(0xFFB88426);
        textColor = const Color(0xFF2E1A16);
    }

    const Map<String, String> allahuAkbarMap = {
      'ar': '✨ الله أكبر ✨',
      'en': '✨ Allahu Akbar ✨',
      'fr': '✨ Allahu Akbar ✨',
      'hi': '✨ अल्लाहु अकबर ✨',
    };
    const Map<String, String> hintMap = {
      'ar': 'المس الساعة لتبديل شكلها',
      'en': 'Tap the clock to switch its style',
      'fr': 'Touchez l\'horloge pour changer de style',
      'hi': 'शैली बदलने के लिए घड़ी को छुएँ',
    };

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [cardA, cardB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: gold.withValues(alpha: 0.8), width: 1.6),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 18, offset: Offset(0, 8))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ).createShader(bounds),
                child: Text(
                  allahuAkbarMap[lang] ?? allahuAkbarMap['ar']!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    fontFamily: 'KSARegularBold',
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _variant = _variant == 1 ? 2 : 1),
                child: SizedBox(
                  width: 290,
                  height: 290,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _FantasyClockPainter(style: _variant, theme: _theme, repaint: _ticker),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                DateTime.now().toIso8601String().substring(11, 19),
                style: TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'KSAfont1', letterSpacing: 1.5),
              ),
              const SizedBox(height: 6),
              Text(
                hintMap[lang] ?? hintMap['ar']!,
                textAlign: TextAlign.center,
                style: TextStyle(color: textColor.withValues(alpha: 0.6), fontSize: 11.5, fontFamily: 'KSARegularBold'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}