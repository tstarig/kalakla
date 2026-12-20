import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ألوان شاشة المصادر لكل ثيم (نفس لغة التصميم في بقية التطبيق)
class _SrcPalette {
  final Color overlay;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const _SrcPalette({
    required this.overlay,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  factory _SrcPalette.of(String theme) {
    switch (theme) {
      case 'dark':
        return const _SrcPalette(
          overlay: Color(0xEB101010),
          gold: Color(0xFFD4B24C),
          tileA: Color(0xFF262626),
          tileB: Color(0xFF1A1A1A),
          text: Color(0xFFF3ECDA),
          muted: Color(0xFFA8A08C),
        );
      case 'green':
        return const _SrcPalette(
          overlay: Color(0xDDDCEFE2),
          gold: Color(0xFF8A6D1B),
          tileA: Color(0xFFDDF7E9),
          tileB: Color(0xFFA8E6C4),
          text: Color(0xFF0B3B26),
          muted: Color(0xFF3F6B55),
        );
      case 'colorful':
        return const _SrcPalette(
          overlay: Color(0xEB0F172A),
          gold: Color(0xFFFFD166),
          tileA: Color(0xFF1E293B),
          tileB: Color(0xFF172033),
          text: Color(0xFFF1F5F9),
          muted: Color(0xFF94A3B8),
        );
      default:
        return const _SrcPalette(
          overlay: Color(0xDBF6EEDF),
          gold: Color(0xFFB88426),
          tileA: Color(0xFFFFFFFF),
          tileB: Color(0xFFF4EBDA),
          text: Color(0xFF2E1A16),
          muted: Color(0xFF7A6A5E),
        );
    }
  }
}

// أيقونات البنود بنفس ترتيب النصوص في _texts
const List<IconData> _icons = [
  Icons.menu_book_rounded,
  Icons.text_fields_rounded,
  Icons.format_list_numbered_rounded,
  Icons.mosque_rounded,
  Icons.calendar_month_rounded,
  Icons.volume_up_rounded,
  Icons.favorite_rounded,
  Icons.palette_rounded,
];

// ---------------------------------------------------------------------------
// المصادر: عدّل النصوص هنا فقط (كل بند = [العنوان، الشرح])
// ---------------------------------------------------------------------------
const Map<String, Map<String, Object>> _texts = {
  'ar': {
    'title': 'المصادر والشكر',
    'closing':
    'هذا العمل جهد بشري يعتريه النقص، فإن وجدت خطأً في نصّ أو نسبة مصدر فنرجو التنبيه لنصحّحه. ونسأل الله أن يجعله خالصاً لوجهه الكريم، وأن ينفع به.',
    'items': [
      ['نص القرآن الكريم', 'مأخوذ من مجمع الملك فهد لطباعة المصحف الشريف بالمدينة المنورة، برواية حفص عن عاصم.'],
      ['خط المصحف', 'خط «حفص العثماني» من مجمع الملك فهد لطباعة المصحف الشريف.'],
      ['ترقيم الصفحات والأجزاء والأحزاب', 'وفق ترقيم المصحف المطبوع، وقد روجعت مواضع الآيات في الصفحات على نسخة مطبوعة.'],
      ['مواقيت الصلاة', 'تُحسب داخل التطبيق بمكتبة adhan مفتوحة المصدر، بطريقة أم القرى.'],
      ['التاريخ الهجري', 'يُحسب بمكتبة hijri مفتوحة المصدر، وقد يختلف يوماً واحداً عن رؤية الهلال في بلدك.'],
      ['تلاوة آية الكرسي', 'بصوت القارئ ماهر المعيقلي.'],
      ['الأذكار', 'جُمعت من مصادر متنوعة من الكتب والمواقع الإسلامية. ننصح بالرجوع إلى كتب الأذكار المعتمدة (مثل حصن المسلم) للتثبت من النص والتخريج.'],
      ['الخطوط الأخرى والصور', 'من مصادر متنوعة مجانية أو مفتوحة، وحقوقها محفوظة لأصحابها. نشكر كل من أتاحها للمسلمين.'],
    ],
  },
  'en': {
    'title': 'Sources & Credits',
    'closing':
    'This work is a human effort and may contain mistakes. If you find an error in a text or in the attribution of a source, please let us know so we can correct it. We ask Allah to make it sincerely for His sake and to make it beneficial.',
    'items': [
      ['The Holy Quran text', 'Taken from the King Fahd Complex for the Printing of the Holy Quran in Madinah, in the recitation (riwayah) of Hafs from Asim.'],
      ['Mushaf font', 'The "Hafs Uthmani" font from the King Fahd Complex for the Printing of the Holy Quran.'],
      ['Page, Juz and Hizb numbering', 'Follows the numbering of the printed Mushaf; the position of verses on each page was checked against a printed copy.'],
      ['Prayer times', 'Calculated inside the app using the open-source "adhan" library, with the Umm al-Qura method.'],
      ['Hijri date', 'Calculated using the open-source "hijri" library; it may differ by one day from the moon sighting in your country.'],
      ['Ayat al-Kursi recitation', 'In the voice of reciter Maher Al-Muaiqly.'],
      ['Adhkar (remembrances)', 'Collected from various books and Islamic websites. We advise checking trusted adhkar books (such as Hisn al-Muslim) to verify the text and its authentication.'],
      ['Other fonts and images', 'From various free or open sources; rights remain with their owners. We thank everyone who made them available to Muslims.'],
    ],
  },
  'fr': {
    'title': 'Sources et remerciements',
    'closing':
    "Ce travail est un effort humain et peut comporter des erreurs. Si vous trouvez une erreur dans un texte ou dans l'attribution d'une source, merci de nous le signaler afin de la corriger. Nous demandons à Allah de l'accepter sincèrement pour Lui et de le rendre utile.",
    'items': [
      ['Texte du Saint Coran', "Issu du Complexe du Roi Fahd pour l'impression du Saint Coran à Médine, selon la lecture (riwayah) de Hafs d'après Asim."],
      ['Police du Mushaf', 'La police « Hafs Uthmani » du Complexe du Roi Fahd pour l\'impression du Saint Coran.'],
      ['Numérotation des pages, Juz et Hizb', "Suit la numérotation du Mushaf imprimé ; la position des versets dans chaque page a été vérifiée sur un exemplaire imprimé."],
      ['Horaires de prière', 'Calculés dans l\'application avec la bibliothèque open source « adhan », selon la méthode Umm al-Qura.'],
      ['Date hégirienne', "Calculée avec la bibliothèque open source « hijri » ; elle peut différer d'un jour de l'observation de la lune dans votre pays."],
      ['Récitation d\'Ayat al-Kursi', 'Par la voix du récitateur Maher Al-Muaiqly.'],
      ['Invocations (Adhkar)', "Rassemblées à partir de divers livres et sites islamiques. Nous conseillons de consulter les livres d'adhkar reconnus (comme Hisn al-Muslim) pour vérifier le texte et son authentification."],
      ['Autres polices et images', "Issues de diverses sources gratuites ou libres ; les droits restent à leurs propriétaires. Merci à tous ceux qui les ont mises à la disposition des musulmans."],
    ],
  },
  'hi': {
    'title': 'स्रोत और आभार',
    'closing':
    'यह एक मानवीय प्रयास है और इसमें कमियाँ हो सकती हैं। यदि किसी पाठ या स्रोत के उल्लेख में आपको कोई ग़लती दिखे तो कृपया हमें बताएँ ताकि हम उसे सुधार सकें। हम अल्लाह से दुआ करते हैं कि इसे अपनी रज़ा के लिए ख़ालिस बनाए और इससे लाभ पहुँचाए।',
    'items': [
      ['क़ुरआन का पाठ', 'मदीना स्थित किंग फ़हद कॉम्प्लेक्स (पवित्र क़ुरआन मुद्रण) से लिया गया, हफ़्स अन आसिम की रिवायत में।'],
      ['मुसहफ़ का फ़ॉन्ट', 'किंग फ़हद कॉम्प्लेक्स का «हफ़्स उस्मानी» फ़ॉन्ट।'],
      ['पृष्ठ, पारा और हिज़्ब की संख्या', 'छपे हुए मुसहफ़ की गिनती के अनुसार; हर पृष्ठ पर आयतों का स्थान एक छपी प्रति से मिलाया गया है।'],
      ['नमाज़ के औक़ात', 'ऐप के अंदर ओपन-सोर्स लाइब्रेरी «adhan» से, उम्म अल-क़ुरा पद्धति के अनुसार निकाले जाते हैं।'],
      ['हिजरी तारीख़', 'ओपन-सोर्स लाइब्रेरी «hijri» से निकाली जाती है; आपके देश में चाँद दिखने से यह एक दिन अलग हो सकती है।'],
      ['आयतुल कुर्सी की तिलावत', 'क़ारी माहिर अल-मुऐक़ली की आवाज़ में।'],
      ['अज़कार', 'विभिन्न इस्लामी किताबों और वेबसाइटों से जुटाए गए। पाठ और उसकी प्रामाणिकता की पुष्टि के लिए मान्य अज़कार की किताबों (जैसे हिस्नुल मुस्लिम) को देखने की सलाह दी जाती है।'],
      ['अन्य फ़ॉन्ट और चित्र', 'विभिन्न मुफ़्त या खुले स्रोतों से; अधिकार उनके मालिकों के पास सुरक्षित हैं। जिन्होंने इन्हें मुसलमानों के लिए उपलब्ध कराया, उनका शुक्रिया।'],
    ],
  },
};

class SourcesScreen extends StatefulWidget {
  const SourcesScreen({super.key});

  @override
  State<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends State<SourcesScreen> {
  String _theme = 'classic';

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) setState(() => _theme = prefs.getString('app_theme') ?? 'classic');
    } catch (_) {}
  }

