import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_palette.dart';

// (الاسم، المعنى بالعربية، المعنى بالإنجليزية)
const List<(String, String, String)> _kAsma = [
  ('الله', 'اسم الذات العلية، الإله المعبود بحق', 'The One true God, worthy of all worship'),
  ('الرحمن', 'واسع الرحمة بجميع خلقه', 'The Most Gracious, whose mercy encompasses all creation'),
  ('الرحيم', 'المختص برحمته المؤمنين', 'The Most Merciful, especially to the believers'),
  ('الملك', 'المالك المتصرف في كل شيء', 'The Sovereign King'),
  ('القدوس', 'المنزَّه عن كل عيب ونقص', 'The Most Holy, free from all defects'),
  ('السلام', 'السالم من كل نقص، ومصدر السلامة', 'The Source of Peace'),
  ('المؤمن', 'المصدّق لرسله، والمؤمّن لعباده', 'The Giver of Security'),
  ('المهيمن', 'الرقيب الحافظ لكل شيء', 'The Guardian, Watchful over all'),
  ('العزيز', 'الغالب الذي لا يُغلب', 'The Almighty, the Invincible'),
  ('الجبار', 'القاهر الذي يجبر الكسر', 'The Compeller, Mender of broken hearts'),
  ('المتكبر', 'المتعالي عن صفات الخلق', 'The Supreme in Greatness'),
  ('الخالق', 'المقدّر والموجد للأشياء', 'The Creator'),
  ('البارئ', 'الموجد للخلق على غير مثال', 'The Originator of creation'),
  ('المصور', 'الذي صوّر المخلوقات كما شاء', 'The Fashioner of forms'),
  ('الغفار', 'كثير المغفرة لذنوب عباده', 'The Ever-Forgiving'),
  ('القهار', 'الغالب لكل شيء', 'The Subduer'),
  ('الوهاب', 'كثير العطاء بلا عوض', 'The Bestower'),
  ('الرزاق', 'الذي يرزق جميع خلقه', 'The Provider'),
  ('الفتاح', 'يفتح أبواب الرزق والرحمة والحكم', 'The Opener'),
  ('العليم', 'الذي أحاط علمه بكل شيء', 'The All-Knowing'),
  ('القابض', 'الذي يقبض الأرزاق والأرواح', 'The Withholder'),
  ('الباسط', 'الذي يوسّع الرزق لمن شاء', 'The Expander'),
  ('الخافض', 'الذي يخفض من يشاء', 'The Abaser'),
  ('الرافع', 'الذي يرفع من يشاء', 'The Exalter'),
  ('المعز', 'يهب العزة لمن يشاء', 'The Giver of Honor'),
  ('المذل', 'يُذل من يشاء بعدله', 'The Giver of Dishonor'),
  ('السميع', 'الذي يسمع كل صوت', 'The All-Hearing'),
  ('البصير', 'الذي يرى كل شيء', 'The All-Seeing'),
  ('الحكم', 'الفاصل بين خلقه بالحق', 'The Judge'),
  ('العدل', 'المنزّه عن الظلم', 'The Utterly Just'),
  ('اللطيف', 'الرفيق بعباده، الخبير بدقائق الأمور', 'The Subtle, the Most Kind'),
  ('الخبير', 'العالم ببواطن الأمور', 'The All-Aware'),
  ('الحليم', 'الذي لا يعجل بالعقوبة', 'The Forbearing'),
  ('العظيم', 'ذو العظمة والجلال', 'The Magnificent'),
  ('الغفور', 'كثير الستر والمغفرة', 'The Oft-Forgiving'),
  ('الشكور', 'يجازي على القليل بالكثير', 'The Appreciative'),
  ('العلي', 'المتعالي فوق خلقه', 'The Most High'),
  ('الكبير', 'ذو الكبرياء', 'The Great'),
  ('الحفيظ', 'الذي يحفظ خلقه وأعمالهم', 'The Preserver'),
  ('المقيت', 'الموصل الأقوات لخلقه', 'The Sustainer'),
  ('الحسيب', 'الكافي، المحاسب لعباده', 'The Reckoner'),
  ('الجليل', 'ذو الجلال والعظمة', 'The Majestic'),
  ('الكريم', 'كثير الخير والعطاء', 'The Generous'),
  ('الرقيب', 'المطّلع على كل شيء', 'The Watchful'),
  ('المجيب', 'الذي يجيب دعاء من دعاه', 'The Responsive'),
  ('الواسع', 'الذي وسع علمه ورحمته كل شيء', 'The All-Encompassing'),
  ('الحكيم', 'الذي يضع الأشياء في مواضعها', 'The All-Wise'),
  ('الودود', 'المحب لعباده المؤمنين', 'The Most Loving'),
  ('المجيد', 'ذو المجد والكرم', 'The Glorious'),
  ('الباعث', 'يبعث الخلق يوم القيامة', 'The Resurrector'),
  ('الشهيد', 'الذي لا يغيب عنه شيء', 'The Witness'),
  ('الحق', 'الثابت الذي لا شك فيه', 'The Truth'),
  ('الوكيل', 'المتولي أمور عباده', 'The Trustee'),
  ('القوي', 'كامل القدرة', 'The Strong'),
  ('المتين', 'شديد القوة', 'The Firm'),
  ('الولي', 'الناصر المتولي أمور المؤمنين', 'The Protecting Friend'),
  ('الحميد', 'المستحق للحمد', 'The Praiseworthy'),
  ('المحصي', 'الذي أحاط بكل شيء عدداً', 'The Counter'),
  ('المبدئ', 'الذي بدأ الخلق', 'The Originator'),
  ('المعيد', 'الذي يعيد الخلق بعد الموت', 'The Restorer'),
  ('المحيي', 'الذي يهب الحياة', 'The Giver of Life'),
  ('المميت', 'الذي يقدّر الموت على خلقه', 'The Bringer of Death'),
  ('الحي', 'ذو الحياة الكاملة الدائمة', 'The Ever-Living'),
  ('القيوم', 'القائم بنفسه المقيم لغيره', 'The Self-Sustaining'),
  ('الواجد', 'الذي لا يعوزه شيء', 'The Finder'),
  ('الماجد', 'ذو المجد الواسع', 'The Noble'),
  ('الواحد', 'المنفرد بالذات والصفات', 'The One'),
  ('الصمد', 'الذي تصمد إليه الخلائق بحوائجها', 'The Eternal Refuge'),
  ('القادر', 'ذو القدرة على كل شيء', 'The Able'),
  ('المقتدر', 'التام القدرة', 'The Powerful'),
  ('المقدم', 'يقدّم من يشاء', 'The Expediter'),
  ('المؤخر', 'يؤخر من يشاء', 'The Delayer'),
  ('الأول', 'الذي ليس قبله شيء', 'The First'),
  ('الآخر', 'الذي ليس بعده شيء', 'The Last'),
  ('الظاهر', 'الذي ليس فوقه شيء', 'The Manifest'),
  ('الباطن', 'الذي ليس دونه شيء', 'The Hidden'),
  ('الوالي', 'المالك المدبّر لأمور خلقه', 'The Governor'),
  ('المتعالي', 'المنزّه عن صفات الخلق', 'The Self-Exalted'),
  ('البر', 'العطوف الكثير الإحسان', 'The Source of Goodness'),
  ('التواب', 'الذي يقبل توبة عباده', 'The Accepter of Repentance'),
  ('المنتقم', 'الذي ينتقم من الظالمين', 'The Avenger'),
  ('العفو', 'الذي يمحو الذنوب ويتجاوز عنها', 'The Pardoner'),
  ('الرؤوف', 'شديد الرحمة', 'The Compassionate'),
  ('مالك الملك', 'المتصرف في ملكه كيف يشاء', 'Owner of Sovereignty'),
  ('ذو الجلال والإكرام', 'صاحب العظمة والفضل', 'Lord of Majesty and Bounty'),
  ('المقسط', 'العادل في حكمه', 'The Equitable'),
  ('الجامع', 'الذي يجمع الخلائق ليوم القيامة', 'The Gatherer'),
  ('الغني', 'الذي لا يحتاج إلى أحد', 'The Self-Sufficient'),
  ('المغني', 'الذي يغني من يشاء', 'The Enricher'),
  ('المانع', 'الذي يمنع ما يشاء بحكمته', 'The Preventer'),
  ('الضار', 'يقدّر الضر لحكمة بالغة', 'The Distresser'),
  ('النافع', 'يقدّر النفع لمن يشاء', 'The Benefiter'),
  ('النور', 'منوّر السماوات والأرض', 'The Light'),
  ('الهادي', 'الذي يهدي من يشاء', 'The Guide'),
  ('البديع', 'المبدع بلا مثال سابق', 'The Incomparable Originator'),
  ('الباقي', 'الدائم الذي لا يفنى', 'The Everlasting'),
  ('الوارث', 'الباقي بعد فناء خلقه', 'The Inheritor'),
  ('الرشيد', 'المرشد إلى الخير', 'The Guide to the Right Path'),
  ('الصبور', 'الذي لا يعاجل العصاة بالعقوبة', 'The Patient'),
];

