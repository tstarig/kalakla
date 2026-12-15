import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_palette.dart';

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

  void _show(int start) {
    final AppPalette p = AppPalette.of(_theme);
    int i = start;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFE08A), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFF4D77B), Color(0xFFD4AF37)],
              ),
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25.5),
                gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${_d(i + 1)} / ${_d(_kAsma.length)}', style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12, color: p.muted)),
                  const SizedBox(height: 8),
                  ShaderMask(
                    shaderCallback: (b) => const LinearGradient(
                      colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ).createShader(b),
                    child: Text(_kAsma[i].$1, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 44, color: Colors.white, height: 1.5)),
                  ),
                  const SizedBox(height: 4),
                  appOrnamentDivider(p),
                  const SizedBox(height: 12),
                  Text(_meaning(i), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 15, color: p.text, height: 1.8)),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.chevron_right_rounded, color: i > 0 ? p.gold : p.muted.withValues(alpha: 0.4), size: 32),
                        onPressed: i > 0 ? () => setD(() => i--) : null,
                      ),
                      IconButton(
                        icon: Icon(Icons.copy_rounded, color: p.gold),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: '${_kAsma[i].$1} - ${_meaning(i)}'));
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓'), duration: Duration(seconds: 1)));
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.chevron_left_rounded, color: i < _kAsma.length - 1 ? p.gold : p.muted.withValues(alpha: 0.4), size: 32),
                        onPressed: i < _kAsma.length - 1 ? () => setD(() => i++) : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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
                  appHeader(context, p, title),
                  Expanded(
                    child: GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 30),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.05,
                      ),
                      itemCount: _kAsma.length,
                      itemBuilder: (context, i) => InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _show(i),
                        child: Ink(
                          decoration: appCardDecoration(p, radius: 18),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(_d(i + 1), style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: p.muted)),
                              const SizedBox(height: 2),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(_kAsma[i].$1, style: TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 24, fontWeight: FontWeight.bold, color: p.gold, height: 1.4)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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