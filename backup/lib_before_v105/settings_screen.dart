import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'db_helper.dart';
import 'main.dart';
import 'qibla_screen.dart';
import 'sources_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';
import 'app_localizations.dart';
import 'widget_service.dart';

import 'home_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  List<Map<String, dynamic>> _allCities = [];
  List<String> _countries = [];
  List<String> _citiesInSelectedCountry = [];

  String selectedCountry = "Saudi Arabia";
  String selectedCity = "Riyadh";
  String _selectedLanguage = 'ar';
  String _selectedTheme = 'classic';
  String _selectedTafseer = 'muyassar';

  bool _isDownloadingTafseer = false;
  double _downloadProgress = 0.0;
  bool _isAdhanEnabled = true;

  Color primaryColor = const Color(0xFF8D6E63);
  Color backgroundColor = const Color(0xFFFDF5E6);
  Color shadowColor = const Color(0xFF5D4037);

  static const Map<String, Map<String, String>> _settingsDict = {
    'ar': {
      'azan_title': 'إدارة الأذان والتنبيهات',
      'azan_sub': 'تفعيل وصلاحيات الأذان',
      'azan_desc': 'التحكم بتفعيل أوقات الصلاة والأذان عبر إشعارات النظام.',
      'enable_azan_notif': 'تفعيل إشعارات وأصوات الأذان',
      'save_close': 'حفظ وإغلاق',
      'extra_services': '🕌 خدمات وتفضيلات إضافية',
      'qibla_dir': 'اتجاه القبلة',
      'sources_title': 'المصادر والشكر',
      'azan_notif': 'إعدادات الأذان',
      'pick_search': 'ابحث...',
      'country': 'الدولة',
      'city': 'المدينة',
      'tafsir_download': 'تنزيل للقراءة بلا إنترنت',
      'tafsir_done': '✅ تم تنزيل التفسير أوفلاين!',
      'tafsir_error': '❌ خطأ',
      'azan_on': 'مفعّل',
      'azan_off': 'متوقف',
      'perm_notif': 'إشعارات التطبيق',
      'perm_exact': 'المنبّهات والتذكيرات (لدقة وقت الأذان)',
      'perm_ok': 'مُفعَّل',
      'perm_missing': 'غير مُفعَّل',
      'perm_fix': 'تفعيل',
      'perm_refresh': 'تحديث الحالة',
      'azan_test': 'تجربة الأذان بعد دقيقة',
      'azan_test_set': 'تمت جدولة إشعار تجريبي بعد دقيقة',
      'battery_tip': 'إن تأخر الأذان أو لم يرنّ: فعّل «المنبّهات والتذكيرات»، واجعل بطارية التطبيق «بلا قيود»، وفعّل «التشغيل التلقائي» من إعدادات الهاتف.',
      'help_title': '📖 دليل الاستخدام ومساعدة التطبيق',
      'help_q1_t': 'آية الكرسي بصوت القارئ',
      'help_q1_d': 'اضغط أيقونة الصوت يمين الشريط الذكي لتسمع آية الكرسي بصوت القارئ مع تمرير نصها، وفعّل أيقونة التكرار لإعادتها حتى توقفها. وقلب الهاتف لأسفل يوقف الصوت فوراً.',
      'help_q2_t': 'التفاعل مع الشريط الذكي',
      'help_q2_d': 'يمكنك الضغط على أي ذكر، آية، أو ميقات في شريط التمرير ليقودك مباشرة للشاشة المخصصة.',
      'help_q3_t': 'الساعة التناظرية بلمسة',
      'help_q3_d': 'اضغط على الساعة الرقمية في الشاشة الرئيسية لتظهر الساعة التناظرية الكلاسيكية، واضغط عليها مرتين لتظهر بتصميمها الملكي الفاخر.',
      'help_q4_t': 'كتم وإيقاف الأذان بقلب الهاتف',
      'help_q4_d': 'أثناء رنين الأذان أو التنبيهات، قلب الهاتف لأسفل يكتم الصوت ويوقف التنبيه فوراً.',
      'help_q5_t': 'التبديل بين العرض الأفقي والعمودي',
      'help_q5_d': 'من القائمة أو الأيقونة المخصصة، تحكم بعرض صفحات القرآن وأذكار الصباح والمساء أفقياً أو طولياً.',
      'help_q6_t': 'التفسير الأوفلاين والتحميل',
      'help_q6_d': 'حمّل أي كتاب من كتب التفسير الثمانية (الميسر، الجلالين، السعدي، ابن كثير، الوسيط، البغوي، القرطبي، الطبري) من الإعدادات واقرأه بدون إنترنت.',
      'help_q7_t': 'القبلة، السبحة، الثيمات والمرجعيات',
      'help_q7_d': 'استخدم بوصلة القبلة الدقيقة، السبحة الرقمية، تبديل الثيمات، وحفظ وردك.',
      'help_q8_t': 'نسخ، تفسير ومشاركة الآيات والأذكار',
      'help_q8_d': 'يمكنك نسخ ومشاركة أي ذكر أو آية كنص أو كبطاقة أنيقة. ولنسخ الآية، تفسيرها، أو مشاركتها، اضغط مباشرة على "رقم الآية".',
      'help_q9_t': 'إشعارات الأذان وصلاحياتها',
      'help_q9_d': 'فعّل الإشعارات من إعدادات الأذان ليصلك تنبيه الصلاة بصوت الأذان في وقته.',
      'help_q10_t': 'أسماء الله الحسنى',
      'help_q10_d': 'افتح «أسماء الله» من الشاشة الرئيسية، واضغط أي اسم لتقرأ معناه، ثم استخدم زر «مشاركة كصورة» لإرسال بطاقة مؤطرة بالاسم ومعناه.',
      'help_q11_t': 'اختيار القارئ والتفسير في المصحف',
      'help_q11_d': 'من إعدادات الصوت في المصحف اختر قارئك من القائمة المنسدلة (أكثر من 20 قارئاً). وعند الضغط على رقم الآية ثم «التفسير» تنتقل بين ثمانية كتب تفسير من القائمة داخل النافذة، ويُحفظ اختيارك.',
      'dedication_title': 'إهداء',
      'dedication_body': 'هذا التطبيق صدقة جارية عن روح أمي الغالية،\nرحمها الله وأسكنها فسيح جناته.\nولا تنسوها من صالح دعائكم.',
      'dedication_dua': 'اللَّهُمَّ اغْفِرْ لَهَا وَارْحَمْهَا وَعَافِهَا وَاعْفُ عَنْهَا',
    },
    'en': {
      'azan_title': 'Adhan & Notifications Management',
      'azan_sub': 'Adhan Permissions & Activation',
      'azan_desc': 'Control prayer times and adhan system notifications.',
      'enable_azan_notif': 'Enable Adhan Sounds & Notifications',
      'save_close': 'Save & Close',
      'extra_services': '🕌 Additional Services & Preferences',
      'qibla_dir': 'Qibla Direction',
      'sources_title': 'Sources & Credits',
      'azan_notif': 'Adhan Permissions & Settings',
      'pick_search': 'Search...',
      'country': 'Country',
      'city': 'City',
      'tafsir_download': 'Download for offline reading',
      'tafsir_done': '✅ Tafsir downloaded for offline use!',
      'tafsir_error': '❌ Error',
      'azan_on': 'On',
      'azan_off': 'Off',
      'perm_notif': 'App notifications',
      'perm_exact': 'Alarms & reminders (for exact Adhan time)',
      'perm_ok': 'Granted',
      'perm_missing': 'Not granted',
      'perm_fix': 'Enable',
      'perm_refresh': 'Refresh status',
      'azan_test': 'Test Adhan in one minute',
      'azan_test_set': 'Test alert scheduled in one minute',
      'battery_tip': 'If the Adhan is late or silent: enable “Alarms & reminders”, set the app battery to “Unrestricted”, and allow auto-start in your phone settings.',
      'help_title': '📖 App Guide & Help',
      'help_q1_t': 'Ayat Al-Kursi with Reciter Audio',
      'help_q1_d': 'Tap the speaker icon on the right of the smart ticker to hear Ayat Al-Kursi with scrolling text. Turn on the repeat icon to loop it until you stop it. Flip the phone face down to stop the audio instantly.',
      'help_q2_t': 'Interactive Smart Ticker',
      'help_q2_d': 'Tap any Ayah, Adhkar, or prayer prompt in the scrolling ticker to jump directly to its screen.',
      'help_q3_t': 'Analog Clock in One Tap',
      'help_q3_d': 'Tap the digital clock on the main screen to see the classic analog clock, and double-tap it for the royal design.',
      'help_q4_t': 'Flip-to-Mute Adhan',
      'help_q4_d': 'During Adhan ring/notification, flip phone face down to mute audio immediately.',
      'help_q5_t': 'Horizontal / Vertical Reading Mode',
      'help_q5_d': 'Use the toggle icon to switch Quran and Adhkar viewing mode.',
      'help_q6_t': 'Offline Tafsir Download',
      'help_q6_d': 'Download any of the eight tafsir books (Al-Muyassar, Al-Jalalayn, As-Saadi, Ibn Kathir, Al-Waseet, Al-Baghawi, Al-Qurtubi, At-Tabari) from settings and read it offline.',
      'help_q7_t': 'Qibla, Sebha, Themes & Bookmarks',
      'help_q7_d': 'Access accurate Qibla compass, digital rosary, and switch themes.',
      'help_q8_t': 'Copy, Tafsir & Share Ayahs & Adhkar',
      'help_q8_d': 'You can copy and share any Zikr or Ayah as text or a card. To copy, interpret, or share an Ayah, simply tap directly on the "Ayah number".',
      'help_q9_t': 'Adhan Notifications & Permissions',
      'help_q9_d': 'Enable notifications from the Adhan settings to receive the prayer alert with the Adhan sound on time.',
      'help_q10_t': 'Names of Allah',
      'help_q10_d': 'Open “Names of Allah” from the home screen, tap any name to read its meaning, then use the “Share as image” button to send a framed card of the name and its meaning.',
      'help_q11_t': 'Choose the Reciter & Tafsir in the Mushaf',
      'help_q11_d': 'In the Mushaf audio settings pick your reciter from the dropdown (20+ reciters). Tap an ayah number then “Tafsir” to switch between eight tafsir books inside the window; your choice is remembered.',
      'dedication_title': 'Dedication',
      'dedication_body': 'This app is an ongoing charity (Sadaqah Jariyah) for the soul of my beloved mother.\nMay Allah have mercy on her and grant her the vastness of Paradise.\nPlease remember her in your prayers.',
      'dedication_dua': 'اللَّهُمَّ اغْفِرْ لَهَا وَارْحَمْهَا وَعَافِهَا وَاعْفُ عَنْهَا',
    },
    'fr': {
      'azan_title': 'Gestion des Adhans & Notifications',
      'azan_sub': 'Permissions & Activation',
      'azan_desc': 'Contrôler les horaires de prière et les notifications.',
      'enable_azan_notif': 'Activer les sons et notifications de l\'Adhan',
      'save_close': 'Enregistrer & fermer',
      'extra_services': '🕌 Services & préférences supplémentaires',
      'qibla_dir': 'Direction Qibla',
      'sources_title': 'Sources et remerciements',
      'azan_notif': 'Paramètres Adhan & permissions',
      'pick_search': 'Rechercher...',
      'country': 'Pays',
      'city': 'Ville',
      'tafsir_download': 'Télécharger pour lire hors ligne',
      'tafsir_done': '✅ Tafsir téléchargé hors ligne !',
      'tafsir_error': '❌ Erreur',
      'azan_on': 'Activé',
      'azan_off': 'Désactivé',
      'perm_notif': 'Notifications de l\'application',
      'perm_exact': 'Alarmes et rappels (pour l\'heure exacte de l\'Adhan)',
      'perm_ok': 'Accordée',
      'perm_missing': 'Non accordée',
      'perm_fix': 'Activer',
      'perm_refresh': 'Actualiser',
      'azan_test': 'Tester l\'Adhan dans une minute',
      'azan_test_set': 'Alerte de test programmée dans une minute',
      'battery_tip': 'Si l\'Adhan est en retard ou silencieux : activez « Alarmes et rappels », réglez la batterie de l\'application sur « Sans restriction » et autorisez le démarrage automatique dans les réglages du téléphone.',
      'help_title': '📖 Guide & Aide',
      'help_q1_t': 'Ayat Al-Kursi avec audio du récitant',
      'help_q1_d': 'Appuyez sur l\'icône du haut-parleur à droite du bandeau pour écouter Ayat Al-Kursi avec le texte défilant. Activez la répétition pour la boucler. Retournez le téléphone pour couper le son.',
      'help_q2_t': 'Bandeau Intelligent Interactif',
      'help_q2_d': 'Appuyez sur un verset ou adhkar dans le défilement.',
      'help_q3_t': 'Horloge analogique en un geste',
      'help_q3_d': 'Appuyez sur l\'horloge numérique de l\'écran principal pour voir l\'horloge analogique classique, et appuyez deux fois pour le design royal.',
      'help_q4_t': 'Mode Silence par Retournement',
      'help_q4_d': 'Pendant l\'Adhan, retournez le téléphone pour couper le son.',
      'help_q5_t': 'Mode Horizontal / Vertical',
      'help_q5_d': 'Basculez l\'affichage du Coran et des Adhkar.',
      'help_q6_t': 'Téléchargement Tafsir Hors Ligne',
      'help_q6_d': 'Téléchargez l’un des huit livres de tafsir (Al-Muyassar, Al-Jalalayn, As-Saadi, Ibn Kathir, Al-Waseet, Al-Baghawi, Al-Qurtubi, At-Tabari) depuis les paramètres et lisez-le hors ligne.',
      'help_q7_t': 'Qibla, Sebha, Thèmes & Favoris',
      'help_q7_d': 'Utilisez la boussole et le chapelet numérique.',
      'help_q8_t': 'Copier, Tafsir et Partager',
      'help_q8_d': 'Copiez et partagez tout Zikr ou verset en texte ou carte. Pour copier, interpréter ou partager un verset, appuyez sur son "numéro".',
      'help_q9_t': 'Notifications de l\'Adhan et permissions',
      'help_q9_d': 'Activez les notifications dans les réglages de l\'Adhan pour recevoir l\'alerte de prière avec le son de l\'Adhan à l\'heure.',
      'help_q10_t': 'Les Noms d’Allah',
      'help_q10_d': 'Ouvrez « Noms d’Allah » depuis l’écran principal, touchez un nom pour lire sa signification, puis utilisez « Partager en image » pour envoyer une carte encadrée.',
      'help_q11_t': 'Choisir le récitant et le tafsir dans le Mushaf',
      'help_q11_d': 'Dans les réglages audio du Mushaf, choisissez votre récitant dans la liste déroulante (plus de 20). Touchez le numéro d’un verset puis « Tafsir » pour passer d’un des huit livres à l’autre ; votre choix est mémorisé.',
      'dedication_title': 'Dédicace',
      'dedication_body': 'Cette application est une aumône continue (Sadaqa Jariya) pour l’âme de ma mère bien-aimée.\nQu’Allah lui accorde Sa miséricorde et l’accueille dans Son vaste Paradis.\nN’oubliez pas de l’inclure dans vos invocations.',
      'dedication_dua': 'اللَّهُمَّ اغْفِرْ لَهَا وَارْحَمْهَا وَعَافِهَا وَاعْفُ عَنْهَا',
    },
    'hi': {
      'azan_title': 'अज़ान और सूचना प्रबंधन',
      'azan_sub': 'अज़ान अनुमति और सक्रियण',
      'azan_desc': 'सिस्टम सूचनाओं के माध्यम से प्रार्थना के समय को नियंत्रित करें।',
      'enable_azan_notif': 'अज़ान ध्वनि और सूचनाएं सक्षम करें',
      'save_close': 'सहेजें और बंद करें',
      'extra_services': '🕌 अतिरिक्त सेवाएं और प्राथमिकताएं',
      'qibla_dir': 'क़िबला दिशा',
      'sources_title': 'स्रोत और आभार',
      'azan_notif': 'अज़ान अनुमति और सेटिंग्स',
      'pick_search': 'खोजें...',
      'country': 'देश',
      'city': 'शहर',
      'tafsir_download': 'ऑफ़लाइन पढ़ने के लिए डाउनलोड करें',
      'tafsir_done': '✅ तफ़सीर ऑफ़लाइन डाउनलोड हो गई!',
      'tafsir_error': '❌ त्रुटि',
      'azan_on': 'चालू',
      'azan_off': 'बंद',
      'perm_notif': 'ऐप सूचनाएं',
      'perm_exact': 'अलार्म और रिमाइंडर (सटीक अज़ान समय के लिए)',
      'perm_ok': 'अनुमति मिली',
      'perm_missing': 'अनुमति नहीं',
      'perm_fix': 'चालू करें',
      'perm_refresh': 'स्थिति ताज़ा करें',
      'azan_test': 'एक मिनट बाद अज़ान का परीक्षण',
      'azan_test_set': 'एक मिनट में परीक्षण अलर्ट निर्धारित',
      'battery_tip': 'अज़ान देर से या बिना आवाज़ आए तो: “अलार्म और रिमाइंडर” चालू करें, ऐप की बैटरी “बिना प्रतिबंध” रखें और फ़ोन सेटिंग्स में ऑटो-स्टार्ट की अनुमति दें।',
      'help_title': '📖 सहायता मार्गदर्शिका',
      'help_q1_t': 'क़ारी की आवाज़ में आयत अल-कुर्सी',
      'help_q1_d': 'स्मार्ट पट्टी के दाईं ओर स्पीकर आइकन दबाकर आयत अल-कुर्सी सुनें। दोहराव आइकन से इसे बार-बार चलाएँ। रोकने के लिए फोन उल्टा करें।',
      'help_q2_t': 'इंटरेक्टिव स्मार्ट टिकर',
      'help_q2_d': 'स्क्रॉलिंग टिकर में किसी आयत या अज़कर पर टैप करें।',
      'help_q3_t': 'एक टच में एनालॉग घड़ी',
      'help_q3_d': 'मुख्य स्क्रीन पर डिजिटल घड़ी दबाएँ तो क्लासिक एनालॉग घड़ी दिखेगी, और दो बार दबाने पर रॉयल डिज़ाइन दिखेगा।',
      'help_q4_t': 'फ़ोन पलटकर अज़ान म्यूट करें',
      'help_q4_d': 'अज़ान के दौरान फ़ोन को नीचे की ओर पलटकर आवाज़ बंद करें।',
      'help_q5_t': 'क्षैतिज / लंबवत मोड',
      'help_q5_d': 'कुरान और अज़कर व्यू बदलें।',
      'help_q6_t': 'ऑफ़लाइन तफ़सीर डाउनलोड',
      'help_q6_d': 'सेटिंग्स से आठ तफ़सीर पुस्तकों (अल-मुयस्सर, अल-जलालैन, अस-सादी, इब्न कसीर, अल-वसीत, अल-बग़वी, अल-क़ुर्तुबी, अत-तबरी) में से कोई भी डाउनलोड करें और बिना इंटरनेट पढ़ें।',
      'help_q7_t': 'क़िबला, तस्बीह, थीम और बुकमार्क',
      'help_q7_d': 'क़िबला कंपास और डिजिटल तस्बीह का उपयोग करें।',
      'help_q8_t': 'कॉपी, तफ़सीर और शेयर करें',
      'help_q8_d': 'आप किसी भी अज़कर या आयत को टेक्स्ट या कार्ड के रूप में शेयर कर सकते हैं। आयत को कॉपी, तफ़सीर या शेयर करने के लिए सीधे "आयत नंबर" पर टैप करें।',
      'help_q9_t': 'अज़ान सूचनाएं और अनुमतियां',
      'help_q9_d': 'अज़ान सेटिंग्स से सूचनाएं सक्षम करें ताकि नमाज़ के समय अज़ान की आवाज़ के साथ अलर्ट मिले।',
      'help_q10_t': 'अल्लाह के नाम',
      'help_q10_d': 'मुख्य स्क्रीन से «अल्लाह के नाम» खोलें, किसी भी नाम पर टैप करके उसका अर्थ पढ़ें, फिर «तस्वीर के रूप में शेयर करें» बटन से नाम और अर्थ वाला सजा हुआ कार्ड भेजें।',
      'help_q11_t': 'मुसहफ़ में क़ारी और तफ़सीर चुनें',
      'help_q11_d': 'मुसहफ़ की ऑडियो सेटिंग्स में ड्रॉपडाउन से अपना क़ारी चुनें (20 से अधिक)। आयत नंबर दबाकर «तफ़सीर» खोलें और विंडो के भीतर आठ तफ़सीर पुस्तकों में से चुनें; आपकी पसंद याद रखी जाती है।',
      'dedication_title': 'समर्पण',
      'dedication_body': 'यह ऐप मेरी प्यारी माँ की रूह के लिए सदक़ा-ए-जारिया है।\nअल्लाह उन पर रहम फ़रमाए और उन्हें जन्नत में आला मक़ाम दे।\nउन्हें अपनी दुआओं में याद रखिएगा।',
      'dedication_dua': 'اللَّهُمَّ اغْفِرْ لَهَا وَارْحَمْهَا وَعَافِهَا وَاعْفُ عَنْهَا',
    },
  };

  Map<String, String> get _t => _settingsDict[_selectedLanguage] ?? _settingsDict['ar']!;

  VoidCallback? _azanRefresh; // يحدّث حالة الأذونات في نافذة الأذان عند العودة من إعدادات النظام

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
    _loadCities();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _azanRefresh?.call();
    }
  }

  void _openQiblaScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QiblaScreen()),
    );
  }


  // ===========================================================================
  // 🌟 التصميم الجديد
  // ===========================================================================

  _SetPalette get _pal {
    switch (_selectedTheme) {
      case 'dark':
        return const _SetPalette(
          overlay: Color(0xEB101010),
          pattern: Color(0x14D4B24C),
          gold: Color(0xFFD4B24C),
          tileA: Color(0xFF262626),
          tileB: Color(0xFF1A1A1A),
          text: Color(0xFFF3ECDA),
          muted: Color(0xFFA8A08C),
        );
      case 'green':
        return const _SetPalette(
          overlay: Color(0xD9E8F5E9),
          pattern: Color(0x1A1B5E20),
          gold: Color(0xFF9A7B16),
          tileA: Color(0xFFFFFFFF),
          tileB: Color(0xFFEAF5EA),
          text: Color(0xFF1B3A1F),
          muted: Color(0xFF4E6B52),
        );
      case 'colorful':
        return const _SetPalette(
          overlay: Color(0xEB0F172A),
          pattern: Color(0x14FFD166),
          gold: Color(0xFFFFD166),
          tileA: Color(0xFF1E293B),
          tileB: Color(0xFF172033),
          text: Color(0xFFF1F5F9),
          muted: Color(0xFF94A3B8),
        );
      default:
        return const _SetPalette(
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

  static const Color _onGold = Color(0xFF3E2A12);
  static const List<Color> _goldGradient = [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)];

  // يحذف الرموز التعبيرية من بداية العنوان (الأيقونة صارت منفصلة)
  String _clean(String text) =>
      text.replaceFirst(RegExp(r'^[^\p{L}\p{N}]+', unicode: true), '').trim();

  // ظهور متدرج لعناصر الشاشة
  Widget _entry(int index, Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (context, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: c),
      ),
      child: child,
    );
  }

  Widget _medallion(IconData icon, {double size = 38}) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: _goldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Icon(icon, size: size * 0.55, color: _onGold),
    );
  }

  Widget _ornamentDivider(_SetPalette p) {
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

  Widget _buildHeader(_SetPalette p, AppLocalizations? localization) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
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
                      localization?.translate('settings') ?? "الإعدادات",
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
          _ornamentDivider(p),
        ],
      ),
    );
  }

  // بطاقة قسم: ميدالية أيقونة + عنوان + فاصل ذهبي + المحتوى
  Widget _section(_SetPalette p, IconData icon, String title, Widget child) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), offset: const Offset(0, 4), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _medallion(icon),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, fontWeight: FontWeight.bold, color: p.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: p.gold.withValues(alpha: 0.25)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  // حقل اختيار قابل للضغط (يفتح قائمة بحث)
  Widget _pickerField(_SetPalette p, {required String label, required String value, required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: p.gold.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.gold.withValues(alpha: 0.4), width: 1.1),
          ),
          child: Row(
            children: [
              Icon(icon, color: p.gold, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: p.muted)),
                    Text(
                      value.isEmpty ? '—' : value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14.5, fontWeight: FontWeight.bold, color: p.text),
                    ),
                  ],
                ),
              ),
              Icon(Icons.unfold_more_rounded, color: p.gold.withValues(alpha: 0.85), size: 22),
            ],
          ),
        ),
      ),
    );
  }

  // نافذة اختيار مع بحث (للدول والمدن)
  Future<void> _showPicker({
    required String title,
    required List<String> items,
    required String current,
    required ValueChanged<String> onSelected,
  }) async {
    final _SetPalette p = _pal;
    String query = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            final String q = query.trim().toLowerCase();
            final List<String> filtered =
            q.isEmpty ? items : items.where((e) => e.toLowerCase().contains(q)).toList();

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(sheetContext).size.height * 0.72,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border(top: BorderSide(color: p.gold.withValues(alpha: 0.7), width: 1.6)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(color: p.gold.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(4)),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.text),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close_rounded, color: p.muted),
                            onPressed: () => Navigator.pop(sheetContext),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        onChanged: (v) => setSheet(() => query = v),
                        style: TextStyle(color: p.text, fontSize: 14),
                        cursorColor: p.gold,
                        decoration: InputDecoration(
                          hintText: _t['pick_search'],
                          hintStyle: TextStyle(color: p.muted),
                          prefixIcon: Icon(Icons.search_rounded, color: p.gold),
                          filled: true,
                          fillColor: p.gold.withValues(alpha: 0.08),
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.gold.withValues(alpha: 0.4))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.gold.withValues(alpha: 0.4))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.gold, width: 1.6)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final String item = filtered[index];
                          final bool selected = item == current;
                          return ListTile(
                            dense: true,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            tileColor: selected ? p.gold.withValues(alpha: 0.14) : null,
                            title: Text(
                              item,
                              style: TextStyle(
                                fontFamily: 'KSARegularBold',
                                fontSize: 14.5,
                                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                                color: selected ? p.gold : p.text,
                              ),
                            ),
                            trailing: selected ? Icon(Icons.check_circle_rounded, color: p.gold, size: 20) : null,
                            onTap: () {
                              Navigator.pop(sheetContext);
                              onSelected(item);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // شبكة اختيار من عمودين متساويين (للغة والتفسير)
  Widget _choiceGrid(_SetPalette p, List<(String, String)> items, String selectedId, void Function(String) onSelect) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double w = (c.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (String, String) it in items)
              SizedBox(
                width: w,
                height: 46,
                child: _choiceTile(p, it.$2, selectedId == it.$1, () => onSelect(it.$1)),
              ),
          ],
        );
      },
    );
  }

  Widget _choiceTile(_SetPalette p, String label, bool selected, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            gradient: selected ? const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]) : null,
            color: selected ? null : p.gold.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.gold.withValues(alpha: selected ? 0.9 : 0.4), width: 1.2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded, size: 16, color: _onGold),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'KSARegularBold',
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: selected ? _onGold : p.text,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // بطاقة الإهداء
  Widget _buildDedicationCard(_SetPalette p) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.3),
      ),
      child: Column(
        children: [
          Icon(Icons.auto_awesome_rounded, color: p.gold, size: 22),
          const SizedBox(height: 6),
          Text(
            _t['dedication_title']!,
            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, fontWeight: FontWeight.bold, color: p.gold),
          ),
          const SizedBox(height: 8),
          Container(height: 1, width: 80, color: p.gold.withValues(alpha: 0.4)),
          const SizedBox(height: 10),
          Text(
            _t['dedication_body']!,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, height: 1.9, color: p.text),
          ),
          const SizedBox(height: 10),
          Text(
            _t['dedication_dua']!,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 19, height: 1.9, color: p.gold),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationBody(_SetPalette p) {
    return Column(
      children: [
        _pickerField(
          p,
          label: _t['country']!,
          value: selectedCountry,
          icon: Icons.public_rounded,
          onTap: () => _showPicker(
            title: _t['country']!,
            items: _countries,
            current: selectedCountry,
            onSelected: (val) => _updateCitiesForCountry(val),
          ),
        ),
        const SizedBox(height: 10),
        _pickerField(
          p,
          label: _t['city']!,
          value: selectedCity,
          icon: Icons.location_city_rounded,
          onTap: () => _showPicker(
            title: _t['city']!,
            items: _citiesInSelectedCountry,
            current: selectedCity,
            onSelected: (val) => setState(() => selectedCity = val),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageBody(_SetPalette p) {
    const List<(String, String)> langs = [
      ('ar', 'العربية'),
      ('en', 'English'),
      ('fr', 'Français'),
      ('hi', 'हिन्दी'),
    ];
    return _choiceGrid(p, langs, _selectedLanguage, (String id) {
      setState(() => _selectedLanguage = id);
      NourAlHudaApp.setLocale(context, Locale(id));
    });
  }

  Widget _buildThemeBody(_SetPalette p, AppLocalizations? localization) {
    final List<(String, String, List<Color>)> themes = [
      ('classic', localization?.translate('theme_classic') ?? "الخشبي الكلاسيكي", const [Color(0xFF4E3B33), Color(0xFFB88426)]),
      ('dark', localization?.translate('theme_dark') ?? "الليلي الداكن", const [Color(0xFF1A1A1A), Color(0xFFD4B24C)]),
      ('green', localization?.translate('theme_green') ?? "الأخضر الهادئ", const [Color(0xFF1F6B27), Color(0xFFE8F5E9)]),
      ('colorful', localization?.translate('theme_colorful') ?? "الملون الحيوي", const [Color(0xFF1E3A8A), Color(0xFFFFD166)]),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (String, String, List<Color>) t in themes)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _themeTile(p, t.$1, t.$2, t.$3),
            ),
          ),
      ],
    );
  }

  Widget _themeTile(_SetPalette p, String id, String name, List<Color> colors) {
    final bool selected = _selectedTheme == id;
    return GestureDetector(
      onTap: () => _updateThemeColors(id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
        decoration: BoxDecoration(
          color: selected ? p.gold.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.gold.withValues(alpha: selected ? 0.9 : 0.25), width: selected ? 1.6 : 1.0),
        ),
        child: Column(
          children: [
            SizedBox(
              width: 50,
              height: 50,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                      border: Border.all(color: p.gold.withValues(alpha: 0.8), width: 1.4),
                    ),
                  ),
                  if (selected)
                    const Icon(Icons.check_circle_rounded, color: Colors.white, size: 24, shadows: [Shadow(color: Colors.black54, blurRadius: 4)]),
                ],
              ),
            ),
            const SizedBox(height: 7),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'KSARegularBold',
                fontSize: 11,
                height: 1.25,
                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                color: selected ? p.gold : p.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadTafsir() async {
    setState(() {
      _isDownloadingTafseer = true;
      _downloadProgress = 0.0;
    });
    final BuildContext currentContext = context;
    try {
      await QuranDbHelper.downloadFullBook(
        bookId: _selectedTafseer,
        onProgress: (progress) {
          if (mounted) setState(() => _downloadProgress = progress);
        },
      );
      if (!currentContext.mounted) return;
      ScaffoldMessenger.of(currentContext).showSnackBar(
        SnackBar(content: Text(_t['tafsir_done']!), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!currentContext.mounted) return;
      ScaffoldMessenger.of(currentContext).showSnackBar(
        SnackBar(content: Text("${_t['tafsir_error']}: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isDownloadingTafseer = false);
    }
  }

  String _tafsirLabel(TafseerBook b, AppLocalizations? loc) {
    if (b.id == 'muyassar') return loc?.translate('tafsir_muyassar') ?? b.name;
    if (b.id == 'jalalayn') return loc?.translate('tafsir_jalalayn') ?? b.name;
    return (_selectedLanguage == 'ar' || b.en.isEmpty) ? b.name : b.en;
  }

  Widget _buildTafsirBody(_SetPalette p, AppLocalizations? localization) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _choiceGrid(
          p,
          [for (final TafseerBook b in QuranDbHelper.tafseerBooks) (b.id, _tafsirLabel(b, localization))],
          _selectedTafseer,
              (String id) => setState(() => _selectedTafseer = id),
        ),
        const SizedBox(height: 14),
        if (_isDownloadingTafseer)
          Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _downloadProgress <= 0 ? null : _downloadProgress,
                  minHeight: 9,
                  backgroundColor: p.gold.withValues(alpha: 0.18),
                  valueColor: AlwaysStoppedAnimation<Color>(p.gold),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "${(_downloadProgress * 100).toStringAsFixed(0)}%",
                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, fontWeight: FontWeight.bold, color: p.gold),
              ),
            ],
          )
        else
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _downloadTafsir,
              child: Ink(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                decoration: BoxDecoration(
                  color: p.gold.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.download_rounded, color: p.gold, size: 22),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _t['tafsir_download']!,
                        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // سطر خدمة قابل للضغط (قبلة، أذان، مساعدة...)
  Widget _actionTile(_SetPalette p, {required IconData icon, required String title, String? status, Color? statusColor, required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: p.gold.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.gold.withValues(alpha: 0.3), width: 1.0),
          ),
          child: Row(
            children: [
              _medallion(icon, size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: p.text),
                ),
              ),
              if (status != null)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: (statusColor ?? p.gold).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, fontWeight: FontWeight.bold, color: statusColor ?? p.gold),
                  ),
                ),
              Icon(Icons.chevron_left_rounded, color: p.gold.withValues(alpha: 0.85), size: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton(_SetPalette p, String text) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _saveAllSettings,
        child: Ink(
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)]),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: p.gold.withValues(alpha: 0.35), offset: const Offset(0, 5), blurRadius: 12)],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded, color: _onGold, size: 24),
                const SizedBox(width: 8),
                Text(
                  text,
                  style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: _onGold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // نافذة الأذان والتنبيهات (مع فحص الأذونات وتجربة)
  // ===========================================================================

  void _openAzanSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isAdhanEnabled = prefs.getBool('azan_notifications_enabled') ?? true;

    // نطلب إذن الإشعارات عند فتح هذه الشاشة بالذات (توقيت متوقع للمستخدم)
    if (_isAdhanEnabled) {
      await NotificationService.instance.requestAzanPermissions();
    }

    if (!mounted) return;
    final BuildContext screenContext = context;
    final _SetPalette p = _pal;

    bool notifOk = true;
    bool exactOk = true;
    bool loadedOnce = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            Future<void> refresh() async {
              final bool n = await NotificationService.instance.areNotificationsEnabled();
              final bool e = await NotificationService.instance.canScheduleExactAlarms();
              if (!mounted) return;
              setSheet(() {
                notifOk = n;
                exactOk = e;
              });
            }

            _azanRefresh = refresh;
            if (!loadedOnce) {
              loadedOnce = true;
              refresh();
            }

            Widget permRow(String label, bool ok, VoidCallback onFix) {
              final Color statusColor = ok ? const Color(0xFF2E9E57) : const Color(0xFFD64545);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4), width: 1.0),
                ),
                child: Row(
                  children: [
                    Icon(ok ? Icons.check_circle_rounded : Icons.error_rounded, color: statusColor, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, fontWeight: FontWeight.bold, color: p.text)),
                          Text(
                            ok ? _t['perm_ok']! : _t['perm_missing']!,
                            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: statusColor, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    if (!ok)
                      TextButton(
                        onPressed: onFix,
                        style: TextButton.styleFrom(foregroundColor: p.gold),
                        child: Text(_t['perm_fix']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
              );
            }

            return Container(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.9),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(top: BorderSide(color: p.gold.withValues(alpha: 0.7), width: 1.6)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(color: p.gold.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(4)),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _medallion(Icons.notifications_active_rounded, size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_t['azan_title']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.text)),
                                Text(_t['azan_desc']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted, height: 1.4)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.gold.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.gold.withValues(alpha: 0.35), width: 1.0),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(_t['enable_azan_notif']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
                            ),
                            Switch(
                              value: _isAdhanEnabled,
                              activeThumbColor: p.gold,
                              onChanged: (val) async {
                                if (val) {
                                  await NotificationService.instance.requestAzanPermissions();
                                }

                                setSheet(() => _isAdhanEnabled = val);
                                await prefs.setBool('azan_notifications_enabled', val);

                                // الحفظ والتنفيذ التلقائي فور تغيير حالة المفتاح
                                if (val) {
                                  final Map<String, dynamic> cityData = _allCities.firstWhere(
                                        (c) => c['city'] == selectedCity,
                                    orElse: () => <String, dynamic>{},
                                  );

                                  final double lat = cityData.isNotEmpty
                                      ? (double.tryParse(cityData['lat'].toString()) ?? 24.7136)
                                      : 24.7136;
                                  final double lng = cityData.isNotEmpty
                                      ? (double.tryParse(cityData['lng'].toString()) ?? 46.6753)
                                      : 46.6753;

                                  await NotificationService.instance.scheduleAllPrayers(
                                    city: selectedCity,
                                    lat: lat,
                                    lng: lng,
                                  );
                                } else {
                                  await NotificationService.instance.cancelAll();
                                }
                                refresh();
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      permRow(_t['perm_notif']!, notifOk, () async {
                        await NotificationService.instance.requestAzanPermissions();
                        refresh();
                      }),
                      permRow(_t['perm_exact']!, exactOk, () async {
                        await NotificationService.instance.openExactAlarmSettings();
                        refresh();
                      }),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: refresh,
                          style: TextButton.styleFrom(foregroundColor: p.gold),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text(_t['perm_refresh']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            await NotificationService.instance.testNotification();
                            if (!screenContext.mounted) return;
                            ScaffoldMessenger.of(screenContext).showSnackBar(
                              SnackBar(content: Text(_t['azan_test_set']!), backgroundColor: Colors.green),
                            );
                          },
                          child: Ink(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: p.gold.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.2),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.play_circle_outline_rounded, color: p.gold, size: 22),
                                const SizedBox(width: 8),
                                Text(_t['azan_test']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: p.gold.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.battery_alert_rounded, color: p.gold, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _t['battery_tip']!,
                                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted, height: 1.55),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    _azanRefresh = null;
    if (mounted) setState(() {});
  }

  // ===========================================================================
  // دليل الاستخدام
  // ===========================================================================

  void _showHelpBottomSheet() {
    final _SetPalette p = _pal;

    final List<(IconData, Color, String, String)> items = [
      (Icons.volume_up_rounded, const Color(0xFFB8860B), _t['help_q1_t']!, _t['help_q1_d']!),
      (Icons.touch_app_rounded, const Color(0xFF1976D2), _t['help_q2_t']!, _t['help_q2_d']!),
      (Icons.watch_later_outlined, const Color(0xFFD4AF37), _t['help_q3_t']!, _t['help_q3_d']!),
      (Icons.screen_rotation_rounded, const Color(0xFFD32F2F), _t['help_q4_t']!, _t['help_q4_d']!),
      (Icons.view_agenda_rounded, const Color(0xFF2E7D32), _t['help_q5_t']!, _t['help_q5_d']!),
      (Icons.download_rounded, const Color(0xFF00796B), _t['help_q6_t']!, _t['help_q6_d']!),
      (Icons.explore_rounded, const Color(0xFF8D6E63), _t['help_q7_t']!, _t['help_q7_d']!),
      (Icons.share_rounded, const Color(0xFFC2185B), _t['help_q8_t']!, _t['help_q8_d']!),
      (Icons.notifications_active_rounded, const Color(0xFF673AB7), _t['help_q9_t']!, _t['help_q9_d']!),
      (Icons.auto_awesome_rounded, const Color(0xFF0097A7), _t['help_q10_t']!, _t['help_q10_d']!),
      (Icons.record_voice_over_rounded, const Color(0xFF5D4037), _t['help_q11_t']!, _t['help_q11_d']!),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return Container(
          height: MediaQuery.of(sheetContext).size.height * 0.86,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(top: BorderSide(color: p.gold.withValues(alpha: 0.7), width: 1.6)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(color: p.gold.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(4)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 10, 6),
                child: Row(
                  children: [
                    _medallion(Icons.menu_book_rounded, size: 38),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _clean(_t['help_title']!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 16.5, fontWeight: FontWeight.bold, color: p.text),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: p.muted),
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                  ],
                ),
              ),
              Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 18), color: p.gold.withValues(alpha: 0.3)),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  children: [
                    for (final (IconData, Color, String, String) it in items)
                      _buildHelpItem(p, icon: it.$1, color: it.$2, title: it.$3, description: it.$4),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHelpItem(_SetPalette p, {required IconData icon, required Color color, required String title, required String description}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.gold.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.gold.withValues(alpha: 0.28), width: 1.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.14), shape: BoxShape.circle),
            child: Center(child: _PulseIconWidget(icon: icon, color: color)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: p.text)),
                const SizedBox(height: 4),
                Text(description, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, color: p.muted, height: 1.6)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _launchMessenger() async {
    final Uri url = Uri.parse('https://m.me/100007130742104');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint("خطأ في فتح الماسنجر: $e");
    }
  }

  void _shareAppWithHeart() async {
    final Map<String, String> shareMessages = {
      'ar': "✨ تطبيق (نور الهدى) رفيقك اليومي للذكر والقرآن ومواقيت الصلاة.\nحمل التطبيق الآن:\nhttps://play.google.com/store/apps/details?id=com.nour.alhuda.app",
      'en': "✨ Nour Al-Huda app is your daily companion for Zikr, Quran, and prayer times.\nDownload the app now:\nhttps://play.google.com/store/apps/details?id=com.nour.alhuda.app",
      'fr': "✨ L'application Nour Al-Huda est votre compagnon quotidien pour le Zikr, le Coran et les heures de prière.\nTéléchargez l'application :\nhttps://play.google.com/store/apps/details?id=com.nour.alhuda.app",
      'hi': "✨ नूर अल-हुदा ऐप ज़िक्र, कुरान और नमाज़ के समय के लिए आपका दैनिक साथी है।\nअब ऐप डाउनलोड करें:\nhttps://play.google.com/store/apps/details?id=com.nour.alhuda.app",
    };
    final String message = shareMessages[_selectedLanguage] ?? shareMessages['ar']!;
    final String encodedText = Uri.encodeComponent(message);
    final Uri whatsappUrl = Uri.parse("whatsapp://send?text=$encodedText");
    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl);
      } else {
        await launchUrl(Uri.parse("https://api.whatsapp.com/send?text=$encodedText"), mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint("خطأ في المشاركة: $e");
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedLanguage = prefs.getString('selected_language') ?? 'ar';
      selectedCountry = prefs.getString('country') ?? 'Saudi Arabia';
      selectedCity = prefs.getString('city') ?? 'Riyadh';
      _selectedTheme = prefs.getString('app_theme') ?? 'classic';
      String loadedTafseer = prefs.getString('selected_tafseer') ?? 'muyassar';
      _selectedTafseer = QuranDbHelper.tafseerBooks.any((TafseerBook b) => b.id == loadedTafseer) ? loadedTafseer : 'muyassar';
      _isAdhanEnabled = prefs.getBool('azan_notifications_enabled') ?? true;
      _updateThemeColors(_selectedTheme);
    });
  }

  void _updateThemeColors(String theme) {
    setState(() {
      _selectedTheme = theme;
      if (theme == 'dark') {
        backgroundColor = const Color(0xFF121212);
        primaryColor = const Color(0xFFCFB53B);
        shadowColor = const Color(0xFF333333);
      } else if (theme == 'green') {
        backgroundColor = const Color(0xFFE8F5E9);
        primaryColor = const Color(0xFF2E7D32);
        shadowColor = const Color(0xFF1B5E20);
      } else if (theme == 'colorful') {
        backgroundColor = const Color(0xFF0F172A); // خلفية كحلية جذابة للثيم الملون
        primaryColor = const Color(0xFF00E5FF);     // سماوي مضيء
        shadowColor = const Color(0xFF1E3A8A);
      } else {
        backgroundColor = const Color(0xFFFDF5E6);
        primaryColor = const Color(0xFF8D6E63);
        shadowColor = const Color(0xFF5D4037);
      }
    });
  }

  Future<void> _loadCities() async {
    final List<Map<String, dynamic>> dbCities = await QuranDbHelper.getAllCities();
    if (mounted) {
      setState(() {
        if (dbCities.isNotEmpty) {
          _allCities = dbCities;
          _countries = _allCities.map((e) => e['country'].toString()).toSet().toList();
          _updateCitiesForCountry(selectedCountry, initialize: true);
        } else {
          _allCities = [{"city": "Riyadh", "country": "Saudi Arabia", "lat": 24.7136, "lng": 46.6753}];
          _countries = ["Saudi Arabia"];
          _citiesInSelectedCountry = ["Riyadh"];
        }
      });
    }
  }

  void _updateCitiesForCountry(String country, {bool initialize = false}) {
    setState(() {
      selectedCountry = country;
      _citiesInSelectedCountry = _allCities
          .where((e) => e['country'] == country)
          .map((e) => e['city'].toString())
          .toList();

      if (_citiesInSelectedCountry.isNotEmpty) {
        if (initialize) {
          SharedPreferences.getInstance().then((prefs) {
            String savedCity = prefs.getString('city') ?? 'Riyadh';

            if (_citiesInSelectedCountry.contains(savedCity)) {
              setState(() => selectedCity = savedCity);
            } else if (_citiesInSelectedCountry.contains('Riyadh')) {
              setState(() => selectedCity = 'Riyadh');
            } else {
              setState(() => selectedCity = _citiesInSelectedCountry.first);
            }
          });
        } else {
          selectedCity = (_citiesInSelectedCountry.contains('Riyadh') && country == 'Saudi Arabia')
              ? 'Riyadh'
              : _citiesInSelectedCountry.first;
        }
      } else {
        selectedCity = '';
      }
    });
  }

  Future<void> _saveAllSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', _selectedLanguage);
    await prefs.setString('app_theme', _selectedTheme);
    await prefs.setString('country', selectedCountry);
    await prefs.setString('city', selectedCity);
    await prefs.setString('selectedCity', selectedCity);
    await prefs.setString('selected_tafseer', _selectedTafseer);

    final Map<String, dynamic> cityData = _allCities.firstWhere(
          (c) => c['city'] == selectedCity,
      orElse: () => <String, dynamic>{},
    );

    if (cityData.isNotEmpty) {
      double lat = double.tryParse(cityData['lat'].toString()) ?? 24.7136;
      double lng = double.tryParse(cityData['lng'].toString()) ?? 46.6753;
      await prefs.setDouble('latitude', lat);
      await prefs.setDouble('longitude', lng);
    }

    await WidgetService.updateAll();

    if (!mounted) return;
    NourAlHudaApp.setLocale(context, Locale(_selectedLanguage));
    NourAlHudaApp.setTheme(context, _selectedTheme);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(localizationMessage(context)), backgroundColor: Colors.green),
    );

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
    );
  }

  String localizationMessage(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return localization?.translate('settings_saved_success') ?? "✅ تم حفظ الإعدادات وتحديث التطبيق بنجاح";
  }


  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final _SetPalette p = _pal;

    final List<Widget> sections = [
      _section(p, Icons.public_rounded, _clean(localization?.translate('location_section') ?? "الدولة والموقع"), _buildLocationBody(p)),
      _section(p, Icons.translate_rounded, _clean(localization?.translate('app_language') ?? "لغة التطبيق"), _buildLanguageBody(p)),
      _section(p, Icons.palette_rounded, _clean(localization?.translate('theme_section') ?? "مظهر وثيم التطبيق"), _buildThemeBody(p, localization)),
      _section(p, Icons.auto_stories_rounded, _clean(localization?.translate('tafsir_section') ?? "التفسير الافتراضي والتحميل أوفلاين"), _buildTafsirBody(p, localization)),
      _section(
        p,
        Icons.mosque_rounded,
        _clean(_t['extra_services']!),
        Column(
          children: [
            _actionTile(p, icon: Icons.explore_rounded, title: _t['qibla_dir']!, onTap: _openQiblaScreen),
            const SizedBox(height: 8),
            _actionTile(
              p,
              icon: Icons.notifications_active_rounded,
              title: _t['azan_notif']!,
              status: _isAdhanEnabled ? _t['azan_on'] : _t['azan_off'],
              statusColor: _isAdhanEnabled ? const Color(0xFF2E9E57) : const Color(0xFFD64545),
              onTap: _openAzanSettings,
            ),
            const SizedBox(height: 8),
            _actionTile(p, icon: Icons.widgets_rounded, title: _selectedLanguage == 'ar' ? '\u0623\u0636\u0641 \u0648\u064A\u062F\u062C\u062A \u0627\u0644\u0635\u0644\u0627\u0629' : 'Add prayer widget', onTap: WidgetService.pinPrayerWidget),
            const SizedBox(height: 8),
            _actionTile(p, icon: Icons.add_to_home_screen_rounded, title: _selectedLanguage == 'ar' ? '\u0623\u0636\u0641 \u0648\u064A\u062F\u062C\u062A \u0627\u0644\u0623\u0630\u0643\u0627\u0631' : 'Add azkar widget', onTap: WidgetService.pinAzkarWidget),
          ],
        ),
      ),
      _section(
        p,
        Icons.support_agent_rounded,
        _clean(localization?.translate('support_section') ?? "التواصل والدعم"),
        Column(
          children: [
            _actionTile(p, icon: Icons.help_outline_rounded, title: localization?.translate('help_guide_title') ?? "دليل الاستخدام", onTap: _showHelpBottomSheet),
            const SizedBox(height: 8),
            _actionTile(p, icon: Icons.share_rounded, title: localization?.translate('share_app_title') ?? "مشاركة التطبيق", onTap: _shareAppWithHeart),
            const SizedBox(height: 8),
            _actionTile(p, icon: Icons.chat_bubble_outline_rounded, title: localization?.translate('messenger_title') ?? "تواصل معنا", onTap: _launchMessenger),
            const SizedBox(height: 8),
            _actionTile(
              p,
              icon: Icons.verified_rounded,
              title: _t['sources_title']!,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SourcesScreen())),
            ),
          ],
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
          Positioned.fill(child: Container(color: p.overlay)),
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _SetStarPainter(p.pattern)),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(p, localization),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    children: [
                      for (int i = 0; i < sections.length; i++)
                        _entry(i, Padding(padding: const EdgeInsets.only(bottom: 14), child: sections[i])),
                      _entry(sections.length, _buildSaveButton(p, localization?.translate('save_settings') ?? "حفظ الإعدادات")),
                      const SizedBox(height: 18),
                      _entry(sections.length + 1, _buildDedicationCard(p)),
                      const SizedBox(height: 24),
                    ],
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


class _SetPalette {
  final Color overlay;
  final Color pattern;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const _SetPalette({
    required this.overlay,
    required this.pattern,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });
}

// زخرفة هندسية (نجوم ثمانية) باهتة خلف المحتوى
class _SetStarPainter extends CustomPainter {
  final Color color;
  const _SetStarPainter(this.color);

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
  bool shouldRepaint(covariant _SetStarPainter oldDelegate) => oldDelegate.color != color;
}

class _PulseIconWidget extends StatefulWidget {
  final IconData icon;
  final Color color;
  const _PulseIconWidget({required this.icon, required this.color});

  @override
  State<_PulseIconWidget> createState() => _PulseIconWidgetTestState();
}

class _PulseIconWidgetTestState extends State<_PulseIconWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.25).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) => Transform.scale(scale: _scaleAnimation.value, child: Icon(widget.icon, color: widget.color, size: 22)),
    );
  }
}