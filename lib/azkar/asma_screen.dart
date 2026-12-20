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

// لوحة الأخضر النعناعي (نفس ألوان الأذكار والسبحة) تخص هذه الشاشة فقط
const AppPalette _kMintPalette = AppPalette(
  bg: Color(0xFFDCEFE2),
  overlay: Color(0xDDDCEFE2),
  pattern: Color(0x262E7D4F),
  gold: Color(0xFF8A6D1B),
  tileA: Color(0xFFDDF7E9),
  tileB: Color(0xFFA8E6C4),
  text: Color(0xFF0B3B26),
  muted: Color(0xFF3F6B55),
);

AppPalette _asmaPalette(String theme) => theme == 'green' ? _kMintPalette : AppPalette.of(theme);

// ألوان البلاطات والبطاقة لكل ثيم: لون "قوي" (غامق) ولون "فاتح" يتناوبان كرقعة الشطرنج
class _AsmaColors {
  const _AsmaColors({
    required this.strongA,
    required this.strongB,
    required this.strongText,
    required this.lightA,
    required this.lightB,
    required this.lightText,
  });

  final Color strongA;
  final Color strongB;
  final Color strongText;
  final Color lightA;
  final Color lightB;
  final Color lightText;

  factory _AsmaColors.of(String theme) {
    switch (theme) {
      case 'dark':
        return const _AsmaColors(
          strongA: Color(0xFF4A3F1E),
          strongB: Color(0xFF2F2813),
          strongText: Color(0xFFE9CF7A),
          lightA: Color(0xFF2A2A2A),
          lightB: Color(0xFF1B1B1B),
          lightText: Color(0xFFF3ECDA),
        );
      case 'green':
        return const _AsmaColors(
          strongA: Color(0xFF2E9A68),
          strongB: Color(0xFF1B7A50),
          strongText: Color(0xFFFFF8DC),
          lightA: Color(0xFFDDF7E9),
          lightB: Color(0xFFA8E6C4),
          lightText: Color(0xFF0B3B26),
        );
      case 'colorful':
        return const _AsmaColors(
          strongA: Color(0xFF1E3A8A),
          strongB: Color(0xFF172554),
          strongText: Color(0xFFFFD166),
          lightA: Color(0xFF1E293B),
          lightB: Color(0xFF172033),
          lightText: Color(0xFFF1F5F9),
        );
      default:
        return const _AsmaColors(
          strongA: Color(0xFF166A4A),
          strongB: Color(0xFF0D4A33),
          strongText: Color(0xFFFFF3C4),
          lightA: Color(0xFFFBF3E2),
          lightB: Color(0xFFF1E4C8),
          lightText: Color(0xFF0D4A33),
        );
    }
  }
}

