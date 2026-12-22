import 'package:flutter/material.dart';
import 'settings_common.dart';

// نافذة دليل الاستخدام داخل الإعدادات: النصوص (4 لغات) + بنود الدليل + شكل النافذة.
// لإضافة بند جديد: أضف help_qN_t و help_qN_d في kHelpStrings لكل اللغات، ثم أضف سطراً في قائمة items.

const Map<String, Map<String, String>> kHelpStrings = {
  'ar': {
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
    'help_q6_d': 'حمّل أي كتاب من كتب التفسير الثمانية (الميسر، الجلالين، السعدي، ابن كثير، الوسيط، البغوي، القرطبي، الطبري) من الإعدادات واقرأه بدون إنترنت. وعند الضغط على رقم الآية ثم «التفسير» تنتقل بين الكتب من داخل النافذة ويُحفظ اختيارك.',
    'help_q7_t': 'القبلة والسبحة والمرجعيات',
    'help_q7_d': 'استخدم بوصلة القبلة الدقيقة، والسبحة الرقمية، واحفظ مرجعيتك لتعود إلى موضع قراءتك.',
    'help_q8_t': 'نسخ، تفسير ومشاركة الآيات والأذكار',
    'help_q8_d': 'يمكنك نسخ ومشاركة أي ذكر أو آية كنص أو كبطاقة أنيقة. ولنسخ الآية، تفسيرها، أو مشاركتها، اضغط مباشرة على "رقم الآية".',
    'help_q9_t': 'إشعارات الأذان وصلاحياتها',
    'help_q9_d': 'فعّل الإشعارات من إعدادات الأذان ليصلك تنبيه الصلاة بصوت الأذان في وقته.',
    'help_q10_t': 'أسماء الله الحسنى',
    'help_q10_d': 'افتح «أسماء الله» من الشاشة الرئيسية بتصميم إسلامي أنيق، واضغط أي اسم لتقرأ معناه، ثم استخدم زر «مشاركة كصورة» لإرسال بطاقة مؤطرة بالاسم ومعناه.',
    'help_q11_t': 'الاستماع للمصحف: القراء والتكرار',
    'help_q11_d': 'من إعدادات الصوت في المصحف اختر قارئك من أكثر من 20 قارئاً، وحدّد عدد مرات تكرار الآية، أو شغّل قراءة السورة كاملة. وتُظلَّل الآية التي تُتلى أثناء القراءة لتتابعها بعينك.',
    'help_q12_t': 'الأحزاب والأجزاء',
    'help_q12_d': 'في المصحف يظهر شريط منبثق برقم الحزب عند بدايته، ويتميّز موضع البداية بلون مختلف. وفي شاشة الأجزاء تجد أرقام الأحزاب وبداية كل حزب بشكل مفصّل ومميّز.',
    'help_q13_t': 'الأذكار المجمّعة',
    'help_q13_d': 'جُمعت الأذكار المتشابهة تحت بعضها في مكان واحد ليسهل عليك الوصول إليها دون تشتت.',
    'help_q14_t': 'الوقت المتبقي على الصلاة',
    'help_q14_d': 'في شاشة مواقيت الصلاة ترى الوقت المتبقي على الصلاة القادمة بشكل مباشر.',
    'help_q15_t': 'إمساكية رمضان',
    'help_q15_d': 'إمساكية بتصميم أنيق تعرض اليوم وأوقات صلواته وموعد الإمساك والسحور.',
    'help_q16_t': 'التقويم الهجري وتصحيحه',
    'help_q16_d': 'اطّلع على التقويم الهجري، وإن خالفت رؤية بلدك ما يظهر في التطبيق فصحّحه بما يصل إلى يومين زيادة أو نقصاناً من الإعدادات ← التذكيرات ← تصحيح التاريخ الهجري.',
    'help_q17_t': 'الختمة',
    'help_q17_d': 'اختر ختم القرآن في عدد أيام محدد، أو في عدد أيام تحدده أنت، وفعّل تذكير الختمة ليصلك إشعار يذكّرك بها.',
    'help_q18_t': 'التحفيظ',
    'help_q18_d': 'يعينك على الحفظ والمراجعة: اعرض السورة كاملة، أو أخفِ جزءاً من الآية، أو أخفِ بعض الكلمات لتختبر نفسك، وحدّد نطاق الآيات الذي تريد حفظه.',
    'help_q19_t': 'أربعة ثيمات وألوان مميّزة',
    'help_q19_d': 'اختر بين أربعة ثيمات: الكلاسيكي والداكن والأخضر والملوّن. وتتميّز بداية كل حزب وآيات السجدة بألوان خاصة، مع علامة السجدة ۩ فوق الآية.',
    'help_q20_t': 'التذكيرات والويدجت',
    'help_q20_d': 'من الإعدادات ← التذكيرات فعّل منبّه السحور، وتذكير أذكار الصباح والمساء، وآية اليوم في الوقت الذي تختاره. ومن الإعدادات ← خدمات إضافية أضف ويدجت الصلاة وويدجت الأذكار وويدجت الإفطار والسحور إلى شاشتك الرئيسية، وبالضغط على أي ويدجت يفتح التطبيق على شاشته مباشرة.',
    'help_q21_t': 'النسخ الاحتياطي والاستعادة',
    'help_q21_d': 'من الإعدادات ← النسخ الاحتياطي: شارك نسخة تحفظ مرجعياتك وإعداداتك وعدّاد السبحة وتقدّم الختمة والتحفيظ، أو انسخها للحافظة. وعلى الجهاز الجديد افتح الملف وانسخ محتواه كاملاً ثم اختر «استعادة من الحافظة». ولا تشمل النسخة التفاسير والتلاوات المحمّلة.',
    'help_q22_t': 'سورة الملك وسورة الكهف',
    'help_q22_d': 'من الإعدادات ← التذكيرات فعّل تذكير سورة الملك كل ليلة وسورة الكهف كل جمعة، واختر الوقت الذي يناسبك. وعند الضغط على الإشعار تُفتح السورة في المصحف مباشرة.',
    'help_q23_t': 'ويدجت الإفطار والسحور',
    'help_q23_d': 'في رمضان يعرض الوقت المتبقي على الإفطار ثم على السحور مباشرة على شاشتك الرئيسية، وخارج رمضان تظهر فيه رسالة بدل العدّ التنازلي. أضفه من الإعدادات ← خدمات إضافية.',
    'help_q24_t': 'متتبع الصلاة',
    'help_q24_d': 'في شاشة مواقيت الصلاة اضغط بطاقة متتبع الصلاة لتعلّم الصلوات الخمس التي أدّيتها كل يوم، وتتابع سلسلتك المتواصلة وأفضل سلسلة ونسبة التزامك في الشهر وأيام الأسبوع الأخير.',
    'help_q25_t': 'تنبيه كل صلاة',
    'help_q25_d': 'من الإعدادات ← الأذان ← «تنبيه كل صلاة» اختر لكل صلاة على حدة: أذان كامل، أو تنبيه قصير، أو صامت، أو متوقف. وتظهر هذه الخيارات عند تفعيل الأذان.',
    'help_q26_t': 'زكاة الفطر والعيد',
    'help_q26_d': 'من الإعدادات ← التذكيرات فعّل «زكاة الفطر والعيد» ليصلك تذكير بإخراج زكاة الفطر في آخر يومين من رمضان، وتهنئة صباح عيد الفطر وعيد الأضحى.',
  },
  'en': {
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
    'help_q6_d': 'Download any of the eight tafsir books (Al-Muyassar, Al-Jalalayn, As-Saadi, Ibn Kathir, Al-Waseet, Al-Baghawi, Al-Qurtubi, At-Tabari) from settings and read it offline. Tap an ayah number then “Tafsir” to switch between the books inside the window; your choice is remembered.',
    'help_q7_t': 'Qibla, Sebha & Bookmarks',
    'help_q7_d': 'Use the accurate Qibla compass and the digital rosary, and save a bookmark to return to where you stopped reading.',
    'help_q8_t': 'Copy, Tafsir & Share Ayahs & Adhkar',
    'help_q8_d': 'You can copy and share any Zikr or Ayah as text or a card. To copy, interpret, or share an Ayah, simply tap directly on the "Ayah number".',
    'help_q9_t': 'Adhan Notifications & Permissions',
    'help_q9_d': 'Enable notifications from the Adhan settings to receive the prayer alert with the Adhan sound on time.',
    'help_q10_t': 'Names of Allah',
    'help_q10_d': 'Open “Names of Allah” from the home screen, in an elegant Islamic design. Tap any name to read its meaning, then use the “Share as image” button to send a framed card of the name and its meaning.',
    'help_q11_t': 'Mushaf Audio: Reciters & Repeat',
    'help_q11_d': 'In the Mushaf audio settings pick your reciter from 20+ reciters, set how many times each ayah repeats, or play the whole surah. The ayah being recited is highlighted as you listen.',
    'help_q12_t': 'Hizb & Juz Markers',
    'help_q12_d': 'In the Mushaf, a pop-up bar shows the hizb number where it begins, and the start is marked in a different colour. The Juz screen shows hizb numbers and the start of each hizb in detail.',
    'help_q13_t': 'Grouped Adhkar',
    'help_q13_d': 'Similar adhkar are grouped together so you can find them in one place.',
    'help_q14_t': 'Time Left for the Next Prayer',
    'help_q14_d': 'The prayer times screen shows the time remaining until the next prayer.',
    'help_q15_t': 'Ramadan Imsakiyah',
    'help_q15_d': 'An elegant imsakiyah showing today, its prayer times, the imsak time and suhoor.',
    'help_q16_t': 'Hijri Calendar & Correction',
    'help_q16_d': 'Browse the Hijri calendar. If moon sighting in your country differs from what the app shows, correct it by up to two days from Settings → Reminders → Hijri date correction.',
    'help_q17_t': 'Khatma (Completing the Quran)',
    'help_q17_d': 'Choose to complete the Quran in a set number of days or in a number of days you choose, and turn on the khatma reminder to get a notification.',
    'help_q18_t': 'Memorization (Tahfeez)',
    'help_q18_d': 'Helps you memorise and review: show the whole surah, hide part of an ayah, or hide some words to test yourself, and choose the range of ayahs you want to memorise.',
    'help_q19_t': 'Four Themes & Special Colours',
    'help_q19_d': 'Choose from four themes: Classic, Dark, Green and Colorful. The start of each hizb and the sajdah ayahs get their own colours, with a sajdah mark ۩ above the ayah.',
    'help_q20_t': 'Reminders & Widgets',
    'help_q20_d': 'From Settings → Reminders, turn on the suhoor alarm, the morning and evening adhkar reminder, and the daily ayah at the time you choose. Also from Settings → Extra services, add the prayer, adhkar and iftar & suhoor widgets to your home screen; tapping a widget opens its screen directly.',
    'help_q21_t': 'Backup & Restore',
    'help_q21_d': 'From Settings → Backup, share a copy that saves your bookmarks, settings, sebha counter and khatma and memorization progress, or copy it to the clipboard. On a new device open the file, copy all its content, then choose “Restore from clipboard”. Downloaded tafsir and recitations are not included.',
    'help_q22_t': 'Surah Al-Mulk & Surah Al-Kahf',
    'help_q22_d': 'From Settings → Reminders, turn on the reminder for Surah Al-Mulk every night and Surah Al-Kahf every Friday, and choose the time you prefer. Tapping the notification opens the surah in the Mushaf.',
    'help_q23_t': 'Iftar & Suhoor Widget',
    'help_q23_d': 'In Ramadan it shows the time left until iftar, then until suhoor, right on your home screen; outside Ramadan it shows a message instead of the countdown. Add it from Settings → Extra services.',
    'help_q24_t': 'Prayer Tracker',
    'help_q24_d': 'On the prayer times screen, tap the Prayer Tracker card to mark the five prayers you performed each day and follow your current streak, best streak, monthly commitment and the last seven days.',
    'help_q25_t': 'Alert Mode for Each Prayer',
    'help_q25_d': 'From Settings → Adhan → “Alert for each prayer”, choose for every prayer separately: full Adhan, short alert, silent, or off. These options appear when the Adhan is enabled.',
    'help_q26_t': 'Zakat al-Fitr & Eid',
    'help_q26_d': 'From Settings → Reminders, turn on “Zakat al-Fitr & Eid” to get a reminder to pay Zakat al-Fitr on the last two days of Ramadan, and an Eid greeting on the morning of Eid al-Fitr and Eid al-Adha.',
  },
  'fr': {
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
    'help_q6_d': 'Téléchargez l’un des huit livres de tafsir (Al-Muyassar, Al-Jalalayn, As-Saadi, Ibn Kathir, Al-Waseet, Al-Baghawi, Al-Qurtubi, At-Tabari) depuis les paramètres et lisez-le hors ligne. Touchez le numéro d’un verset puis « Tafsir » pour passer d’un livre à l’autre dans la fenêtre ; votre choix est mémorisé.',
    'help_q7_t': 'Qibla, Sebha et Marque-pages',
    'help_q7_d': 'Utilisez la boussole précise de la Qibla et le chapelet numérique, et enregistrez un marque-page pour reprendre votre lecture.',
    'help_q8_t': 'Copier, Tafsir et Partager',
    'help_q8_d': 'Copiez et partagez tout Zikr ou verset en texte ou carte. Pour copier, interpréter ou partager un verset, appuyez sur son "numéro".',
    'help_q9_t': 'Notifications de l\'Adhan et permissions',
    'help_q9_d': 'Activez les notifications dans les réglages de l\'Adhan pour recevoir l\'alerte de prière avec le son de l\'Adhan à l\'heure.',
    'help_q10_t': 'Les Noms d’Allah',
    'help_q10_d': 'Ouvrez « Noms d’Allah » depuis l’écran principal, dans un élégant design islamique. Touchez un nom pour lire sa signification, puis utilisez « Partager en image » pour envoyer une carte encadrée du nom et de sa signification.',
    'help_q11_t': 'Audio du Mushaf : récitants et répétition',
    'help_q11_d': 'Dans les réglages audio du Mushaf, choisissez votre récitant parmi plus de 20, fixez le nombre de répétitions de chaque verset ou lancez la sourate entière. Le verset récité est surligné pendant l’écoute.',
    'help_q12_t': 'Hizb et Juz',
    'help_q12_d': 'Dans le Mushaf, un bandeau s’affiche avec le numéro du hizb à son début, et le début est marqué d’une couleur différente. L’écran des Juz détaille les numéros de hizb et le début de chacun.',
    'help_q13_t': 'Adhkar regroupés',
    'help_q13_d': 'Les adhkar similaires sont regroupés pour que vous les trouviez au même endroit.',
    'help_q14_t': 'Temps restant avant la prière',
    'help_q14_d': 'L’écran des horaires de prière affiche le temps restant avant la prochaine prière.',
    'help_q15_t': 'Imsakiyya du Ramadan',
    'help_q15_d': 'Une imsakiyya élégante qui affiche le jour, ses horaires de prière, l’heure de l’imsak et du suhoor.',
    'help_q16_t': 'Calendrier hégirien et correction',
    'help_q16_d': 'Consultez le calendrier hégirien. Si l’observation de la lune dans votre pays diffère de l’affichage, corrigez-la de deux jours au plus depuis Paramètres → Rappels → Correction de la date hégirienne.',
    'help_q17_t': 'Khatma (lecture complète du Coran)',
    'help_q17_d': 'Choisissez de terminer le Coran en un nombre de jours défini ou en un nombre de jours de votre choix, et activez le rappel de la khatma pour recevoir une notification.',
    'help_q18_t': 'Mémorisation (Tahfiz)',
    'help_q18_d': 'Pour mémoriser et réviser : affichez la sourate entière, masquez une partie du verset ou certains mots pour vous tester, et choisissez la plage de versets à mémoriser.',
    'help_q19_t': 'Quatre thèmes et couleurs distinctes',
    'help_q19_d': 'Choisissez parmi quatre thèmes : Classique, Sombre, Vert et Coloré. Le début de chaque hizb et les versets de sajda ont leurs propres couleurs, avec le signe de sajda ۩ au-dessus du verset.',
    'help_q20_t': 'Rappels et widgets',
    'help_q20_d': 'Dans Paramètres → Rappels, activez l’alarme du suhoor, le rappel des adhkar du matin et du soir, et le verset du jour à l’heure de votre choix. Dans Paramètres → Services supplémentaires, ajoutez aussi le widget de prière, celui des adhkar et celui de l’iftar et du suhoor à votre écran d’accueil ; toucher un widget ouvre directement son écran.',
    'help_q21_t': 'Sauvegarde et restauration',
    'help_q21_d': 'Dans Réglages → Sauvegarde, partagez une copie qui conserve vos favoris, réglages, compteur de sebha et progression de la khatma et de la mémorisation, ou copiez-la dans le presse-papiers. Sur un nouvel appareil, ouvrez le fichier, copiez tout son contenu puis choisissez « Restaurer depuis le presse-papiers ». Les tafsirs et récitations téléchargés ne sont pas inclus.',
    'help_q22_t': 'Sourate Al-Mulk et sourate Al-Kahf',
    'help_q22_d': 'Dans Paramètres → Rappels, activez le rappel de la sourate Al-Mulk chaque nuit et de la sourate Al-Kahf chaque vendredi, et choisissez l’heure qui vous convient. Toucher la notification ouvre la sourate dans le Mushaf.',
    'help_q23_t': 'Widget Iftar et Suhoor',
    'help_q23_d': 'Pendant le Ramadan, il affiche sur votre écran d’accueil le temps restant avant l’iftar puis avant le suhoor ; hors Ramadan, un message remplace le compte à rebours. Ajoutez-le depuis Paramètres → Services supplémentaires.',
    'help_q24_t': 'Suivi des prières',
    'help_q24_d': 'Sur l’écran des horaires de prière, touchez la carte Suivi des prières pour cocher les cinq prières accomplies chaque jour et suivre votre série, votre meilleure série, votre assiduité du mois et les sept derniers jours.',
    'help_q25_t': 'Mode d’alerte pour chaque prière',
    'help_q25_d': 'Dans Paramètres → Adhan → « Alerte pour chaque prière », choisissez pour chaque prière : Adhan complet, alerte courte, silencieux ou désactivé. Ces options apparaissent quand l’Adhan est activé.',
    'help_q26_t': 'Zakat al-Fitr et Aïd',
    'help_q26_d': 'Dans Paramètres → Rappels, activez « Zakat al-Fitr et Aïd » pour être rappelé de verser la Zakat al-Fitr les deux derniers jours du Ramadan, et recevoir des vœux le matin de l’Aïd al-Fitr et de l’Aïd al-Adha.',
  },
  'hi': {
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
    'help_q6_d': 'सेटिंग्स से आठ तफ़सीर पुस्तकों (अल-मुयस्सर, अल-जलालैन, अस-सादी, इब्न कसीर, अल-वसीत, अल-बग़वी, अल-क़ुर्तुबी, अत-तबरी) में से कोई भी डाउनलोड करें और बिना इंटरनेट पढ़ें। आयत नंबर दबाकर «तफ़सीर» खोलें और विंडो के भीतर पुस्तकें बदलें; आपकी पसंद याद रखी जाती है।',
    'help_q7_t': 'क़िबला, तस्बीह और बुकमार्क',
    'help_q7_d': 'सटीक क़िबला कंपास और डिजिटल तस्बीह का उपयोग करें, और जहाँ पढ़ना छोड़ा वहाँ लौटने के लिए बुकमार्क सहेजें।',
    'help_q8_t': 'कॉपी, तफ़सीर और शेयर करें',
    'help_q8_d': 'आप किसी भी अज़कर या आयत को टेक्स्ट या कार्ड के रूप में शेयर कर सकते हैं। आयत को कॉपी, तफ़सीर या शेयर करने के लिए सीधे "आयत नंबर" पर टैप करें।',
    'help_q9_t': 'अज़ान सूचनाएं और अनुमतियां',
    'help_q9_d': 'अज़ान सेटिंग्स से सूचनाएं सक्षम करें ताकि नमाज़ के समय अज़ान की आवाज़ के साथ अलर्ट मिले।',
    'help_q10_t': 'अल्लाह के नाम',
    'help_q10_d': 'मुख्य स्क्रीन से सुंदर इस्लामी डिज़ाइन में «अल्लाह के नाम» खोलें, किसी भी नाम पर टैप करके उसका अर्थ पढ़ें, फिर «तस्वीर के रूप में शेयर करें» बटन से नाम और अर्थ वाला सजा हुआ कार्ड भेजें।',
    'help_q11_t': 'मुसहफ़ ऑडियो: क़ारी और दोहराव',
    'help_q11_d': 'मुसहफ़ की ऑडियो सेटिंग्स में 20 से अधिक क़ारियों में से अपना क़ारी चुनें, हर आयत को कितनी बार दोहराना है तय करें, या पूरी सूरह सुनें। सुनते समय पढ़ी जा रही आयत हाइलाइट होती है।',
    'help_q12_t': 'हिज़्ब और पारे',
    'help_q12_d': 'मुसहफ़ में हिज़्ब की शुरुआत पर उसके नंबर वाली पट्टी उभरती है और शुरुआत अलग रंग से दिखती है। पारों की स्क्रीन में हिज़्ब के नंबर और हर हिज़्ब की शुरुआत विस्तार से दिखती है।',
    'help_q13_t': 'समूहबद्ध अज़कार',
    'help_q13_d': 'मिलते-जुलते अज़कार एक साथ रखे गए हैं ताकि वे आपको एक ही जगह मिलें।',
    'help_q14_t': 'अगली नमाज़ में बचा समय',
    'help_q14_d': 'नमाज़ के समय वाली स्क्रीन पर अगली नमाज़ तक बचा हुआ समय दिखता है।',
    'help_q15_t': 'रमज़ान की इम्साकिया',
    'help_q15_d': 'सुंदर डिज़ाइन वाली इम्साकिया, जिसमें आज का दिन, उसकी नमाज़ों के समय, इमसाक और सहरी का समय दिखता है।',
    'help_q16_t': 'हिजरी कैलेंडर और सुधार',
    'help_q16_d': 'हिजरी कैलेंडर देखें। यदि आपके देश में चाँद दिखने का दिन ऐप से अलग हो, तो सेटिंग्स ← रिमाइंडर ← हिजरी तारीख़ सुधार से अधिकतम दो दिन आगे या पीछे कर सकते हैं।',
    'help_q17_t': 'ख़त्म (क़ुरआन पूरा करना)',
    'help_q17_d': 'क़ुरआन को निश्चित दिनों में या अपनी चुनी हुई दिनों की संख्या में पूरा करना चुनें, और ख़त्म का रिमाइंडर चालू करें ताकि सूचना मिले।',
    'help_q18_t': 'हिफ़्ज़ (याद करना)',
    'help_q18_d': 'याद करने और दोहराने में मदद: पूरी सूरह दिखाएँ, आयत का कुछ हिस्सा या कुछ शब्द छिपाकर ख़ुद को परखें, और जो आयतें याद करनी हैं उनकी सीमा चुनें।',
    'help_q19_t': 'चार थीम और ख़ास रंग',
    'help_q19_d': 'चार थीम में से चुनें: क्लासिक, डार्क, ग्रीन और रंगीन। हर हिज़्ब की शुरुआत और सज्दे की आयतों के अपने रंग हैं, और आयत के ऊपर सज्दे का चिह्न ۩ दिखता है।',
    'help_q20_t': 'रिमाइंडर और विजेट',
    'help_q20_d': 'सेटिंग्स ← रिमाइंडर में सहरी अलार्म, सुबह-शाम के अज़कार का रिमाइंडर और आज की आयत अपने चुने हुए समय पर चालू करें। सेटिंग्स ← अतिरिक्त सेवाएँ से नमाज़, अज़कार और इफ़्तार-सहरी विजेट अपनी होम स्क्रीन पर जोड़ें; विजेट दबाने पर उसकी स्क्रीन सीधे खुलती है।',
    'help_q21_t': 'बैकअप और रिस्टोर',
    'help_q21_d': 'सेटिंग्स ← बैकअप में एक कॉपी शेयर करें जिसमें आपके बुकमार्क, सेटिंग्स, तस्बीह काउंटर और ख़त्मा व याद करने की प्रगति सहेजी जाती है, या उसे क्लिपबोर्ड में कॉपी करें। नए डिवाइस पर फ़ाइल खोलकर उसकी पूरी सामग्री कॉपी करें और «क्लिपबोर्ड से रिस्टोर करें» चुनें। डाउनलोड की गई तफ़सीर और तिलावत शामिल नहीं हैं।',
    'help_q22_t': 'सूरह अल-मुल्क और सूरह अल-कह्फ़',
    'help_q22_d': 'सेटिंग्स ← रिमाइंडर में हर रात सूरह अल-मुल्क और हर जुमे सूरह अल-कह्फ़ का रिमाइंडर चालू करें और अपना पसंदीदा समय चुनें। नोटिफ़िकेशन दबाने पर सूरह सीधे मुसहफ़ में खुल जाती है।',
    'help_q23_t': 'इफ़्तार और सहरी विजेट',
    'help_q23_d': 'रमज़ान में यह होम स्क्रीन पर पहले इफ़्तार और फिर सहरी तक बचा समय दिखाता है; रमज़ान के बाहर काउंटडाउन की जगह एक संदेश दिखता है। इसे सेटिंग्स ← अतिरिक्त सेवाएँ से जोड़ें।',
    'help_q24_t': 'नमाज़ ट्रैकर',
    'help_q24_d': 'नमाज़ के समय वाली स्क्रीन पर नमाज़ ट्रैकर कार्ड दबाकर हर दिन अदा की गई पाँचों नमाज़ें चिह्नित करें, और अपनी लगातार सिलसिला, सबसे अच्छा सिलसिला, महीने की पाबंदी और पिछले सात दिन देखें।',
    'help_q25_t': 'हर नमाज़ का अलर्ट मोड',
    'help_q25_d': 'सेटिंग्स ← अज़ान ← «हर नमाज़ का अलर्ट» में हर नमाज़ के लिए अलग चुनें: पूरी अज़ान, छोटा अलर्ट, साइलेंट या बंद। ये विकल्प अज़ान चालू होने पर दिखते हैं।',
    'help_q26_t': 'ज़कात-उल-फ़ित्र और ईद',
    'help_q26_d': 'सेटिंग्स ← रिमाइंडर में «ज़कात-उल-फ़ित्र और ईद» चालू करें ताकि रमज़ान के आख़िरी दो दिनों में ज़कात-उल-फ़ित्र देने का रिमाइंडर और ईद-उल-फ़ित्र व ईद-उल-अज़्हा की सुबह मुबारकबाद मिले।',
  },
};

