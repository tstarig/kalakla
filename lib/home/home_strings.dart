// نصوص الشاشة الرئيسية بأربع لغات
const Map<String, Map<String, String>> kHomeTexts = {
  'ar': {
    'next_prayer': 'الصلاة القادمة',
    'read_continue': 'تابع القراءة',
    'read_start': 'ابدأ القراءة',
    'read_sub': 'صفحة {p} · الجزء {j}',
    'read_start_sub': 'افتح المصحف الشريف',
    'share': 'انشر الخير',
    'contact': 'تواصل معنا',
    'verse': 'ألا بذكر الله تطمئن القلوب',
    'fajr': 'الفجر',
    'dhuhr': 'الظهر',
    'asr': 'العصر',
    'maghrib': 'المغرب',
    'isha': 'العشاء',
  },
  'en': {
    'next_prayer': 'Next prayer',
    'read_continue': 'Continue reading',
    'read_start': 'Start reading',
    'read_sub': 'Page {p} · Juz {j}',
    'read_start_sub': 'Open the Holy Quran',
    'share': 'Share the good',
    'contact': 'Contact us',
    'verse': 'Verily, in the remembrance of Allah do hearts find rest',
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'maghrib': 'Maghrib',
    'isha': 'Isha',
  },
  'fr': {
    'next_prayer': 'Prochaine prière',
    'read_continue': 'Continuer la lecture',
    'read_start': 'Commencer la lecture',
    'read_sub': 'Page {p} · Juz {j}',
    'read_start_sub': 'Ouvrir le Saint Coran',
    'share': 'Partager le bien',
    'contact': 'Nous contacter',
    'verse': "C'est par l'évocation d'Allah que les cœurs se tranquillisent",
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'maghrib': 'Maghrib',
    'isha': 'Isha',
  },
  'hi': {
    'next_prayer': 'अगली नमाज़',
    'read_continue': 'पढ़ना जारी रखें',
    'read_start': 'पढ़ना शुरू करें',
    'read_sub': 'पृष्ठ {p} · पारा {j}',
    'read_start_sub': 'पवित्र क़ुरआन खोलें',
    'share': 'भलाई फैलाएँ',
    'contact': 'हमसे संपर्क करें',
    'verse': 'सुनो! अल्लाह के ज़िक्र से ही दिलों को सुकून मिलता है',
    'fajr': 'फ़ज्र',
    'dhuhr': 'ज़ुहर',
    'asr': 'अस्र',
    'maghrib': 'मग़रिब',
    'isha': 'इशा',
  },
};

Map<String, String> homeTr(String lang) => kHomeTexts[lang] ?? kHomeTexts['ar']!;

// عناوين البلاطات الجديدة بأربع لغات
const Map<String, Map<String, String>> kHomeExtraTitles = {
  'ar': {'imsakiyah': 'إمساكية رمضان', 'hijri': 'التقويم الهجري', 'qibla': 'القبلة', 'fasting': 'متتبع الصيام'},
  'en': {'imsakiyah': 'Imsakiyah', 'hijri': 'Hijri Calendar', 'qibla': 'Qibla', 'fasting': 'Fasting Tracker'},
  'fr': {'imsakiyah': 'Imsakiyah', 'hijri': 'Calendrier', 'qibla': 'Qibla', 'fasting': 'Suivi du jeûne'},
  'hi': {'imsakiyah': 'इम्साकिया', 'hijri': 'हिजरी कैलेंडर', 'qibla': 'क़िबला', 'fasting': 'रोज़ा ट्रैकर'},
};

String homeExtraTitle(String lang, String key) => (kHomeExtraTitles[lang] ?? kHomeExtraTitles['ar']!)[key]!;

// نصوص شريط رمضان
const Map<String, Map<String, String>> kHomeRamadanTexts = {
  'ar': {'in_days': 'رمضان بعد {n} يوم', 'tomorrow': 'رمضان غداً بإذن الله', 'day': 'اليوم {n} من رمضان', 'open': 'افتح الإمساكية'},
  'en': {'in_days': 'Ramadan in {n} days', 'tomorrow': 'Ramadan starts tomorrow', 'day': 'Day {n} of Ramadan', 'open': 'Open the Imsakiyah'},
  'fr': {'in_days': 'Ramadan dans {n} jours', 'tomorrow': 'Le Ramadan commence demain', 'day': 'Jour {n} du Ramadan', 'open': 'Ouvrir l\'Imsakiyah'},
  'hi': {'in_days': 'रमज़ान में {n} दिन', 'tomorrow': 'रमज़ान कल से शुरू', 'day': 'रमज़ान का दिन {n}', 'open': 'इम्साकिया खोलें'},
};