class AsmaScreen extends StatefulWidget {
  const AsmaScreen({super.key});

  @override
  State<AsmaScreen> createState() => _AsmaScreenState();
}

class _AsmaScreenState extends State<AsmaScreen> {
  String _theme = 'classic';
  String _lang = 'ar';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _theme = prefs.getString('app_theme') ?? 'classic';
      _lang = prefs.getString('selected_language') ?? 'ar';
    });
  }

  String _d(int n) {
    final String s = n.toString();
    if (_lang != 'ar') return s;
    const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s.split('').map((String ch) => ar[int.parse(ch)]).join();
  }

  String _meaning(int i) => _lang == 'ar' ? _kAsma[i].$2 : _kAsma[i].$3;

  // يلتقط بطاقة الاسم كصورة PNG بخلفية التطبيق ويشاركها
  Future<void> _shareCard(GlobalKey key, AppPalette p, String text) async {
    try {
      final RenderObject? ro = key.currentContext?.findRenderObject();
      if (ro is! RenderRepaintBoundary) return;
      final ui.Image img = await ro.toImage(pixelRatio: 3);
      const double pad = 56;
      final int w = img.width + (pad * 2).toInt();
      final int h = img.height + (pad * 2).toInt();
      final ui.PictureRecorder rec = ui.PictureRecorder();
      final Canvas canvas = Canvas(rec);
      canvas.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..color = p.bg);
      canvas.drawImage(img, const Offset(pad, pad), Paint());
      final ui.Image out = await rec.endRecording().toImage(w, h);
      final ByteData? data = await out.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return;
      final Uint8List bytes = data.buffer.asUint8List();
      await Share.shareXFiles(
        [XFile.fromData(bytes, mimeType: 'image/png', name: 'asma_allah.png')],
        fileNameOverrides: ['asma_allah.png'],
        text: text,
      );
    } catch (e) {
      debugPrint('تعذّرت مشاركة الصورة: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_lang == 'ar' ? 'تعذّرت المشاركة' : 'Sharing failed')),
      );
    }
  }

  void _show(int start) {
    final AppPalette p = AppPalette.of(_theme);
    final GlobalKey shareKey = GlobalKey();
    int i = start;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // البطاقة التي تُلتقط كصورة
                RepaintBoundary(
                  key: shareKey,
                  child: CustomPaint(
                    painter: _FramePainter(fillA: p.tileA, fillB: p.tileB, inner: p.gold, radius: 28),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(26, 26, 26, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StarBadge(label: _d(i + 1), size: 54, color: p.gold, textColor: p.text),
                          const SizedBox(height: 10),
                          ShaderMask(
                            shaderCallback: (b) => const LinearGradient(
                              colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ).createShader(b),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(_kAsma[i].$1, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 44, color: Colors.white, height: 1.5)),
                            ),
                          ),
                          const SizedBox(height: 4),
                          appOrnamentDivider(p),
                          const SizedBox(height: 12),
                          Text(_meaning(i), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 15, color: p.text, height: 1.8)),
                          const SizedBox(height: 12),
                          Text(
                            _lang == 'ar' ? 'تطبيق نور الهدى' : 'Nour Al-Huda',
                            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: p.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // أزرار التحكم (خارج الصورة)
                Container(
                  decoration: BoxDecoration(
                    color: p.tileB.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: p.gold.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: Icon(Icons.chevron_right_rounded, color: i > 0 ? p.gold : p.muted.withValues(alpha: 0.4), size: 32),
                        onPressed: i > 0 ? () => setD(() => i--) : null,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => _shareCard(shareKey, p, '${_kAsma[i].$1} - ${_meaning(i)}'),
                              child: Ink(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)]),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.share_rounded, size: 20, color: Color(0xFF3E2A12)),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        _lang == 'ar' ? 'مشاركة كصورة' : 'Share as image',
                                        style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF3E2A12)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.chevron_left_rounded, color: i < _kAsma.length - 1 ? p.gold : p.muted.withValues(alpha: 0.4), size: 32),
                        onPressed: i < _kAsma.length - 1 ? () => setD(() => i++) : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // رأس الشاشة: العنوان يصغر تلقائياً حتى يظهر كاملاً على أي عرض
  Widget _header(AppPalette p, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.maybePop(context),
                icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.gold, size: 22),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ShaderMask(
                      shaderCallback: (b) => const LinearGradient(
                        colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ).createShader(b),
                      child: Text(
                        title,
                        maxLines: 1,
                        style: const TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 26, color: Colors.white, height: 1.4),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          appOrnamentDivider(p),
        ],
      ),
    );
  }

  Widget _tile(AppPalette p, int i) {
    final String name = _kAsma[i].$1;
    final String shown = name.contains(' ') ? name.replaceAll(' ', '\n') : name;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _FramePainter(fillA: p.tileA, fillB: p.tileB, inner: p.gold, radius: 16),
          ),
        ),
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _show(i),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _StarBadge(label: _d(i + 1), size: 30, color: p.gold, textColor: p.text),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            shown,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 26, fontWeight: FontWeight.bold, color: p.gold, height: 1.25),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(_theme);
    final String title = _lang == 'ar' ? 'أسماء الله الحسنى' : 'Names of Allah';

    return Directionality(
      textDirection: _lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        body: Stack(
          children: [
            Positioned.fill(child: appBackground(p)),
            SafeArea(
              child: Column(
                children: [
                  _header(p, title),
                  Expanded(
                    child: GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 30),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.92,
                      ),
                      itemCount: _kAsma.length,
                      itemBuilder: (context, i) => _tile(p, i),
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

// ---------------------------------------------------------------------------
// الإطار الإسلامي: حد ذهبي مزدوج + معينات زخرفية على الزوايا
// ---------------------------------------------------------------------------
class _FramePainter extends CustomPainter {
  const _FramePainter({
    required this.fillA,
    required this.fillB,
    required this.inner,
    this.radius = 18,
  });

  final Color fillA;
  final Color fillB;
  final Color inner;
  final double radius;

  static const List<Color> _gold = [
    Color(0xFFFFE08A),
    Color(0xFFD4AF37),
    Color(0xFF8B6508),
    Color(0xFFD4AF37),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;

    // الخلفية
    final RRect outer = RRect.fromRectAndRadius(rect.deflate(1), Radius.circular(radius));
    canvas.drawRRect(
      outer,
      Paint()
        ..shader = LinearGradient(
          colors: [fillA, fillB],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );

    // الحد الخارجي الذهبي
    final Shader goldShader = const LinearGradient(
      colors: _gold,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(rect);
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..shader = goldShader,
    );

    // الحد الداخلي الرفيع
    const double inset = 7;
    final double r2 = math.max(radius - inset + 1, 4);
    final Rect ir = rect.deflate(inset);
    canvas.drawRRect(
      RRect.fromRectAndRadius(ir, Radius.circular(r2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = inner.withValues(alpha: 0.6),
    );

    // معينات الزوايا على منحنى الحد الداخلي
    final double k = r2 * 0.7071;
    final List<Offset> pts = [
      Offset(ir.left + r2 - k, ir.top + r2 - k),
      Offset(ir.right - r2 + k, ir.top + r2 - k),
      Offset(ir.left + r2 - k, ir.bottom - r2 + k),
      Offset(ir.right - r2 + k, ir.bottom - r2 + k),
    ];
    final Paint dot = Paint()..shader = goldShader;
    for (final Offset c in pts) {
      final Path d = Path()
        ..moveTo(c.dx, c.dy - 4.5)
        ..lineTo(c.dx + 4.5, c.dy)
        ..lineTo(c.dx, c.dy + 4.5)
        ..lineTo(c.dx - 4.5, c.dy)
        ..close();
      canvas.drawPath(d, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _FramePainter old) =>
      old.fillA != fillA || old.fillB != fillB || old.inner != inner || old.radius != radius;
}

// ---------------------------------------------------------------------------
// نجمة ثمانية تحمل رقم الاسم
// ---------------------------------------------------------------------------
class _StarBadge extends StatelessWidget {
  const _StarBadge({
    required this.label,
    required this.size,
    required this.color,
    required this.textColor,
  });

  final String label;
  final double size;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StarPainter(color),
        child: Center(
          child: Text(
            label,
            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: size * 0.34, color: textColor, height: 1),
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double outerR = size.width / 2 - 1;
    final Path path = Path();
    for (int k = 0; k < 16; k++) {
      final double rad = k.isEven ? outerR : outerR * 0.74;
      final double a = -math.pi / 2 + k * math.pi / 8;
      final Offset o = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
      if (k == 0) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.16));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _StarPainter old) => old.color != color;
}