void showHelpSheet(BuildContext context, {required String lang, required SetPalette p}) {
  final Map<String, String> t = (kHelpStrings[lang] ?? kHelpStrings['ar']!);

  final List<(IconData, Color, String, String)> items = [
    (Icons.record_voice_over_rounded, const Color(0xFF5D4037), t['help_q11_t']!, t['help_q11_d']!),
    (Icons.download_rounded, const Color(0xFF00796B), t['help_q6_t']!, t['help_q6_d']!),
    (Icons.format_list_numbered_rounded, const Color(0xFF1565C0), t['help_q12_t']!, t['help_q12_d']!),
    (Icons.emoji_events_rounded, const Color(0xFFB8860B), t['help_q17_t']!, t['help_q17_d']!),
    (Icons.psychology_rounded, const Color(0xFF6A1B9A), t['help_q18_t']!, t['help_q18_d']!),
    (Icons.share_rounded, const Color(0xFFC2185B), t['help_q8_t']!, t['help_q8_d']!),
    (Icons.layers_rounded, const Color(0xFF2E7D32), t['help_q13_t']!, t['help_q13_d']!),
    (Icons.timer_outlined, const Color(0xFFEF6C00), t['help_q14_t']!, t['help_q14_d']!),
    (Icons.nights_stay_rounded, const Color(0xFF283593), t['help_q15_t']!, t['help_q15_d']!),
    (Icons.calendar_month_rounded, const Color(0xFF00838F), t['help_q16_t']!, t['help_q16_d']!),
    (Icons.notifications_active_rounded, const Color(0xFF673AB7), t['help_q9_t']!, t['help_q9_d']!),
    (Icons.alarm_rounded, const Color(0xFFAD1457), t['help_q20_t']!, t['help_q20_d']!),
    (Icons.nightlight_round, const Color(0xFF3949AB), t['help_q23_t']!, t['help_q23_d']!),
    (Icons.task_alt_rounded, const Color(0xFF2E7D32), t['help_q24_t']!, t['help_q24_d']!),
    (Icons.tune_rounded, const Color(0xFF5D4037), t['help_q25_t']!, t['help_q25_d']!),
    (Icons.celebration_rounded, const Color(0xFFEF6C00), t['help_q26_t']!, t['help_q26_d']!),
    (Icons.menu_book_rounded, const Color(0xFF00695C), t['help_q22_t']!, t['help_q22_d']!),
    (Icons.backup_rounded, const Color(0xFF455A64), t['help_q21_t']!, t['help_q21_d']!),
    (Icons.auto_awesome_rounded, const Color(0xFF0097A7), t['help_q10_t']!, t['help_q10_d']!),
    (Icons.explore_rounded, const Color(0xFF8D6E63), t['help_q7_t']!, t['help_q7_d']!),
    (Icons.palette_rounded, const Color(0xFFD84315), t['help_q19_t']!, t['help_q19_d']!),
    (Icons.volume_up_rounded, const Color(0xFFB8860B), t['help_q1_t']!, t['help_q1_d']!),
    (Icons.touch_app_rounded, const Color(0xFF1976D2), t['help_q2_t']!, t['help_q2_d']!),
    (Icons.watch_later_outlined, const Color(0xFFD4AF37), t['help_q3_t']!, t['help_q3_d']!),
    (Icons.screen_rotation_rounded, const Color(0xFFD32F2F), t['help_q4_t']!, t['help_q4_d']!),
    (Icons.view_agenda_rounded, const Color(0xFF2E7D32), t['help_q5_t']!, t['help_q5_d']!),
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
                  setMedallion(Icons.menu_book_rounded, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      setClean(t['help_title']!),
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

Widget _buildHelpItem(SetPalette p, {required IconData icon, required Color color, required String title, required String description}) {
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

class _PulseIconWidget extends StatefulWidget {
  final IconData icon;
  final Color color;
  const _PulseIconWidget({required this.icon, required this.color});

  @override
  State<_PulseIconWidget> createState() => _PulseIconWidgetState();
}

class _PulseIconWidgetState extends State<_PulseIconWidget> with SingleTickerProviderStateMixin {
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