  static const List<Color> _goldRing = [
    Color(0xFFFFF3C4),
    Color(0xFFD4AF37),
    Color(0xFF8B6508),
  ];

  Widget _divider(_SrcPalette p) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1.3,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.0), p.gold.withValues(alpha: 0.8)]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 20, color: p.gold, height: 1.0)),
        ),
        Expanded(
          child: Container(
            height: 1.3,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.8), p.gold.withValues(alpha: 0.0)]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _header(BuildContext context, _SrcPalette p, String lang, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: Column(
        children: [
          Row(
            children: [
              InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.tileA.withValues(alpha: 0.8),
                    border: Border.all(color: p.gold, width: 1.5),
                  ),
                  child: Icon(lang == 'ar' ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, color: p.gold, size: 22),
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
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        style: TextStyle(fontFamily: lang == 'ar' ? 'Zakhrfa' : 'KSARegularBold', fontSize: lang == 'ar' ? 30 : 24, color: Colors.white, height: 1.3),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 42),
            ],
          ),
          const SizedBox(height: 6),
          _divider(p),
        ],
      ),
    );
  }

  Widget _card(_SrcPalette p, IconData icon, String title, String body) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.gold.withValues(alpha: 0.55), width: 1.3),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), offset: const Offset(0, 4), blurRadius: 8)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: _goldRing, begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Icon(icon, color: const Color(0xFF3E2A12), size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 15.5, fontWeight: FontWeight.bold, color: p.text),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, color: p.muted, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _SrcPalette p = _SrcPalette.of(_theme);
    final String code = Localizations.localeOf(context).languageCode;
    final String lang = _texts.containsKey(code) ? code : 'en';
    final Map<String, Object> tr = _texts[lang]!;
    final List<List<String>> items = (tr['items']! as List).map((e) => (e as List).cast<String>()).toList();

    return Directionality(
      textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
          Positioned.fill(child: Container(color: p.overlay)),
          Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Column(
                children: [
                  _header(context, p, lang, tr['title']! as String),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                      children: [
                        for (int i = 0; i < items.length; i++) _card(p, _icons[i], items[i][0], items[i][1]),
                        const SizedBox(height: 4),
                        _divider(p),
                        const SizedBox(height: 10),
                        Text(
                          tr['closing']! as String,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: lang == 'ar' ? 'ScheherazadeBold' : 'KSARegularBold',
                            fontSize: lang == 'ar' ? 17 : 13.5,
                            color: p.muted,
                            height: 1.7,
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
    );
  }
}