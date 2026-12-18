import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'dart:async';
import 'dart:math' as math;

// ===========================================================================
// شاشة القبلة: بوصلة بقرص يدور مع اتجاه الهاتف، وعلامة الكعبة على حافة القرص،
// وإشعار اهتزازي ولون أخضر عند تطابق الهاتف مع اتجاه القبلة.
// ===========================================================================

class _QbPalette {
  final Color bg;
  final Color overlay;
  final Color pattern;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const _QbPalette({
    required this.bg,
    required this.overlay,
    required this.pattern,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  static _QbPalette of(String theme) {
    switch (theme) {
      case 'dark':
        return const _QbPalette(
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
        return const _QbPalette(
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
        return const _QbPalette(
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
        return const _QbPalette(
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

const Color _qbOnGold = Color(0xFF3E2A12);
const Color _qbGreen = Color(0xFF2E9E57);

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  String _cityName = "الرياض";
  double _qiblaAngle = 0.0;
  double _currentHeading = 0.0;
  double _distanceKm = 0.0;
  bool _isLoading = true;
  bool _hasCompass = true;
  bool _aligned = false;
  String _currentTheme = 'classic';
  String _lang = 'ar';
  StreamSubscription<CompassEvent>? _compassSubscription;

  // مخزن نصوص مرسومة (حتى لا تُنشأ من جديد مع كل حركة للبوصلة)
  final Map<String, TextPainter> _tpCache = {};

  // 🌟 اسم الخط الموحّد للواجهة
  static const String _uiFont = 'KSARegularBold';

  // 🌟 قاموس ترجمة شاشة القبلة للغات الأربع
  static const Map<String, Map<String, String>> _qiblaDict = {
    'ar': {
      'title': 'اتجاه القبلة في {city}',
      'qibla': 'القبلة',
      'compass_error': '⚠️ تعذر قراءة حساس البوصلة في هذا الجهاز.',
      'north': 'شمال',
      'south': 'جنوب',
      'east': 'شرق',
      'west': 'غرب',
      'kaaba': 'الكعبة',
      'qibla_angle': 'زاوية القبلة',
      'phone_heading': 'اتجاه هاتفك',
      'distance': 'المسافة إلى الكعبة',
      'km': 'كم',
      'aligned': 'أنت الآن متجه نحو القبلة',
      'turn_hint': 'أدر هاتفك حتى تصل علامة الكعبة إلى المؤشر في الأعلى',
      'calibrate': 'إن بدت القراءة غير دقيقة، حرّك هاتفك في الهواء على شكل ٨ لمعايرة البوصلة.',
    },
    'en': {
      'title': 'Qibla direction in {city}',
      'qibla': 'Qibla',
      'compass_error': '⚠️ Compass sensor cannot be read on this device.',
      'north': 'North',
      'south': 'South',
      'east': 'East',
      'west': 'West',
      'kaaba': 'Kaaba',
      'qibla_angle': 'Qibla angle',
      'phone_heading': 'Phone heading',
      'distance': 'Distance to Kaaba',
      'km': 'km',
      'aligned': 'You are facing the Qibla',
      'turn_hint': 'Turn your phone until the Kaaba mark reaches the pointer at the top',
      'calibrate': 'If the reading seems off, wave your phone in a figure-8 to calibrate the compass.',
    },
    'fr': {
      'title': 'Direction de la Qibla à {city}',
      'qibla': 'Qibla',
      'compass_error': '⚠️ Impossible de lire le capteur de la boussole.',
      'north': 'Nord',
      'south': 'Sud',
      'east': 'Est',
      'west': 'Ouest',
      'kaaba': 'Kaaba',
      'qibla_angle': 'Angle de la Qibla',
      'phone_heading': 'Cap du téléphone',
      'distance': 'Distance jusqu\'à la Kaaba',
      'km': 'km',
      'aligned': 'Vous faites face à la Qibla',
      'turn_hint': 'Tournez votre téléphone jusqu\'à ce que le repère de la Kaaba atteigne l\'index en haut',
      'calibrate': 'Si la lecture semble imprécise, dessinez un 8 avec votre téléphone pour calibrer la boussole.',
    },
    'hi': {
      'title': '{city} में क़िबला दिशा',
      'qibla': 'क़िबला',
      'compass_error': '⚠️ इस डिवाइस में कंपास सेंसर नहीं पढ़ा जा सकता।',
      'north': 'उत्तर',
      'south': 'दक्षिण',
      'east': 'पूर्व',
      'west': 'पश्चिम',
      'kaaba': 'काबा',
      'qibla_angle': 'क़िबला कोण',
      'phone_heading': 'फ़ोन की दिशा',
      'distance': 'काबा तक दूरी',
      'km': 'किमी',
      'aligned': 'आप क़िबला की ओर हैं',
      'turn_hint': 'फ़ोन को तब तक घुमाएँ जब तक काबा का निशान ऊपर के सूचक तक न पहुँच जाए',
      'calibrate': 'यदि रीडिंग ठीक न लगे, तो फ़ोन को हवा में 8 के आकार में घुमाकर कंपास कैलिब्रेट करें।',
    },
  };

  @override
  void initState() {
    super.initState();
    _initializeCompass();
  }

  Future<void> _initializeCompass() async {
    final prefs = await SharedPreferences.getInstance();
    String city = prefs.getString('selectedCity') ?? "الرياض";
    double lat = prefs.getDouble('latitude') ?? 24.7136;
    double lng = prefs.getDouble('longitude') ?? 46.6753;
    String theme = prefs.getString('app_theme') ?? 'classic';
    String lang = prefs.getString('selected_language') ?? 'ar';

    const double kaabaLat = 21.4225;
    const double kaabaLng = 39.8262;

    double phi1 = lat * (math.pi / 180.0);
    double phi2 = kaabaLat * (math.pi / 180.0);
    double deltaLambda = (kaabaLng - lng) * (math.pi / 180.0);

    double y = math.sin(deltaLambda) * math.cos(phi2);
    double x = math.cos(phi1) * math.sin(phi2) - math.sin(phi1) * math.cos(phi2) * math.cos(deltaLambda);

    double theta = math.atan2(y, x);
    double qibla = (theta * (180.0 / math.pi) + 360.0) % 360.0;

    // المسافة بين الموقع والكعبة (هافرساين) بالكيلومتر
    const double earthRadiusKm = 6371.0;
    final double dLat = phi2 - phi1;
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(phi1) * math.cos(phi2) * math.sin(deltaLambda / 2) * math.sin(deltaLambda / 2);
    final double distance = 2 * earthRadiusKm * math.asin(math.sqrt(a));

    if (mounted) {
      setState(() {
        _cityName = city;
        _qiblaAngle = qibla;
        _distanceKm = distance;
        _currentTheme = theme;
        _lang = lang;
        _isLoading = false;
      });
    }

    try {
      // 🌟 التقاط الـ Stream بمتغير أولاً لنتحقق صراحة لو رجع null
      // (يحصل لو الجهاز ما فيه حساس بوصلة أصلاً).
      final Stream<CompassEvent>? compassStream = FlutterCompass.events;

      if (compassStream == null) {
        if (mounted) {
          setState(() {
            _hasCompass = false;
          });
        }
        return;
      }

      _compassSubscription = compassStream.listen((event) {
        if (event.heading != null && mounted) {
          final double newHeading = _lerpAngle(_currentHeading, event.heading!, 0.15);
          final bool nowAligned = _angleDiff(_qiblaAngle, newHeading).abs() <= 3.0;
          if (nowAligned && !_aligned) {
            HapticFeedback.mediumImpact();
          }
          setState(() {
            _hasCompass = true;
            _currentHeading = newHeading;
            _aligned = nowAligned;
          });
        }
      }, onError: (e) {
        if (mounted) {
          setState(() {
            _hasCompass = false;
          });
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasCompass = false;
        });
      }
    }
  }

  // الفرق بين زاويتين في المجال [-180, 180]
  double _angleDiff(double a, double b) {
    double diff = (a - b) % 360;
    if (diff > 180) diff -= 360;
    return diff;
  }

  double _lerpAngle(double a, double b, double t) {
    double diff = (b - a) % 360;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return (a + diff * t) % 360;
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // أدوات مساعدة
  // ---------------------------------------------------------------------------

  String _digits(String s) {
    if (_lang != 'ar') return s;
    const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s.split('').map((String ch) {
      final int? d = int.tryParse(ch);
      return d == null ? ch : ar[d];
    }).join();
  }

  String _groupThousands(int n) {
    final String s = n.toString();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
      out.write(s[i]);
    }
    return out.toString();
  }

  TextPainter _tp(String text, Color color, double size, {bool bold = true}) {
    final String key = '$text|${color.toARGB32()}|$size|$bold';
    return _tpCache.putIfAbsent(key, () {
      return TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: color,
            fontSize: size,
            fontWeight: bold ? FontWeight.bold : FontWeight.w600,
            fontFamily: _uiFont,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    });
  }

  // ---------------------------------------------------------------------------
  // الواجهة
  // ---------------------------------------------------------------------------

  Widget _buildHeader(_QbPalette p, Map<String, String> t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Column(
        children: [
          Row(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pop(context),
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
                      t['qibla']!,
                      style: const TextStyle(
                        fontFamily: 'Zakhrfa',
                        fontSize: 30,
                        color: Colors.white,
                        shadows: [Shadow(color: Color(0x55000000), offset: Offset(0, 2), blurRadius: 3)],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 44),
            ],
          ),
          const SizedBox(height: 4),
          Row(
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
          ),
        ],
      ),
    );
  }

  Widget _cityPill(_QbPalette p, Map<String, String> t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [p.tileA, p.tileB]),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on_rounded, size: 18, color: p.gold),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              t['title']!.replaceAll('{city}', _cityName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: _uiFont, fontSize: 13, fontWeight: FontWeight.bold, color: p.text),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBanner(_QbPalette p, Map<String, String> t) {
    final bool ok = _hasCompass && _aligned;
    final Color color = !_hasCompass ? const Color(0xFFD64545) : (ok ? _qbGreen : p.gold);
    final IconData icon = !_hasCompass ? Icons.error_outline_rounded : (ok ? Icons.check_circle_rounded : Icons.screen_rotation_rounded);
    final String text = !_hasCompass ? t['compass_error']! : (ok ? t['aligned']! : t['turn_hint']!);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.2),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontFamily: _uiFont, fontSize: 12.5, fontWeight: FontWeight.bold, color: ok ? _qbGreen : p.text, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(_QbPalette p, IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.2),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), offset: const Offset(0, 3), blurRadius: 8)],
        ),
        child: Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(icon, size: 18, color: _qbOnGold),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(fontFamily: _uiFont, fontSize: 17, fontWeight: FontWeight.bold, color: p.gold),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: _uiFont, fontSize: 10.5, color: p.muted, height: 1.3),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _QbPalette p = _QbPalette.of(_currentTheme);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: p.bg,
        body: Center(child: CircularProgressIndicator(color: p.gold)),
      );
    }

    final Map<String, String> t = _qiblaDict[_lang] ?? _qiblaDict['ar']!;
    final double heading = _currentHeading % 360;

    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
          Positioned.fill(child: Container(color: p.overlay)),
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(child: CustomPaint(painter: _QbStarPainter(p.pattern))),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(p, t),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                    child: Column(
                      children: [
                        _cityPill(p, t),
                        const SizedBox(height: 14),
                        _statusBanner(p, t),
                        const SizedBox(height: 18),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final double side = math.min(constraints.maxWidth, 360.0);
                            return SizedBox(
                              width: side,
                              height: side,
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  painter: _QiblaDialPainter(
                                    heading: heading,
                                    qibla: _qiblaAngle,
                                    aligned: _aligned && _hasCompass,
                                    p: p,
                                    t: t,
                                    tp: _tp,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _infoTile(p, Icons.explore_rounded, t['qibla_angle']!, _digits("${_qiblaAngle.toStringAsFixed(1)}°")),
                            const SizedBox(width: 10),
                            _infoTile(p, Icons.screen_rotation_rounded, t['phone_heading']!, _digits("${heading.toStringAsFixed(1)}°")),
                            const SizedBox(width: 10),
                            _infoTile(
                              p,
                              Icons.route_rounded,
                              t['distance']!,
                              _digits("${_groupThousands(_distanceKm.round())} ${t['km']}"),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.gold.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.info_outline_rounded, color: p.gold, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  t['calibrate']!,
                                  style: TextStyle(fontFamily: _uiFont, fontSize: 11.5, color: p.muted, height: 1.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// رسم قرص البوصلة: حافة ذهبية، تدريج الدرجات، حروف الجهات، إبرة القبلة وعلامة الكعبة.
// القرص يدور بعكس اتجاه الهاتف، فيبقى الشمال على القرص نحو الشمال الحقيقي،
// وعلامة الكعبة ثابتة على القرص عند زاوية القبلة.
// ===========================================================================
class _QiblaDialPainter extends CustomPainter {
  final double heading;
  final double qibla;
  final bool aligned;
  final _QbPalette p;
  final Map<String, String> t;
  final TextPainter Function(String text, Color color, double size, {bool bold}) tp;

  const _QiblaDialPainter({
    required this.heading,
    required this.qibla,
    required this.aligned,
    required this.p,
    required this.t,
    required this.tp,
  });

  // موضع نقطة على دائرة بنصف قطر r عند زاوية (بالدرجات) تقاس من الأعلى مع عقارب الساعة
  Offset _at(Offset c, double r, double deg) {
    final double a = deg * math.pi / 180.0;
    return Offset(c.dx + r * math.sin(a), c.dy - r * math.cos(a));
  }

  void _drawText(Canvas canvas, String text, Offset center, Color color, double size, {bool bold = true}) {
    final TextPainter painter = tp(text, color, size, bold: bold);
    painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = math.min(size.width, size.height) / 2 - 14;
    final Rect bezelRect = Rect.fromCircle(center: c, radius: r);

    // توهج أخضر عند التطابق
    if (aligned) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = _qbGreen.withValues(alpha: 0.38)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }

    // ظل القرص
    canvas.drawCircle(
      c.translate(0, 5),
      r,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // الحافة الذهبية
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const SweepGradient(
          colors: [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFD4AF37), Color(0xFFFFF3C4)],
        ).createShader(bezelRect),
    );

    // وجه القرص
    final double faceR = r - 15;
    canvas.drawCircle(
      c,
      faceR,
      Paint()
        ..shader = RadialGradient(
          colors: [p.tileA, p.tileB],
          radius: 0.95,
        ).createShader(Rect.fromCircle(center: c, radius: faceR)),
    );
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = p.gold.withValues(alpha: 0.8)
      ..strokeWidth = 1.2;
    canvas.drawCircle(c, faceR, ring);
    canvas.drawCircle(c, faceR - 46, ring..color = p.gold.withValues(alpha: 0.28));
    canvas.drawCircle(c, faceR - 92, ring..color = p.gold.withValues(alpha: 0.16));

    // نجمة ثمانية باهتة في وسط القرص (تدور معه)
    final Paint starPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = p.gold.withValues(alpha: 0.18)
      ..strokeWidth = 1.0;
    for (final double rot in const [0.0, 45.0]) {
      final Path star = Path();
      for (int i = 0; i < 4; i++) {
        final Offset v = _at(c, (faceR - 46) * 1.05, -heading + rot + 45 + i * 90);
        if (i == 0) {
          star.moveTo(v.dx, v.dy);
        } else {
          star.lineTo(v.dx, v.dy);
        }
      }
      star.close();
      canvas.drawPath(star, starPaint);
    }

    // تدريج الدرجات
    final Paint tick = Paint()..strokeCap = StrokeCap.round;
    for (int deg = 0; deg < 360; deg += 5) {
      final double screenDeg = deg - heading;
      double len;
      double width;
      double alpha;
      if (deg % 90 == 0) {
        len = 16;
        width = 2.4;
        alpha = 1.0;
      } else if (deg % 30 == 0) {
        len = 13;
        width = 1.8;
        alpha = 0.9;
      } else if (deg % 10 == 0) {
        len = 9;
        width = 1.2;
        alpha = 0.6;
      } else {
        len = 5;
        width = 1.0;
        alpha = 0.4;
      }
      tick
        ..strokeWidth = width
        ..color = (deg == 0 ? const Color(0xFFD64545) : p.gold).withValues(alpha: alpha);
      canvas.drawLine(_at(c, faceR - 4, screenDeg), _at(c, faceR - 4 - len, screenDeg), tick);
    }

    // حروف الجهات وأرقام الدرجات
    final double labelR = faceR - 36;
    final List<(double, String)> cardinals = [
      (0, t['north']!),
      (90, t['east']!),
      (180, t['south']!),
      (270, t['west']!),
    ];
    for (final (double, String) cd in cardinals) {
      final Color col = cd.$1 == 0 ? const Color(0xFFD64545) : p.gold;
      _drawText(canvas, cd.$2, _at(c, labelR, cd.$1 - heading), col, 13);
    }
    for (int deg = 30; deg < 360; deg += 30) {
      if (deg % 90 == 0) continue;
      _drawText(canvas, '$deg', _at(c, labelR, deg - heading), p.muted, 10, bold: false);
    }

    // إبرة القبلة (معيّن ذهبي من المركز نحو علامة الكعبة)
    final double qDeg = qibla - heading;
    final double qa = qDeg * math.pi / 180.0;
    final Offset dir = Offset(math.sin(qa), -math.cos(qa));
    final Offset perp = Offset(math.cos(qa), math.sin(qa));
    final Offset tip = c + dir * (faceR - 52);
    final Offset right = c + dir * (faceR * 0.14) + perp * 11;
    final Offset left = c + dir * (faceR * 0.14) - perp * 11;
    final Offset tail = c - dir * (faceR * 0.24);

    final Path needle = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(tail.dx, tail.dy)
      ..lineTo(left.dx, left.dy)
      ..close();
    canvas.drawPath(
      needle,
      Paint()
        ..shader = LinearGradient(
          colors: aligned
              ? const [Color(0xFF7FE0A0), _qbGreen]
              : const [Color(0xFFFFE082), Color(0xFFB8860B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(bezelRect),
    );
    canvas.drawPath(
      needle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.black.withValues(alpha: 0.35),
    );

    // علامة الكعبة على حافة القرص
    final Offset kPos = c + dir * (r - 7.5);
    canvas.save();
    canvas.translate(kPos.dx, kPos.dy);
    canvas.rotate(qa);
    final RRect cube = RRect.fromRectAndRadius(const Rect.fromLTWH(-13, -13, 26, 26), const Radius.circular(4));
    canvas.drawRRect(cube, Paint()..color = const Color(0xFF151515));
    canvas.drawRect(const Rect.fromLTWH(-13, -6, 26, 5), Paint()..color = const Color(0xFFD4AF37));
    canvas.drawRRect(
      cube,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFFFF3C4),
    );
    canvas.restore();

    // مركز الإبرة
    canvas.drawCircle(
      c,
      11,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF3C4), Color(0xFF8B6508)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: c, radius: 11)),
    );
    canvas.drawCircle(c, 4.2, Paint()..color = const Color(0xFF2E1A16));

    // مؤشر اتجاه الهاتف الثابت في الأعلى
    final Path pointer = Path()
      ..moveTo(c.dx, c.dy - r - 1)
      ..lineTo(c.dx - 10, c.dy - r - 14)
      ..lineTo(c.dx + 10, c.dy - r - 14)
      ..close();
    canvas.drawPath(pointer, Paint()..color = aligned ? _qbGreen : const Color(0xFFD64545));
    canvas.drawPath(
      pointer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(covariant _QiblaDialPainter old) {
    return old.heading != heading || old.qibla != qibla || old.aligned != aligned || old.p != p;
  }
}

// زخرفة هندسية (نجوم ثمانية) باهتة خلف المحتوى
class _QbStarPainter extends CustomPainter {
  final Color color;
  const _QbStarPainter(this.color);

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
  bool shouldRepaint(covariant _QbStarPainter oldDelegate) => oldDelegate.color != color;
}
