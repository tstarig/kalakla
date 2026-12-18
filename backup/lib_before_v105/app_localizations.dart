import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  // 📖 قاموس الترجمات الكامل
  static final Map<String, Map<String, String>> _localizedValues = {
    'ar': {
      'app_title': 'نور الهدى',
      'ticker_1': '📖 بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      'ticker_2': '📖 الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      'ticker_3': '📖 الرَّحْمَٰنِ الرَّحِيمِ',
      'ticker_4': '📖 مَالِكِ يَوْمِ الدِّينِ',
      'ticker_5': '📖 إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
      'azkar_title': 'الأذكار',
      'remaining_label': 'المتبقي: ',
      'done_msg': 'تم بحمد الله',
      'copied_msg': 'تم النسخ إلى الحافظة',
      'settings_title': 'الاعدادات',
      'sebha_title': 'السبحة',
      'counter_label': 'عدد التسبيحات',
      'praise_btn': 'سبّح',
      'reset_btn': 'تصفير العداد',

      // ⚙️ مفاتيح الإعدادات والمواقيت والصلوات
      'settings': 'الإعدادات',
      'location_section': '🌍 الدولة والموقع',
      'language_section': 'لغة التطبيق',
      'save_settings': 'حفظ الإعدادات',
      'settings_saved_success': '✅ تم حفظ الإعدادات وتحديث التطبيق بنجاح',
      'loading_cities': 'جاري تحميل المدن...',
      'today_prayers': 'مواقيت اليوم',
      'prayer_times_title': 'مواقيت الصلاة',
      'location_and_timings': 'الموقع والمواقيت',
      'app_language': '🌐 لغة التطبيق',
      'remaining_to': 'متبقي على',

      // 🎨 مفاتيح ثيمات وإعدادات شاشة الإعدادات الجديدة
      'theme_section': '🎨 مظهر وثيم التطبيق',
      'theme_classic': 'الكلاسيك',
      'theme_dark': 'الداكن',
      'theme_green': 'الأخضر',
      'theme_colorful': 'الملون',
      'tafsir_section': '📖 التفسير الافتراضي والتحميل أوفلاين',
      'tafsir_muyassar': 'التفسير الميسر',
      'tafsir_jalalayn': 'تفسير الجلالين',
      'tafsir_download_success': '✅ تم تنزيل وحفظ التفسير أوفلاين بنجاح!',
      'support_section': '🤝 التواصل والدعم',
      'help_guide_title': '📖 دليل الاستخدام',
      'share_app_title': 'مشاركة التطبيق مع الأصدقاء',
      'messenger_title': 'تواصل معنا عبر الماسنجر',

      // 📖 مفاتيح دليل المساعدة (Help Guide Arabic)
      'help_fonts_title': 'تغيير الخطوط وحجم النص',
      'help_fonts_desc': 'من شاشة قراءة القرآن أو الأذكار، اضغط على أيقونة الإعدادات العلوية الموجودة على شكل حرفي (Tt) في الشريط العلوي لتفتح لك قائمة اختيار نوع الخط المفضل (حفص عثماني، مصحف المدينة، أو شهرزاد)، وتكبير أو تصغير حجم الآيات حسب راحتك.',
      'help_theme_title': 'تغيير المظهر والثيمات',
      'help_theme_desc': 'يمكنك التبديل بين المظهر الخشبي الكلاسيكي، الليلي الداكن المريح للعين، أو الأخضر الهادئ من قائمة الإعدادات الرئيسية.',
      'help_lang_title': 'تغيير لغة التطبيق',
      'help_lang_desc': 'يوفر التطبيق دعماً كاملاً لعدة لغات (العربية، الإنجليزية، الفرنسية، الهندية). حدد لغتك المفضلة من الإعدادات واضغط حفظ لتتغير الواجهة فوراً.',
      'help_tafsir_title': 'عرض التفسير والخيارات (هام جداً ⚠️)',
      'help_tafsir_desc': 'الكثير يخطئ ويضغط على نص الآية عبثاً! لفتح خيارات التفسير، التلاوة، أو النسخ: يجب الضغط مطولاً تحديداً على (رقم الآية المزين بالرمز ﴿﴾) في نهاية الآية وليس على نصها.',
      'help_audio_title': 'التلاوة الصوتية للآيات',
      'help_audio_desc': 'من نافذة خيارات الآية، اضغط على أيقونة السماعة لاستماع تلاوة الآية بصوت القارئ مباشرة بجودة عالية عبر الإنترنت.',
      'help_copy_title': 'نسخ ومشاركة الآيات',
      'help_copy_desc': 'يمكنك بضغطة زر واحدة نسخ أي آية مع رقمها بتنسيقها الصحيح ومشاركتها مع أصدقائك عبر وسائل التواصل الاجتماعي.',
      'help_support_title': 'للدعم الفني والاستفسارات عبر واتساب',

      // 🤝 مفاتيح مشاركة التطبيق والتواصل (كانت ناقصة وتظهر كمفتاح خام بالواجهة)
      'share_app_content': 'شارك التطبيق لتنال الأجر بإذن الله',
      'confirm_share': 'تأكيد المشاركة',
      'contact_us_title': 'تواصل معنا',
      'contact_us_content': 'يسعدنا سماع مقترحاتك لتطوير التطبيق',
      'open_messenger': 'فتح الماسنجر',

      // 🕌 أسماء الصلوات بالعربية
      'prayer_fajr': 'الفجر',
      'prayer_sunrise': 'الشروق',
      'prayer_dhuhr': 'الظهر',
      'prayer_asr': 'العصر',
      'prayer_maghrib': 'المغرب',
      'prayer_isha': 'العشاء',

      // 📚 مفاتيح المصحف والأجزاء والفهارس
      'quran_menu': 'المصحف',
      'juz_menu': 'الأجزاء',
      'surah_index_title': 'فهرس السور',
      'juz_index_title': 'فهرس الأجزاء',
      'juz_label': 'الجزء',
      'surah_label': 'سورة',
      'page_label': 'صفحة',
      'ayah_label': 'آية',
      'search_surah': 'ابحث عن سورة...',
      'search_quran': 'ابحث في القرآن...',
      'makkiah': 'مكية',
      'madaniyah': 'مدنية',

      // 🌙 مفاتيح شاشة الأجزاء الجديدة
      'juz_title': 'الأجزاء الثلاثون',
      'juz_prefix': 'الجزء',

      'font_hafs': 'حفص عثماني',
      'font_mequran': 'مصحف المدينة',
      'font_scheherazade': 'شهرزاد العريض',
      'weight_normal': 'عادي',
      'weight_bold': 'عريض',
      'weight_heavy': 'غامق',
    },
    'en': {
      'app_title': 'Nour Al-Huda',
      'ticker_1': '📖 Interaction & Contemplation Station (Tap here)',
      'ticker_2': '⏳ Time for quick interaction and reviewing references',
      'ticker_3': '🌅 Morning Azkar: The light that brightens your day',
      'ticker_4': '💎 Keep your tongue moist with the remembrance of Allah',
      'ticker_5': '📊 Track your Quranic achievement and browse saved references',
      'azkar_title': 'Azkar',
      'remaining_label': 'Remaining: ',
      'done_msg': 'Completed successfully',
      'copied_msg': 'Copied to clipboard',
      'settings_title': 'Settings',
      'sebha_title': 'Sebha',
      'counter_label': 'Number of Praises',
      'praise_btn': 'Praise',
      'reset_btn': 'Reset Counter',

      // ⚙️ Settings & Prayer Times Keys
      'settings': 'Settings',
      'location_section': '🌍 Country & Location',
      'language_section': 'App Language',
      'save_settings': 'Save Settings',
      'settings_saved_success': '✅ Settings saved and updated successfully',
      'loading_cities': 'Loading cities...',
      'today_prayers': 'Today\'s Prayers',
      'prayer_times_title': 'Prayer Times',
      'location_and_timings': 'Location & Timings',
      'app_language': '🌐 App Language',
      'remaining_to': 'Remaining to',

      // 🎨 Themes & Settings Keys
      'theme_section': '🎨 App Theme & Appearance',
      'theme_classic': 'Classic Wooden (Warm)',
      'theme_dark': 'Dark Mode (Easy on eyes)',
      'theme_green': 'Calm Green (Quranic)',
      'theme_colorful': 'Colorful',
      'tafsir_section': '📖 Default Tafsir & Offline Download',
      'tafsir_muyassar': 'Al-Tafsir Al-Muyassar',
      'tafsir_jalalayn': 'Tafsir Al-Jalalayn',
      'tafsir_download_success': '✅ Tafsir downloaded and saved offline successfully!',
      'support_section': '🤝 Support & Contact',
      'help_guide_title': '📖 App Guide & Help Manual',
      'share_app_title': 'Share App with Friends',
      'messenger_title': 'Contact us via Messenger',

      // 📖 Help Guide English Keys
      'help_fonts_title': 'Change Fonts & Text Size',
      'help_fonts_desc': 'From the Quran or Azkar reading screen, tap the top settings icon (Tt) in the app bar to open the font selection menu (Hafs Othmani, Madani, or Shorouq) and adjust text size.',
      'help_theme_title': 'Change Themes & Appearance',
      'help_theme_desc': 'You can switch between Classic Wooden, Dark Mode (easy on eyes), or Calm Green from the main settings screen.',
      'help_lang_title': 'Change App Language',
      'help_lang_desc': 'The app fully supports multiple languages (Arabic, English, French, Hindi). Select your preferred language from settings and save.',
      'help_tafsir_title': 'Viewing Tafsir & Options (Very Important ⚠️)',
      'help_tafsir_desc': 'Many make the mistake of tapping the verse text! To open Tafsir, audio, or copy options: Press and hold specifically on the (verse number symbol ﴿﴾) at the end of the verse.',
      'help_audio_title': 'Audio Recitation for Verses',
      'help_audio_desc': 'From the verse options window, tap the speaker icon to listen to the verse recitation in high quality online.',
      'help_copy_title': 'Copy & Share Verses',
      'help_copy_desc': 'With a single tap, copy any verse with its proper number and format to share with friends via social media.',
      'help_support_title': 'Technical Support & Inquiries via WhatsApp',

      // 🤝 Share & Contact Keys (were missing and showed as a raw key in the UI)
      'share_app_content': 'Share the app to earn a reward, God willing',
      'confirm_share': 'Confirm Share',
      'contact_us_title': 'Contact Us',
      'contact_us_content': "We'd love to hear your suggestions to improve the app",
      'open_messenger': 'Open Messenger',

      // 🕌 Prayer Names in English
      'prayer_fajr': 'Fajr',
      'prayer_sunrise': 'Sunrise',
      'prayer_dhuhr': 'Dhuhr',
      'prayer_asr': 'Asr',
      'prayer_maghrib': 'Maghrib',
      'prayer_isha': 'Isha',

      // 📚 Quran & Juz Keys
      'quran_menu': 'Quran',
      'juz_menu': 'Juz Parts',
      'surah_index_title': 'Surah Index',
      'juz_index_title': 'Juz Index',
      'juz_label': 'Juz',
      'surah_label': 'Surah',
      'page_label': 'Page',
      'ayah_label': 'Ayah',
      'search_surah': 'Search surah...',
      'search_quran': 'Search Quran...',
      'makkiah': 'Meccan',
      'madaniyah': 'Medinan',

      // 🌙 Juz Screen Keys
      'juz_title': 'The Thirty Juz',
      'juz_prefix': 'Juz',

      'font_hafs': 'Hafs Uthmanic',
      'font_mequran': 'Madinah Quran',
      'font_scheherazade': 'Scheherazade Bold',
      'weight_normal': 'Normal',
      'weight_bold': 'Bold',
      'weight_heavy': 'Heavy',
    },
    'fr': {
      'app_title': 'Nour Al-Huda',
      'ticker_1': '📖 Station d\'interaction et de méditation (Appuyez ici)',
      'ticker_2': '⏳ L\'heure de l\'interaction rapide et de la révision',
      'ticker_3': '🌅 Adhkar du matin : La lumière qui illumine votre journée',
      'ticker_4': '💎 Gardez votre langue humide par le rappel d\'Allah',
      'ticker_5': '📊 Suivez vos progrès coraniques et vos références',
      'azkar_title': 'Adhkar',
      'remaining_label': 'Restant : ',
      'done_msg': 'Terminé avec succès',
      'copied_msg': 'Copié dans le presse-papiers',
      'settings_title': 'Paramètres',
      'sebha_title': 'Chapelet',
      'counter_label': 'Nombre de Louanges',
      'praise_btn': 'Louer',
      'reset_btn': 'Réinitialiser',

      // ⚙️ Paramètres et horaires
      'settings': 'Paramètres',
      'location_section': '🌍 Pays et Emplacement',
      'language_section': 'Langue de l\'application',
      'save_settings': 'Enregistrer les paramètres',
      'settings_saved_success': '✅ Paramètres enregistrés avec succès',
      'loading_cities': 'Chargement des villes...',
      'today_prayers': 'Prières d\'aujourd\'hui',
      'prayer_times_title': 'Horaires',
      'location_and_timings': 'Emplacement et horaires',
      'app_language': '🌐 Langue de l\'application',
      'remaining_to': 'Restant avant',

      // 🎨 Thèmes et paramètres
      'theme_section': '🎨 Thème et Apparence',
      'theme_classic': 'Bois Classique (Chaleureux)',
      'theme_dark': 'Mode Sombre (Confortable)',
      'theme_green': 'Vert Calme (Coranique)',
      'theme_colorful': 'Coloré',
      'tafsir_section': '📖 Tafsir et Téléchargement Hors-ligne',
      'tafsir_muyassar': 'Tafsir Al-Muyassar',
      'tafsir_jalalayn': 'Tafsir Al-Jalalayn',
      'tafsir_download_success': '✅ Tafsir téléchargé et enregistré hors-ligne !',
      'support_section': '🤝 Support et Contact',
      'help_guide_title': '📖 Guide et Aide de l\'Application',
      'share_app_title': 'Partager l\'application',
      'messenger_title': 'Contactez-nous via Messenger',

      // 📖 Help Guide French Keys
      'help_fonts_title': 'Changer les polices et la taille du texte',
      'help_fonts_desc': 'Depuis l\'écran de lecture du Coran ou des Adhkar, appuyez sur l\'icône des paramètres en haut (Tt) pour choisir la police et ajuster la taille.',
      'help_theme_title': 'Changer les thèmes et l\'apparence',
      'help_theme_desc': 'Vous pouvez basculer entre le Bois Classique, le Mode Sombre ou le Vert Calme depuis l\'écran des paramètres.',
      'help_lang_title': 'Changer la langue de l\'application',
      'help_lang_desc': 'L\'application prend en charge plusieurs langues. Sélectionnez votre langue préférée dans les paramètres.',
      'help_tafsir_title': 'Affichage du Tafsir et Options (Très Important ⚠️)',
      'help_tafsir_desc': 'Beaucoup font l\'erreur de toucher le texte ! Pour ouvrir le Tafsir ou l\'audio : Maintenez une pression prolongée sur le numéro du verset (﴿﴾).',
      'help_audio_title': 'Récitation audio des versets',
      'help_audio_desc': 'Depuis la fenêtre des options, appuyez sur l\'icône du haut-parleur pour écouter la récitation en ligne.',
      'help_copy_title': 'Copier et Partager les versets',
      'help_copy_desc': 'En un seul clic, copiez n\'importe quel verset avec son numéro pour le partager.',
      'help_support_title': 'Support technique et demandes via WhatsApp',

      // 🤝 Clés de partage et de contact (manquantes, s'affichaient comme clé brute)
      'share_app_content': "Partagez l'application pour obtenir une récompense, si Dieu le veut",
      'confirm_share': 'Confirmer le partage',
      'contact_us_title': 'Contactez-nous',
      'contact_us_content': 'Nous serions ravis d\'entendre vos suggestions pour améliorer l\'application',
      'open_messenger': 'Ouvrir Messenger',

      // 🕌 Prayer Names in French
      'prayer_fajr': 'Fajr',
      'prayer_sunrise': 'Lever du soleil',
      'prayer_dhuhr': 'Dhuhr',
      'prayer_asr': 'Asr',
      'prayer_maghrib': 'Maghrib',
      'prayer_isha': 'Icha',

      // 📚 Quran & Juz Keys
      'quran_menu': 'Coran',
      'juz_menu': 'Parties (Juz)',
      'surah_index_title': 'Index des Sourates',
      'juz_index_title': 'Index des Juz',
      'juz_label': 'Juz',
      'surah_label': 'Sourate',
      'page_label': 'Page',
      'ayah_label': 'Verset',
      'search_surah': 'Rechercher une sourate...',
      'search_quran': 'Rechercher dans le Coran...',
      'makkiah': 'Mecquoise',
      'madaniyah': 'Médinoise',

      // 🌙 Juz Screen Keys
      'juz_title': 'Les Trente Juz',
      'juz_prefix': 'Juz',

      'font_hafs': 'Hafs Uthmanic',
      'font_mequran': 'Coran de Médine',
      'font_scheherazade': 'Scheherazade Gras',
      'weight_normal': 'Normal',
      'weight_bold': 'Gras',
      'weight_heavy': 'Lourd',
    },
    'hi': {
      'app_title': 'नूर अल-हुदा',
      'ticker_1': '📖 इंटरैक्शन और चिंतन स्टेशन (यहाँ टैप करें)',
      'ticker_2': '⏳ त्वरित इंटरैक्शन और संदर्भों की समीक्षा का समय',
      'ticker_3': '🌅 सुबह के अकार: वह प्रकाश जो आपके दिन को रोशन करता है',
      'ticker_4': '💎 अल्लाह के स्मरण से अपनी زبان को تر رکھیں',
      'ticker_5': '📊 अपनी कुरान की प्रगति को ट्रैक करें',
      'azkar_title': 'अकार',
      'remaining_label': 'शेष: ',
      'done_msg': 'सफलतापूर्वक पूर्ण हुआ',
      'copied_msg': 'क्लिपबोर्ड पर कॉपी किया गया',
      'settings_title': 'सेटिंग्स',
      'sebha_title': 'तसबीह',
      'counter_label': 'तसबीह की संख्या',
      'praise_btn': 'तसबीह करें',
      'reset_btn': 'रीसेट',

      // ⚙️ सेटिंग्स और समय की कुंजी
      'settings': 'सेटिंग्स',
      'location_section': '🌍 देश और स्थान',
      'language_section': 'ऐप की भाषा',
      'save_settings': 'सेटिंग्स सहेजें',
      'settings_saved_success': '✅ सेटिंग्स सफलतापूर्वक सहेजी गईं',
      'loading_cities': 'शहर लोड हो रहे हैं...',
      'today_prayers': 'आज की नमाज़ का समय',
      'prayer_times_title': 'नमाज़ का समय',
      'location_and_timings': 'स्थान और समय',
      'app_language': '🌐 ऐप की भाषा',
      'remaining_to': 'शेष समय',

      // 🎨 थीम और सेटिंग्स
      'theme_section': '🎨 ऐप थीम और रूप',
      'theme_classic': 'क्लासिक वुड (गर्म)',
      'theme_dark': 'डार्क मोड (आंखों के लिए आरामदायक)',
      'theme_green': 'शांत हरा (कुरानी)',
      'theme_colorful': 'रंगीन',
      'tafsir_section': '📖 डिफ़ॉल्ट तफ़सीर और ऑफ़लाइन डाउनलोड',
      'tafsir_muyassar': 'तफ़सीर अल-मुयस्सर',
      'tafsir_jalalayn': 'तफ़सीर अल-जलालैन',
      'tafsir_download_success': '✅ तफ़सीर सफलतापूर्वक डाउनलोड हो गई!',
      'support_section': '🤝 सहायता और संपर्क',
      'help_guide_title': '📖 ऐप गाइड और सहायता मैनुअल',
      'share_app_title': 'दोस्तों के साथ ऐप शेयर करें',
      'messenger_title': 'मैसेंजर के माध्यम से संपर्क करें',

      // 📖 Help Guide Hindi Keys
      'help_fonts_title': 'फ़ॉन्ट और टेक्स्ट का आकार बदलें',
      'help_fonts_desc': 'कुरान या अकार पढ़ने की स्क्रीन से, फ़ॉन्ट चुनने और आकार बदलने के लिए शीर्ष सेटिंग्स आइकन (Tt) पर टैप करें।',
      'help_theme_title': 'थीम और दिखावट बदलें',
      'help_theme_desc': 'आप मुख्य सेटिंग्स से क्लासिक वुड, डार्क मोड या शांत हरे रंग के बीच स्विच कर सकते हैं।',
      'help_lang_title': 'ऐप की भाषा बदलें',
      'help_lang_desc': 'ऐप कई भाषाओं का समर्थन करता है। सेटिंग्स से अपनी पसंदीदा भाषा चुनें और सहेजें।',
      'help_tafsir_title': 'तफ़सीर और विकल्प देखना (बहुत महत्वपूर्ण ⚠️)',
      'help_tafsir_desc': 'तफ़सीर या ऑडियो खोलने के लिए: आयत के अंत में विशेष रूप से (आयत संख्या प्रतीक ﴿﴾) पर देर तक दबाएं।',
      'help_audio_title': 'आयत का ऑडियो पाठ',
      'help_audio_desc': 'आयत विकल्पों से, ऑनलाइन पाठ सुनने के लिए स्पीकर आइकन पर टैप करें।',
      'help_copy_title': 'आयतें कॉपी और शेयर करें',
      'help_copy_desc': 'एक ही टैप से किसी भी आयत को उसके सही नंबर के साथ कॉपी करें और दोस्तों के साथ शेयर करें।',
      'help_support_title': 'व्हाट्सएप के माध्यम से तकनीकी सहायता और पूछताछ',

      // 🤝 शेयर और संपर्क कुंजियाँ (पहले गायब थीं और सीधे कुंजी का नाम दिखाती थीं)
      'share_app_content': 'ऐप शेयर करें और इंशाअल्लाह सवाब पाएं',
      'confirm_share': 'शेयर की पुष्टि करें',
      'contact_us_title': 'हमसे संपर्क करें',
      'contact_us_content': 'ऐप को बेहतर बनाने के लिए हम आपके सुझाव सुनना पसंद करेंगे',
      'open_messenger': 'मैसेंजर खोलें',

      // 🕌 Prayer Names in Hindi
      'prayer_fajr': 'फज्र',
      'prayer_sunrise': 'सूर्योदय',
      'prayer_dhuhr': 'जुहर',
      'prayer_asr': 'अस्र',
      'prayer_maghrib': 'मगरिब',
      'prayer_isha': 'इशा',

      // 📚 Quran & Juz Keys
      'quran_menu': 'कुरान',
      'juz_menu': 'पारा (जुज़)',
      'surah_index_title': 'सूरा सूची',
      'juz_index_title': 'पारा सूची',
      'juz_label': 'पारा',
      'surah_label': 'सूरा',
      'page_label': 'पृष्ठ',
      'ayah_label': 'आयत',
      'search_surah': 'सूरा खोजें...',
      'search_quran': 'कुरान में खोजें...',
      'makkiah': 'मक्की',
      'madaniyah': 'मदनी',

      // 🌙 Juz Screen Keys
      'juz_title': 'तीस जुज़',
      'juz_prefix': 'जुज़',

      'font_hafs': 'हाफ्स उस्मानी',
      'font_mequran': 'मदीना कुरान',
      'font_scheherazade': 'शेहरजाद बोल्ड',
      'weight_normal': 'सामान्य',
      'weight_bold': 'बोल्ड',
      'weight_heavy': 'गाढ़ा',
    },
  };

  static final Map<String, Map<String, String>> _categoryTranslations = {
    'en': {
      'أذكار الصباح': 'Morning Azkar',
      'أذكار المساء': 'Evening Azkar',
      'أذكار النوم': 'Sleep Azkar',
      'الاستغفار': 'Seeking Forgiveness',
      'الرقية الشرعية': 'Ruqyah Shariyah',
      'أدعية الصلاة': 'Prayer Supplications',
      'دعاء خطبة الجمعة': 'Friday Khutbah Supplication',
      'دعاء القنوت': 'Qunoot Supplication',
      'دعاء الاستخارة': 'Istikhara Supplication',
      ' ختم القرآن ': 'Quran Completion', // 🌟 تم التحديث للإنجليزية
      'الجنازة': 'Funeral Provisions',
      'أذكار الوضوء': 'Ablution Azkar',
      'أذكار متنوعة': 'Various Azkar',
    },
    'fr': {
      'أذكار الصباح': 'Adhkar du matin',
      'أذكار المساء': 'Adhkar du soir',
      'أذكار النوم': 'Adhkar de sommeil',
      'الاستغفار': 'Demande de pardon',
      'الرقية الشرعية': 'Ruqyah Shariyah',
      'أدعية الصلاة': 'Invocations de prière',
      'دعاء خطبة الجمعة': 'Invocation du vendredi',
      'دعاء القنوت': 'Invocation du Qunoot',
      'دعاء الاستخارة': 'Invocation de l\'Istikhara',
      ' ختم القرآن ': 'Fin du Coran', // 🌟 تم التحديث للفرنسية
      'الجنازة': 'Rites funéraires',
      'أذكار الوضوء': 'Adhkar des ablutions',
      'أذكار متنوعة': 'Adhkar divers',
    },
    'hi': {
      'أذكار الصباح': 'सुबह के अकार',
      'أذكار المساء': 'शाम के अकार',
      'أذكار النوم': 'नींद के अकार',
      'الاستغفار': 'क्षमा प्रार्थना',
      'الرقية الشرعية': 'रुकिया शरिया',
      'أدعية الصلاة': 'प्रार्थना दुआ',
      'دعاء خطبة الجمعة': 'शुक्रवार की दुआ',
      'دعاء القنوت': 'दुआ ए कुनूत',
      'دعاء الاستخارة': 'दुआ ए इस्तिखारा',
      ' ختم القرآن ': 'कुरान समाप्ति', // 🌟 تم التحديث للهندية
      'الجنازة': 'जनाज़ा',
      'أذكار الوضوء': 'वजू के अकार',
      'أذكار متنوعة': 'विविध अकार',
    },
  };

  String translateCategory(String categoryName) {
    if (locale.languageCode == 'ar') return categoryName;
    return _categoryTranslations[locale.languageCode]?[categoryName] ?? categoryName;
  }

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key]
        ?? _localizedValues['ar']?[key]
        ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en', 'fr', 'hi'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

const LocalizationsDelegate<AppLocalizations> appLocalizationsDelegate = _AppLocalizationsDelegate();