// أسماء الله الحسنى مشكولة بنفس ترتيب القائمة أعلاه (للعرض في البلاطات والبطاقة)
const List<String> _kAsmaTashkeel = [
  'اللَّهُ',
  'الرَّحْمَٰنُ',
  'الرَّحِيمُ',
  'الْمَلِكُ',
  'الْقُدُّوسُ',
  'السَّلَامُ',
  'الْمُؤْمِنُ',
  'الْمُهَيْمِنُ',
  'الْعَزِيزُ',
  'الْجَبَّارُ',
  'الْمُتَكَبِّرُ',
  'الْخَالِقُ',
  'الْبَارِئُ',
  'الْمُصَوِّرُ',
  'الْغَفَّارُ',
  'الْقَهَّارُ',
  'الْوَهَّابُ',
  'الرَّزَّاقُ',
  'الْفَتَّاحُ',
  'الْعَلِيمُ',
  'الْقَابِضُ',
  'الْبَاسِطُ',
  'الْخَافِضُ',
  'الرَّافِعُ',
  'الْمُعِزُّ',
  'الْمُذِلُّ',
  'السَّمِيعُ',
  'الْبَصِيرُ',
  'الْحَكَمُ',
  'الْعَدْلُ',
  'اللَّطِيفُ',
  'الْخَبِيرُ',
  'الْحَلِيمُ',
  'الْعَظِيمُ',
  'الْغَفُورُ',
  'الشَّكُورُ',
  'الْعَلِيُّ',
  'الْكَبِيرُ',
  'الْحَفِيظُ',
  'الْمُقِيتُ',
  'الْحَسِيبُ',
  'الْجَلِيلُ',
  'الْكَرِيمُ',
  'الرَّقِيبُ',
  'الْمُجِيبُ',
  'الْوَاسِعُ',
  'الْحَكِيمُ',
  'الْوَدُودُ',
  'الْمَجِيدُ',
  'الْبَاعِثُ',
  'الشَّهِيدُ',
  'الْحَقُّ',
  'الْوَكِيلُ',
  'الْقَوِيُّ',
  'الْمَتِينُ',
  'الْوَلِيُّ',
  'الْحَمِيدُ',
  'الْمُحْصِي',
  'الْمُبْدِئُ',
  'الْمُعِيدُ',
  'الْمُحْيِي',
  'الْمُمِيتُ',
  'الْحَيُّ',
  'الْقَيُّومُ',
  'الْوَاجِدُ',
  'الْمَاجِدُ',
  'الْوَاحِدُ',
  'الصَّمَدُ',
  'الْقَادِرُ',
  'الْمُقْتَدِرُ',
  'الْمُقَدِّمُ',
  'الْمُؤَخِّرُ',
  'الْأَوَّلُ',
  'الْآخِرُ',
  'الظَّاهِرُ',
  'الْبَاطِنُ',
  'الْوَالِي',
  'الْمُتَعَالِي',
  'الْبَرُّ',
  'التَّوَّابُ',
  'الْمُنْتَقِمُ',
  'الْعَفُوُّ',
  'الرَّؤُوفُ',
  'مَالِكُ الْمُلْكِ',
  'ذُو الْجَلَالِ وَالْإِكْرَامِ',
  'الْمُقْسِطُ',
  'الْجَامِعُ',
  'الْغَنِيُّ',
  'الْمُغْنِي',
  'الْمَانِعُ',
  'الضَّارُّ',
  'النَّافِعُ',
  'النُّورُ',
  'الْهَادِي',
  'الْبَدِيعُ',
  'الْبَاقِي',
  'الْوَارِثُ',
  'الرَّشِيدُ',
  'الصَّبُورُ',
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
    final AppPalette p = _asmaPalette(_theme);
    final _AsmaColors c = _AsmaColors.of(_theme);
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
                    painter: _FramePainter(fillA: c.strongA, fillB: c.strongB, inner: p.gold, radius: 28),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(26, 26, 26, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${_d(i + 1)} / ${_d(_kAsma.length)}',
                            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: c.strongText.withValues(alpha: 0.85)),
                          ),
                          const SizedBox(height: 6),
                          ShaderMask(
                            shaderCallback: (b) => const LinearGradient(
                              colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ).createShader(b),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(_kAsmaTashkeel[i], textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 44, color: Colors.white, height: 1.7)),
                            ),
                          ),
                          const SizedBox(height: 4),
                          appOrnamentDivider(p),
                          const SizedBox(height: 12),
                          Text(_meaning(i), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 15, color: c.strongText, height: 1.8)),
                          const SizedBox(height: 12),
                          Text(
                            _lang == 'ar' ? 'تطبيق نور الهدى' : 'Nour Al-Huda',
                            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: c.strongText.withValues(alpha: 0.7)),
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
                              onTap: () => _shareCard(shareKey, p, '${_kAsmaTashkeel[i]} - ${_meaning(i)}'),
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

  // بلاطة نجمة ثمانية: تتناوب بين اللون القوي والفاتح (رقعة شطرنج بثلاثة أعمدة)
  Widget _tile(AppPalette p, _AsmaColors c, int i) {
    final bool strong = ((i ~/ 3) + (i % 3)) % 2 == 0;
    final String name = _kAsmaTashkeel[i];
    final String shown = name.contains(' ') ? name.replaceAll(' ', '\n') : name;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _show(i),
      child: CustomPaint(
        painter: _OctagramPainter(
          fillA: strong ? c.strongA : c.lightA,
          fillB: strong ? c.strongB : c.lightB,
          border: p.gold,
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                shown,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'ScheherazadeBold',
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: strong ? c.strongText : c.lightText,
                  height: 1.45,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // بطاقة الآية والحديث أعلى القائمة
  Widget _verseCard(AppPalette p, _AsmaColors c) {
    final bool ar = _lang == 'ar';
    final Color soft = c.strongText.withValues(alpha: 0.9);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
      child: CustomPaint(
        painter: _FramePainter(fillA: c.strongA, fillB: c.strongB, inner: p.gold, radius: 24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '﴿وَلِلَّهِ الْأَسْمَاءُ الْحُسْنَىٰ فَادْعُوهُ بِهَا﴾',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 24, height: 1.8, color: c.strongText),
              ),
              const SizedBox(height: 2),
              Text(
                ar ? '[الأعراف: ${_d(180)}]' : '[Al-A\'raf 7:180]',
                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, color: p.gold, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                ar
                    ? '«إِنَّ لِلَّهِ تِسْعَةً وَتِسْعِينَ اسْمًا، مِائَةً إِلَّا وَاحِدًا، مَنْ أَحْصَاهَا دَخَلَ الْجَنَّةَ»'
                    : '"Allah has ninety-nine names, one hundred less one; whoever enumerates them will enter Paradise."',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: ar ? 'ScheherazadeBold' : 'KSARegularBold', fontSize: ar ? 17 : 14, height: 1.8, color: soft),
              ),
              const SizedBox(height: 4),
              Text(
                ar
                    ? 'صحيح البخاري (${_d(2736)}) وصحيح مسلم (${_d(2677)})'
                    : 'Sahih al-Bukhari (2736) & Sahih Muslim (2677)',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: c.strongText.withValues(alpha: 0.7)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = _asmaPalette(_theme);
    final _AsmaColors c = _AsmaColors.of(_theme);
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
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(child: _verseCard(p, c)),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 30),
                          sliver: SliverGrid(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 1.0,
                            ),
                            delegate: SliverChildBuilderDelegate(
                                  (context, i) => _tile(p, c, i),
                              childCount: _kAsma.length,
                            ),
                          ),
                        ),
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
// نجمة ثمانية الرؤوس (بلاطة الاسم): تعبئة متدرجة + حد ذهبي + خط داخلي رفيع
// ---------------------------------------------------------------------------
class _OctagramPainter extends CustomPainter {
  const _OctagramPainter({required this.fillA, required this.fillB, required this.border});

  final Color fillA;
  final Color fillB;
  final Color border;

  static const List<Color> _gold = [
    Color(0xFFFFE08A),
    Color(0xFFD4AF37),
    Color(0xFF8B6508),
    Color(0xFFD4AF37),
  ];

  Path _star(Offset c, double outerR, double ratio) {
    final Path path = Path();
    for (int k = 0; k < 16; k++) {
      final double rad = k.isEven ? outerR : outerR * ratio;
      final double a = -math.pi / 2 + k * math.pi / 8;
      final Offset o = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
      if (k == 0) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Offset c = size.center(Offset.zero);
    final double r = math.min(size.width, size.height) / 2 - 2;
    final Path star = _star(c, r, 0.76);

    canvas.drawShadow(star, Colors.black, 3, false);
    canvas.drawPath(
      star,
      Paint()
        ..shader = LinearGradient(
          colors: [fillA, fillB],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );
    canvas.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1.8
        ..shader = const LinearGradient(colors: _gold, begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(rect),
    );
    canvas.drawPath(
      _star(c, r - 6, 0.76),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 0.8
        ..color = border.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant _OctagramPainter old) =>
      old.fillA != fillA || old.fillB != fillB || old.border != border;
}