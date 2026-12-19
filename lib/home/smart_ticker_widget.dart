import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:adhan/adhan.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../prayer/hijri_uq.dart' as uq;
import '../prayer/imsakiyah_screen.dart';
import '../prayer/qibla_screen.dart';
import '../core/db_helper.dart';
import '../core/notification_service.dart';
import '../main.dart';
import '../azkar/sebha_screen.dart';
import '../azkar/azkar_screen.dart';
import '../quran/quran_screen.dart';

enum TickerType {
    ayah,
    adhkar,
    prayer,
    qibla,
    general,
    kursy,
    ramadan,
}

class TickerItem {
    final String text;
    final TickerType type;
    final int? targetPage;
    final String? subCategory;

    final String? fontFamily;
    final Color? textColor;
    final double? fontSize;

    // 🌟 أضفنا هنا خاصية لون الخلفية الخاصة بالعنصر
    final Color? backgroundColor;

    const TickerItem({
        required this.text,
        required this.type,
        this.targetPage,
        this.subCategory,
        this.fontFamily,
        this.textColor,
        this.fontSize,
        this.backgroundColor, // استقبال لون الخلفية اختياري
    });
}

class SmartTickerWidget extends StatefulWidget {
    final VoidCallback onPlayAdhan;
    final VoidCallback? onStopAdhan;

    /// تشغيل صوت آية الكرسي (بصوت القارئ). إن كان repeat=true يُكرَّر الصوت حتى يوقفه المستخدم.
    final Future<void> Function(bool repeat)? onPlayKursy;
    final Future<void> Function()? onStopKursy;

    /// يُستدعى عند تغيير المستخدم لحالة التكرار أثناء التشغيل.
    final void Function(bool repeat)? onKursyRepeatChanged;

    final Function(int page)? onNavigateToQuran;
    final Function(String category)? onNavigateToAdhkar;
    final VoidCallback? onNavigateToPrayers;

    const SmartTickerWidget({
        super.key,
        required this.onPlayAdhan,
        this.onStopAdhan,
        this.onPlayKursy,
        this.onStopKursy,
        this.onKursyRepeatChanged,
        this.onNavigateToQuran,
        this.onNavigateToAdhkar,
        this.onNavigateToPrayers,
    });

    @override
    State<SmartTickerWidget> createState() => _SmartTickerWidgetState();
}

class _SmartTickerWidgetState extends State<SmartTickerWidget> with WidgetsBindingObserver {
    static const String _ayatAlKursyText =
        "ٱللَّهُ لَآ إِلَـٰهَ إِلَّا هُوَ ٱلْحَىُّ ٱلْقَيُّومُ ۚ "
        "لَا تَأْخُذُهُۥ سِنَةٌۭ وَلَا نَوْمٌۭ ۚ "
        "لَّهُۥ مَا فِى ٱلسَّمَـٰوَٰتِ وَمَا فِى ٱلْأَرْضِ ۗ "
        "مَن ذَا ٱلَّذِى يَشْفَعُ عِندَهُۥٓ إِلَّا بِإِذْنِهِۦ ۚ "
        "يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ "
        "وَلَا يُحِيطُونَ بِشَىْءٍۢ مِّنْ عِلْمِهِۦٓ إِلَّا بِمَا شَآءَ ۚ "
        "وَسِعَ كُرْسِيُّهُ ٱلسَّمَـٰوَٰتِ وَٱلْأَرْضَ ۖ "
        "وَلَا يَـُٔودُهُۥ حِفْظُهُمَا ۖ "
        "وَهُوَ ٱلْعَلِىُّ ٱلْعَظِيمُ";

    static const Duration _kursyDuration = Duration(seconds: 83);

    // 🌟 نافذة ظهور أذكار الصباح والمساء في الشريط:
    // الصباح: ثلاث ساعات من أذان الفجر، المساء: ثلاث ساعات من أذان المغرب.
    // (لو أردت أن يبدأ الظهور بعد مرور ثلاث ساعات بدل أن يبدأ مع الأذان، اجعل
    // _adhkarStartDelay = Duration(hours: 3) وقلّل _adhkarWindow حسب رغبتك.)
    static const Duration _adhkarWindow = Duration(hours: 3);
    static const Duration _adhkarStartDelay = Duration.zero;
    static const Duration _adhanDuration = Duration(seconds: 204);

    // 🌙 دعاء الإفطار وتذكير السحور: يظهران في رمضان فقط
    // السحور: من 90 دقيقة قبل أذان الفجر حتى الأذان.
    // الإفطار: من 30 دقيقة قبل أذان المغرب حتى 15 دقيقة بعده (وقت الأذان نفسه يعرض الأذان).
    static const Duration _suhoorWindow = Duration(minutes: 90);
    static const Duration _iftarWindowBefore = Duration(minutes: 30);
    static const Duration _iftarWindowAfter = Duration(minutes: 15);

    // للتجربة فقط: اجعلها true لتظهر الأدعية الآن بغض النظر عن رمضان والوقت، ثم أعدها false قبل النشر.
    static const bool _debugAlwaysShowRamadanDuas = false;

    static const List<String> _englishSurahNames = [
        "Al-Fatihah", "Al-Baqarah", "Ali 'Imran", "An-Nisa'", "Al-Ma'idah", "Al-An'am", "Al-A'raf", "Al-Anfal", "At-Tawbah", "Yunus",
        "Hud", "Yusuf", "Ar-Ra'd", "Ibrahim", "Al-Hijr", "An-Nahl", "Al-Isra", "Al-Kahf", "Maryam", "Taha",
        "Al-Anbiya", "Al-Hajj", "Al-Mu'minun", "An-Nur", "Al-Furqan", "Ash-Shu'ara", "An-Naml", "Al-Qasas", "Al-Ankabut", "Ar-Rum",
        "Luqman", "As-Sajdah", "Al-Ahzab", "Saba", "Fatir", "Yasin", "As-Saffat", "Sad", "Az-Zumar", "Ghafir",
        "Fussilat", "Ash-Shura", "Az-Zukhruf", "Ad-Dukhan", "Al-Jathiyah", "Al-Ahqaf", "Muhammad", "Al-Fath", "Al-Hujurat", "Qaf",
        "Ad-Dhariyat", "At-Tur", "An-Najm", "Al-Qamar", "Ar-Rahman", "Al-Waqi'ah", "Al-Hadid", "Al-Mujadila", "Al-Hashr", "Al-Mumtahanah",
        "As-Saff", "Al-Jumu'ah", "Al-Munafiqun", "At-Taghabun", "At-Talaq", "At-Tahrim", "Al-Mulk", "Al-Qalam", "Al-Haqqah", "Al-Ma'arij",
        "Nuh", "Al-Jinn", "Al-Muzzammil", "Al-Muddaththir", "Al-Qiyamah", "Al-Insan", "Al-Mursalat", "An-Naba'", "An-Nazi'at", "'Abasa",
        "At-Takwir", "Al-Infitar", "Al-Mutaffifin", "Al-Inshiqaq", "Al-Buruj", "At-Tariq", "Al-A'la", "Al-Ghashiyah", "Al-Fajr", "Al-Balad",
        "Ash-Shams", "Al-Layl", "Ad-Duha", "Ash-Sharh", "At-Tin", "Al-Alaq", "Al-Qadr", "Al-Bayyinah", "Az-Zalzalah", "Al-Adiyat",
        "Al-Qari'ah", "At-Takathur", "Al-Asr", "Al-Humazah", "Al-Fil", "Quraysh", "Al-Ma'un", "Al-Kawthar", "Al-Kafirun", "An-Nasr",
        "Al-Masad", "Al-Ikhlas", "Al-Falaq", "An-Nas"
    ];

    static const List<String> _frenchSurahNames = [
        "Al-Fatiha", "Al-Baqara", "Ali 'Imran", "An-Nisa", "Al-Ma'ida", "Al-An'am", "Al-A'raf", "Al-Anfal", "At-Tawba", "Yunus",
        "Hud", "Yusuf", "Ar-Ra'd", "Ibrahim", "Al-Hijr", "An-Nahl", "Al-Isra", "Al-Kahf", "Maryam", "Taha",
        "Al-Anbiya", "Al-Hajj", "Al-Mu'minun", "An-Nur", "Al-Furqan", "Ash-Shu'ara", "An-Naml", "Al-Qasas", "Al-Ankabut", "Ar-Rum",
        "Luqman", "As-Sajda", "Al-Ahzab", "Saba", "Fatir", "Yasin", "As-Saffat", "Sad", "Az-Zumar", "Ghafir",
        "Fussilat", "Ash-Shura", "Az-Zukhruf", "Ad-Dukhan", "Al-Jathiya", "Al-Ahqaf", "Muhammad", "Al-Fath", "Al-Hujurat", "Qaf",
        "Ad-Dhariyat", "At-Tur", "An-Najm", "Al-Qamar", "Ar-Rahman", "Al-Waqi'a", "Al-Hadid", "Al-Mujadila", "Al-Hashr", "Al-Mumtahana",
        "As-Saff", "Al-Jumu'a", "Al-Munafiqun", "At-Taghabun", "At-Talaq", "At-Tahrim", "Al-Mulk", "Al-Qalam", "Al-Haqqa", "Al-Ma'arij",
        "Nuh", "Al-Jinn", "Al-Muzzammil", "Al-Muddaththir", "Al-Qiyama", "Al-Insan", "Al-Mursalat", "An-Naba", "An-Nazi'at", "'Abasa",
        "At-Takwir", "Al-Infitar", "Al-Mutaffifin", "Al-Inshiqaq", "Al-Buruj", "At-Tariq", "Al-A'la", "Al-Ghashiya", "Al-Fajr", "Al-Balad",
        "Ash-Shams", "Al-Layl", "Ad-Duha", "Ash-Sharh", "At-Tin", "Al-Alaq", "Al-Qadr", "Al-Bayyina", "Az-Zalzala", "Al-Adiyat",
        "Al-Qari'a", "At-Takathur", "Al-Asr", "Al-Humaza", "Al-Fil", "Quraysh", "Al-Ma'un", "Al-Kawthar", "Al-Kafirun", "An-Nasr",
        "Al-Masad", "Al-Ikhlas", "Al-Falaq", "An-Nas"
    ];

    static const Map<String, Map<String, String>> _tickerTranslations = {
        'ar': {
            'surah': 'سورة',
            'ayah': 'آية',
            'kursySuffix': ' (استماع مبارك)',
            'kursyPlay': 'استماع آية الكرسي',
            'kursyStop': 'إيقاف آية الكرسي',
            'repeatOn': 'التكرار مفعّل',
            'repeatOff': 'تكرار آية الكرسي',
            'adhanStop': 'إيقاف الأذان',
            'baqarah': 'البقرة',
            'prayerAdhan': '📢 حان الآن موعد أذان الصلاة\nتقبل الله طاعتكم',
            'morningAdhkar': '☀️ أذكار الصباح: حصن يومك بذكر الله واطمئن',
            'morningSub': 'أذكار الصباح',
            'eveningAdhkar': '🌙 أذكار المساء: أرح قلبك واختم يومك بالطاعات',
            'eveningSub': 'أذكار المساء',
            'iftarDua': '🌙 دعاء الإفطار: ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
            'suhoorDua': '🌙 تَسَحَّرُوا فَإِنَّ فِي السَّحُورِ بَرَكَةً  ✨  وَبِالْأَسْحَارِ هُمْ يَسْتَغْفِرُونَ',
            'qiblaPrefix': '🧭 اتجاه القبلة في ',
            'qiblaSuffix': ' - انقر لعرض البوصلة بدقة',
            'general': '✨ ألا بذكر الله تطمئن القلوب ✨     🌿 سُبْحَانَ ٱللَّهِ 🌿     🤲 الْحَمْدُ لِلَّهِ 🤲     💫 لَا إِلَـٰهَ إِلَّا ٱللَّهُ 🌿',
            'general1': '✨ اللَّهُمَّ مَالِكَ الْمُلْكِ تُؤْتِي الْمُلْكَ مَنْ تَشَاءُ، وَتَنْزِعُ الْمُلْكَ مِمَّنْ تَشَاءُ، وَتُعِزُّ مَنْ تَشَاءُ، وَتُذِلُّ مَنْ تَشَاءُ، بِيَدِكَ الْخَيْرُ إِنَّكَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.✨     🌿 رَحْمَنَ الدُّنْيَا وَالْآخِرَةِ وَرَحِيمُهُمَا، تُعْطِيهُمَا مَنْ تَشَاءُ، وَتَمْنَعُ مِنْهُمَا مَنْ تَشَاءُ، ارْحَمْنِي رَحْمَةً تُغْنِينِي بِهَا عَنْ رَحْمَةِ مَنْ سِوَاكَ  🌿   ',
            'general2': '✨ لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ  ✨     🌿 ',
        },
        'en': {
            'surah': 'Surah',
            'ayah': 'Ayah',
            'kursySuffix': ' (Blessed Listening)',
            'kursyPlay': 'Listen to Ayat Al-Kursi',
            'kursyStop': 'Stop Ayat Al-Kursi',
            'repeatOn': 'Repeat is on',
            'repeatOff': 'Repeat Ayat Al-Kursi',
            'adhanStop': 'Stop Adhan',
            'baqarah': 'Al-Baqarah',
            'prayerAdhan': '📢 Prayer call (Adhan) time - May Allah accept your obedience',
            'morningAdhkar': '☀️ Morning Adhkar: Fortify your day with the remembrance of Allah',
            'morningSub': 'Morning Adhkar',
            'eveningAdhkar': '🌙 Evening Adhkar: Rest your heart and end your day in obedience',
            'eveningSub': 'Evening Adhkar',
            'iftarDua': '🌙 Iftar dua: ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ — The thirst is gone, the veins are moistened, and the reward is confirmed, if Allah wills',
            'suhoorDua': '🌙 Suhoor: تَسَحَّرُوا فَإِنَّ فِي السَّحُورِ بَرَكَةً — Take suhoor, for in suhoor there is blessing  ✨  وَبِالْأَسْحَارِ هُمْ يَسْتَغْفِرُونَ — and at dawn they seek forgiveness',
            'qiblaPrefix': '🧭 Qibla direction in ',
            'qiblaSuffix': ' - Tap to view compass accurately',
            'general': '✨ Verily, in the remembrance of Allah do hearts find rest ✨     🌿 Subhanallah 🌿     🤲 Alhamdulillah 🌿',
            'general1': '✨ O Allah, Owner of Sovereignty, You give sovereignty to whom You will... ✨',
            'general2': '✨ There is no might nor power except with Allah ✨',
        },
        'fr': {
            'surah': 'Sourate',
            'ayah': 'Verset',
            'kursySuffix': ' (Écoute bénie)',
            'kursyPlay': 'Écouter Ayat Al-Kursi',
            'kursyStop': 'Arrêter Ayat Al-Kursi',
            'repeatOn': 'Répétition activée',
            'repeatOff': 'Répéter Ayat Al-Kursi',
            'adhanStop': 'Arrêter l\'Adhan',
            'baqarah': 'Al-Baqarah',
            'prayerAdhan': '📢 C\'est l\'heure de l\'Adhan - Qu\'Allah accepte votre obéissance',
            'morningAdhkar': '☀️ Adhkar du matin : Fortifiez votre journée par le rappel d\'Allah',
            'morningSub': 'Adhkar du matin',
            'eveningAdhkar': '🌙 Adhkar du soir : Reposez votre cœur par l\'obéissance',
            'eveningSub': 'Adhkar du soir',
            'iftarDua': '🌙 Invocation de la rupture du jeûne : ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ — La soif est partie, les veines sont humidifiées et la récompense est confirmée, si Allah le veut',
            'suhoorDua': '🌙 Suhoor : تَسَحَّرُوا فَإِنَّ فِي السَّحُورِ بَرَكَةً — Prenez le suhoor, car il y a une bénédiction dans le suhoor  ✨  وَبِالْأَسْحَارِ هُمْ يَسْتَغْفِرُونَ — et à l\'aube ils demandent pardon',
            'qiblaPrefix': '🧭 Direction de la Qibla à ',
            'qiblaSuffix': ' - Appuyez pour voir la boussole',
            'general': '✨ Certes, c\'est par le rappel d\'Allah que s\'apaisent les cœurs ✨',
            'general1': '✨ Ô Allah, Maître de la royauté... ✨',
            'general2': '✨ Il n\'y a de force ni de puissance qu\'en Allah ✨',
        },
        'hi': {
            'surah': 'सूरा',
            'ayah': 'आयत',
            'kursySuffix': ' (शुभ सुनना)',
            'kursyPlay': 'आयत अल-कुर्सी सुनें',
            'kursyStop': 'आयत अल-कुर्सी रोकें',
            'repeatOn': 'दोहराव चालू',
            'repeatOff': 'आयत अल-कुर्सी दोहराएँ',
            'adhanStop': 'अज़ान रोकें',
            'baqarah': 'अल-बकरा',
            'prayerAdhan': '📢 अज़ान का समय\nअल्लाह आपकी इबादत कुबूल करे',
            'morningAdhkar': '☀️ सुबह के अज़कर: अल्लाह की याद से दिन मजबूत करें',
            'morningSub': 'सुबह के अज़कर',
            'eveningAdhkar': '🌙 शाम के अज़कर: दिल को आराम दें',
            'eveningSub': 'शाम के अज़कर',
            'iftarDua': '🌙 इफ़्तार की दुआ: ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ — प्यास बुझ गई, नसें तर हो गईं और इन्शा अल्लाह सवाब पक्का हो गया',
            'suhoorDua': '🌙 सहरी: تَسَحَّرُوا فَإِنَّ فِي السَّحُورِ بَرَكَةً — सहरी खाओ, क्योंकि सहरी में बरकत है  ✨  وَبِالْأَسْحَارِ هُمْ يَسْتَغْفِرُونَ — और सुबह से पहले वे क्षमा माँगते हैं',
            'qiblaPrefix': '🧭 ',
            'qiblaSuffix': ' में क़िबला दिशा\nकंपास देखने के लिए टैप करें',
            'general': '✨ बेशक अल्लाह की याद से दिलों को सुकून मिलता है ✨',
            'general1': '✨ हे अल्लाह! राज-पाट के मालिक... ✨',
            'general2': '✨ अल्लाह के सिवा कोई ताकत और शक्ति नहीं है ✨',
        },
    };

    List<TickerItem> _tickerItems = [];

    Timer? _prayerCheckTimer;
    Timer? _smoothScrollTimer;

    String _displayCity = "الرياض";

    DateTime? _fajrTime;
    DateTime? _dhuhrTime;
    DateTime? _asrTime;
    DateTime? _maghribTime;
    DateTime? _ishaTime;

    bool _isAdhanTimeActive = false;
    bool _isIftarDuaActive = false;
    bool _isSuhoorDuaActive = false;
    int? _activeAdhanPrayerIndex;
    DateTime? _adhanStartedAt;
    int? _dismissedAdhanSlotMillis;

    bool _isInitializing = false;
    bool _reinitRequested = false;

    final ScrollController _scrollController = ScrollController();

    bool _isKursyPlaying = false;
    bool _isKursyFadingOut = false;
    DateTime? _kursyStartedAt;
    bool _kursyRepeat = false; // اختيار المستخدم، يُحفظ في kursy_repeat
    String _langCode = 'ar';

    StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
    bool _isAdhanAudioPlaying = false;

    final List<TapGestureRecognizer> _recognizers = [];

    // 🌟 كاش لقائمة الآيات: تُحمّل مرة واحدة فقط بـ initState بدل ما كانت
    // تُستعلم من جديد من قاعدة البيانات (بدون LIMIT — يعني كل الـ 6236 آية
    // مع JOIN) كل 10 ثواني عبر _prayerCheckTimer طول ما الشاشة الرئيسية
    // مفتوحة. كان هذا يستهلك بطارية ومعالج بلا داعٍ إطلاقًا.
    List<Map<String, dynamic>>? _cachedAyahs;

    void _clearRecognizers() {
        for (var rec in _recognizers) {
            rec.dispose();
        }
        _recognizers.clear();
    }

    Timer? _flipConfirmTimer;
    static const Duration _flipConfirmDelay = Duration(milliseconds: 500);

    void _startListeningForFlipToMute() {
        _accelerometerSubscription?.cancel();
        _flipConfirmTimer?.cancel();
        _flipConfirmTimer = null;

        _accelerometerSubscription = accelerometerEventStream().listen((AccelerometerEvent event) {
            final bool isFaceDown = event.z < -8.5 && (_isAdhanAudioPlaying || _isKursyPlaying);

            if (isFaceDown) {
                _flipConfirmTimer ??= Timer(_flipConfirmDelay, () {
                    debugPrint("تم تأكيد قلب الهاتف لأسفل -> كتم الصوت وإيقاف التنبيه");
                    _stopAllAudioAndAlerts();
                });
            } else {
                _flipConfirmTimer?.cancel();
                _flipConfirmTimer = null;
            }
        });
    }

    void _stopListeningForFlipToMute() {
        _accelerometerSubscription?.cancel();
        _accelerometerSubscription = null;
        _flipConfirmTimer?.cancel();
        _flipConfirmTimer = null;
    }

    Future<void> _stopAllAudioAndAlerts() async {
        final prefs = await SharedPreferences.getInstance();

        if (_isKursyPlaying) {
            _kursyStartedAt = null;
            try {
                await widget.onStopKursy?.call();
            } catch (e) {
                debugPrint("خطأ أثناء إيقاف صوت آية الكرسي: $e");
            }
        }

        if (_isAdhanTimeActive) {
            _dismissedAdhanSlotMillis = _adhanStartedAt?.millisecondsSinceEpoch;
            // 🌟 نحفظ كتم الأذان بالتخزين الدائم أيضًا (بنفس أسلوب آية الكرسي)،
            // بدل ما يضل بمتغير بالذاكرة بس. قبل كذا، لو المستخدم كتم الأذان
            // بقلب الهاتف ثم أغلق التطبيق وأعاد فتحه خلال نافذة الـ 204 ثانية،
            // كانت الحالة "تُنسى" وممكن يرجع التنبيه يفعّل من جديد بالغلط.
            if (_dismissedAdhanSlotMillis != null) {
                await prefs.setInt('adhan_dismissed_slot', _dismissedAdhanSlotMillis!);
            }
            final int? idx = _activeAdhanPrayerIndex;
            try {
                if (idx != null) {
                    if (idx == -1) {
                        await NotificationService.instance.stopTestPrayerNow();
                    } else {
                        await NotificationService.instance.stopPrayerToday(idx);
                    }
                }
            } catch (e) {
                debugPrint("خطأ أثناء إيقاف صوت الأذان: $e");
            }
        }

        if (_isAdhanAudioPlaying) {
            widget.onStopAdhan?.call();
        }

        if (mounted) {
            setState(() {
                _isKursyPlaying = false;
                _isKursyFadingOut = false;
                _isAdhanAudioPlaying = false;
                _isAdhanTimeActive = false;
                _activeAdhanPrayerIndex = null;
                _adhanStartedAt = null;
            });
        }

        if (_scrollController.hasClients) {
            _scrollController.jumpTo(0.0);
        }

        _stopListeningForFlipToMute();
        await _initializeSmartTicker();
    }

    @override
    void initState() {
        super.initState();
        WidgetsBinding.instance.addObserver(this);

        // 🌟 تحميل الآيات مرة واحدة فقط عند فتح الودجت، بدل تكرار الاستعلام
        // الثقيل داخل _initializeSmartTicker() كل مرة تُستدعى فيها.
        _loadCachedAyahsThenInit();
        _loadKursyRepeat();

        _prayerCheckTimer = Timer.periodic(
            const Duration(seconds: 10),
                (timer) {
                _checkTriggers();
            },
        );

        _smoothScrollTimer = Timer.periodic(const Duration(milliseconds: 35), (timer) {
            if (!mounted || !_scrollController.hasClients) return;

            if (_isKursyPlaying) {
                final DateTime? started = _kursyStartedAt;
                if (started != null) {
                    final Duration elapsed = DateTime.now().difference(started);
                    if (elapsed >= _kursyDuration) {
                        if (_kursyRepeat) {
                            _restartKursyCycle();
                        } else {
                            _finishKursy();
                        }
                    } else {
                        _syncKursyText(elapsed);
                    }
                }
                return;
            }

            final double maxScroll = _scrollController.position.maxScrollExtent;
            if (maxScroll <= 0) return;

            final double currentScroll = _scrollController.offset;
            const double increment = 1.4;

            if (currentScroll >= maxScroll) {
                _scrollController.jumpTo(0.0);
            } else {
                _scrollController.jumpTo(currentScroll + increment);
            }
        });
    }

    Future<void> _loadCachedAyahsThenInit() async {
        try {
            _cachedAyahs = await QuranDbHelper.getAyahsForTicker();
        } catch (e) {
            debugPrint("خطأ في تحميل كاش الآيات: $e");
            _cachedAyahs = [];
        }
        await _initializeSmartTicker();
    }

    @override
    void dispose() {
        WidgetsBinding.instance.removeObserver(this);
        _prayerCheckTimer?.cancel();
        _smoothScrollTimer?.cancel();
        _scrollController.dispose();
        _stopListeningForFlipToMute();
        _clearRecognizers();
        super.dispose();
    }

    @override
    void didChangeAppLifecycleState(AppLifecycleState state) {
        if (state == AppLifecycleState.resumed) {
            _checkTriggers();
        }
    }

    Future<void> _loadKursyRepeat() async {
        final prefs = await SharedPreferences.getInstance();
        final bool saved = prefs.getBool('kursy_repeat') ?? false;
        if (mounted && saved != _kursyRepeat) {
            setState(() => _kursyRepeat = saved);
        }
    }

    // 🌟 آية الكرسي بتحكم المستخدم: ضغطة تشغّل الصوت مع تمرير النص، وضغطة أخرى توقفه.
    Future<void> _toggleKursy() async {
        HapticFeedback.mediumImpact();
        if (_isKursyPlaying) {
            await _stopKursyByUser();
            return;
        }
        if (_isAdhanTimeActive) return; // لا نتداخل مع وقت الأذان

        _kursyStartedAt = DateTime.now();
        _isKursyPlaying = true;
        _isKursyFadingOut = false;
        _startListeningForFlipToMute();
        if (_scrollController.hasClients) {
            _scrollController.jumpTo(0.0);
        }
        await _initializeSmartTicker();
        try {
            await widget.onPlayKursy?.call(_kursyRepeat);
        } catch (e) {
            debugPrint("خطأ أثناء تشغيل صوت آية الكرسي: $e");
        }
    }

    Future<void> _stopKursyByUser() async {
        _kursyStartedAt = null;
        if (mounted) {
            setState(() {
                _isKursyPlaying = false;
                _isKursyFadingOut = false;
            });
        } else {
            _isKursyPlaying = false;
        }
        try {
            await widget.onStopKursy?.call();
        } catch (e) {
            debugPrint("خطأ أثناء إيقاف صوت آية الكرسي: $e");
        }
        if (!_isAdhanTimeActive) {
            _stopListeningForFlipToMute();
        }
        if (_scrollController.hasClients) {
            _scrollController.jumpTo(0.0);
        }
        await _initializeSmartTicker();
    }

    Future<void> _toggleKursyRepeat() async {
        HapticFeedback.selectionClick();
        final bool newValue = !_kursyRepeat;
        setState(() => _kursyRepeat = newValue);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('kursy_repeat', newValue);
        widget.onKursyRepeatChanged?.call(newValue);
    }

    // دورة جديدة من النص أثناء التكرار (الصوت يُكرَّر من جهة المشغّل)
    void _restartKursyCycle() {
        _kursyStartedAt = DateTime.now();
        if (_scrollController.hasClients) {
            _scrollController.jumpTo(0.0);
        }
    }

    bool _isInAdhkarWindow(DateTime? anchor, DateTime now) {
        if (anchor == null) return false;
        final DateTime start = anchor.add(_adhkarStartDelay);
        return !now.isBefore(start) && now.isBefore(start.add(_adhkarWindow));
    }

    // هل اليوم الهجري الحالي في رمضان؟ (بنفس طريقة الشاشة الرئيسية مع تصحيح التاريخ الهجري)
    bool _isRamadanToday(SharedPreferences prefs, DateTime now) {
        if (_debugAlwaysShowRamadanDuas) return true;
        final int adj = prefs.getInt(NotificationService.kHijriAdjust) ?? 0;
        final DateTime today = DateTime(now.year, now.month, now.day).add(Duration(days: adj));
        final hj = uq.HijriUq.fromGregorian(today);
        return hj != null && hj.month == 9;
    }

    bool _isInIftarDuaWindow(DateTime now) {
        if (_debugAlwaysShowRamadanDuas) return true;
        final DateTime? m = _maghribTime;
        if (m == null) return false;
        return !now.isBefore(m.subtract(_iftarWindowBefore)) && now.isBefore(m.add(_iftarWindowAfter));
    }

    bool _isInSuhoorDuaWindow(DateTime now) {
        if (_debugAlwaysShowRamadanDuas) return true;
        final DateTime? f = _fajrTime;
        if (f == null) return false;
        return !now.isBefore(f.subtract(_suhoorWindow)) && now.isBefore(f);
    }

    void _syncKursyText(Duration elapsed) {
        if (!mounted || !_isKursyPlaying || !_scrollController.hasClients) return;
        final double maxScroll = _scrollController.position.maxScrollExtent;
        if (maxScroll <= 0) return;
        final double progress = (elapsed.inMilliseconds / _kursyDuration.inMilliseconds).clamp(0.0, 1.0);
        _scrollController.jumpTo((maxScroll * progress).clamp(0.0, maxScroll));
    }

    Future<void> _finishKursy() async {
        if (!_isKursyPlaying) return;
        _kursyStartedAt = null;
        try {
            await widget.onStopKursy?.call();
        } catch (e) {
            debugPrint("خطأ أثناء إنهاء صوت آية الكرسي: $e");
        }

        if (mounted) {
            setState(() {
                _isKursyPlaying = false;
                _isKursyFadingOut = true;
            });
        } else {
            _isKursyPlaying = false;
        }

        await Future.delayed(const Duration(milliseconds: 450));

        if (mounted) {
            setState(() {
                _isKursyFadingOut = false;
            });
        }

        if (!_isAdhanTimeActive) {
            _stopListeningForFlipToMute();
        }

        if (_scrollController.hasClients) {
            _scrollController.jumpTo(0.0);
        }

        await _initializeSmartTicker();
    }

    Future<void> _findActiveAdhanSlot(SharedPreferences prefs, DateTime now) async {
        // 🌟 نقرأ آخر شريحة أذان مكتومة من التخزين الدائم أيضًا، مو بس من
        // المتغير بالذاكرة — يحمي من نسيان حالة الكتم بعد إغلاق/فتح التطبيق.
        final int savedDismissed = prefs.getInt('adhan_dismissed_slot') ?? 0;
        final int effectiveDismissed = _dismissedAdhanSlotMillis ?? savedDismissed;

        final List<MapEntry<int, DateTime?>> realSlots = [
            MapEntry(0, _fajrTime),
            MapEntry(1, _dhuhrTime),
            MapEntry(2, _asrTime),
            MapEntry(3, _maghribTime),
            MapEntry(4, _ishaTime),
        ];

        int? activeIndex;
        DateTime? activeStart;

        for (final entry in realSlots) {
            final DateTime? t = entry.value;
            if (t == null) continue;
            final Duration elapsed = now.difference(t);
            if (elapsed >= Duration.zero &&
                elapsed < _adhanDuration &&
                t.millisecondsSinceEpoch != effectiveDismissed) {
                activeIndex = entry.key;
                activeStart = t;
                break;
            }
        }

        if (activeIndex == null) {
            final int testAt = prefs.getInt('prayer_test_fire_at') ?? 0;
            if (testAt > 0) {
                final DateTime t = DateTime.fromMillisecondsSinceEpoch(testAt);
                final Duration elapsed = now.difference(t);
                if (elapsed >= Duration.zero &&
                    elapsed < _adhanDuration &&
                    t.millisecondsSinceEpoch != effectiveDismissed) {
                    activeIndex = -1;
                    activeStart = t;
                }
            }
        }

        final bool wasActive = _isAdhanTimeActive;
        _isAdhanTimeActive = activeIndex != null;
        _activeAdhanPrayerIndex = activeIndex;
        _adhanStartedAt = activeStart;

        if (_isAdhanTimeActive && !wasActive) {
            widget.onPlayAdhan();
        }

        if (_isAdhanTimeActive && !_isAdhanAudioPlaying) {
            _isAdhanAudioPlaying = true;
            _startListeningForFlipToMute();
        } else if (!_isAdhanTimeActive) {
            if (_isAdhanAudioPlaying) {
                _isAdhanAudioPlaying = false;
            }
            if (!_isKursyPlaying) {
                _stopListeningForFlipToMute();
            }
        }
    }

    Future<void> _initializeSmartTicker() async {
        if (_isInitializing) {
            _reinitRequested = true; // نعيد التهيئة فور انتهاء الحالية حتى لا يضيع التحديث
            return;
        }
        _isInitializing = true;

        try {
            final DateTime now = DateTime.now();
            final prefs = await SharedPreferences.getInstance();

            final String langCode = prefs.getString('selected_language') ?? 'ar';
            _langCode = langCode;
            final t = _tickerTranslations[langCode] ?? _tickerTranslations['ar']!;

            _displayCity = prefs.getString('selectedCity') ?? "الرياض";

            final double lat = prefs.getDouble('latitude') ?? 24.7136;
            final double lng = prefs.getDouble('longitude') ?? 46.6753;
            final Coordinates myCoordinates = Coordinates(lat, lng);
            final CalculationParameters params = CalculationMethod.umm_al_qura.getParameters();
            final PrayerTimes prayerTimes = PrayerTimes.today(myCoordinates, params);

            _fajrTime = prayerTimes.fajr;
            _dhuhrTime = prayerTimes.dhuhr;
            _asrTime = prayerTimes.asr;
            _maghribTime = prayerTimes.maghrib;
            _ishaTime = prayerTimes.isha;

            await _findActiveAdhanSlot(prefs, now);

            // إذا بدأ وقت الأذان أثناء تشغيل آية الكرسي، نوقف الآية ونترك الأذان
            if (_isAdhanTimeActive && _isKursyPlaying) {
                _isKursyPlaying = false;
                _kursyStartedAt = null;
                try {
                    await widget.onStopKursy?.call();
                } catch (e) {
                    debugPrint("خطأ أثناء إيقاف آية الكرسي لبدء الأذان: $e");
                }
            }

            final List<TickerItem> items = [];
            _isIftarDuaActive = false;
            _isSuhoorDuaActive = false;

            if (_isKursyPlaying) {
                items.add(
                    TickerItem(
                        text: "﴿ $_ayatAlKursyText ﴾[${t['surah']} ${t['baqarah']} ${t['ayah']} 255]${t['kursySuffix']}",
                        type: TickerType.kursy,
                        targetPage: 42,
                        fontFamily: 'HafsUthmanic',
                        textColor: const Color(0xFFB08D2C),
                        fontSize: 21,
                        backgroundColor: const Color(0xFFE8F5E9), // 🌟 خلفية ذهبية هادئة وفخمة خاصة بآية الكرسي
                    ),
                );
            } else if (_isAdhanTimeActive) {
                items.add(
                    TickerItem(
                        text: t['prayerAdhan']!,
                        type: TickerType.prayer,
                        textColor: const Color(0xFFD32F2F),
                        fontSize: 20,
                        backgroundColor: const Color(0xFFFFEBEE), // أحمر فاتح جداً ومريح
                    )
                );
            } else {
                // 🌟 نستخدم الكاش المحمّل مسبقًا بدل استعلام قاعدة البيانات
                // من جديد بكل استدعاء (كان يجيب كل القرآن بدون LIMIT كل 10 ثواني).
                final List<Map<String, dynamic>> allAyahs = _cachedAyahs ?? [];
                if (allAyahs.isNotEmpty) {
                    final String todayKey = DateFormat('yyyyMMdd').format(now);
                    final String? lastSavedDay = prefs.getString('last_ayah_ticker_date');
                    int currentAyahIndex = prefs.getInt('current_ayah_ticker_index') ?? 0;

                    if (currentAyahIndex < 0 || currentAyahIndex >= allAyahs.length) {
                        currentAyahIndex = 0;
                    }

                    if (lastSavedDay == null) {
                        currentAyahIndex = 0;
                        await prefs.setInt('current_ayah_ticker_index', 0);
                        await prefs.setString('last_ayah_ticker_date', todayKey);
                    } else if (lastSavedDay != todayKey) {
                        currentAyahIndex = (currentAyahIndex + 1) % allAyahs.length;
                        await prefs.setInt('current_ayah_ticker_index', currentAyahIndex);
                        await prefs.setString('last_ayah_ticker_date', todayKey);
                    }

                    final Map<String, dynamic> currentAyah = allAyahs[currentAyahIndex];
                    int surahNum = currentAyah['surah_number'] ?? currentAyah['surah_id'] ?? 1;

                    String surahDisplay = currentAyah['surah_name'] ?? '';
                    if (langCode == 'en') {
                        surahDisplay = (surahNum >= 1 && surahNum <= _englishSurahNames.length)
                            ? _englishSurahNames[surahNum - 1]
                            : surahDisplay;
                    } else if (langCode == 'fr') {
                        surahDisplay = (surahNum >= 1 && surahNum <= _frenchSurahNames.length)
                            ? _frenchSurahNames[surahNum - 1]
                            : surahDisplay;
                    } else if (langCode == 'hi') {
                        surahDisplay = (surahNum >= 1 && surahNum <= _englishSurahNames.length)
                            ? _englishSurahNames[surahNum - 1]
                            : surahDisplay;
                    }

                    items.add(
                        TickerItem(
                            text: "﴿ ${currentAyah['text']} ﴾ - [${t['surah']} $surahDisplay - ${t['ayah']} ${currentAyah['ayah_num']}]",
                            type: TickerType.ayah,
                            targetPage: currentAyah['page'] ?? 1,
                            fontFamily: 'HafsUthmanic',
                            textColor: const Color(0xFFB08D2C),
                            fontSize: 21,
                        ),
                    );
                }

                // 🌙 دعاء الإفطار وتذكير السحور (رمضان فقط)
                if (_isRamadanToday(prefs, now)) {
                    final bool darkTheme = (prefs.getString('app_theme') ?? 'classic') == 'dark';
                    final Color duaColor = darkTheme ? const Color(0xFFFFD54F) : const Color(0xFF8A5A00);
                    if (_isInIftarDuaWindow(now)) {
                        _isIftarDuaActive = true;
                        items.add(TickerItem(text: t['iftarDua']!, type: TickerType.ramadan, textColor: duaColor, fontSize: 19));
                    }
                    if (_isInSuhoorDuaWindow(now)) {
                        _isSuhoorDuaActive = true;
                        items.add(TickerItem(text: t['suhoorDua']!, type: TickerType.ramadan, textColor: duaColor, fontSize: 19));
                    }
                }

                // أذكار الصباح: ثلاث ساعات من أذان الفجر
                if (_isInAdhkarWindow(_fajrTime, now)) {
                    items.add(
                        TickerItem(
                            text: t['morningAdhkar']!,
                            type: TickerType.adhkar,
                            subCategory: t['morningSub'],
                            backgroundColor: const Color(0xFFFFF8E1), // 🌟 خلفية صباحية هادئة (أصفر فاتح دافئ)
                        ),
                    );
                }

                // أذكار المساء: ثلاث ساعات من أذان المغرب
                if (_isInAdhkarWindow(_maghribTime, now)) {
                    items.add(
                        TickerItem(
                            text: t['eveningAdhkar']!,
                            type: TickerType.adhkar,
                            subCategory: t['eveningSub'],
                            backgroundColor: const Color(0xFFE8EAF6), // 🌟 خلفية مسائية هادئة (أزرق ليلي خفيف)
                        ),
                    );
                }

                items.add(TickerItem(text: "${t['qiblaPrefix']}$_displayCity${t['qiblaSuffix']}", type: TickerType.qibla));

                items.add(
                    TickerItem(
                        text: t['general']!,
                        type: TickerType.general,
                    ),
                );
                // 🌟 إضافة الأذكار والأدعية العامة الجديدة لتدور في الشريط الذكي
                items.add(
                    TickerItem(
                        text: t['general1']!,
                        type: TickerType.general,
                    ),
                );
                items.add(
                    TickerItem(
                        text: t['general2']!,
                        type: TickerType.general,
                    ),
                );
            }

            if (!mounted) return;

            setState(() {
                _tickerItems = items;
            });

        } catch (e) {
            debugPrint("خطأ في جلب بيانات الشريط: $e");
        } finally {
            _isInitializing = false;
            if (_reinitRequested && mounted) {
                _reinitRequested = false;
                _initializeSmartTicker();
            }
        }
    }

    void _checkTriggers() {
        _initializeSmartTicker();
    }

    TapGestureRecognizer _createRecognizerForTicker(TickerItem item) {
        final recognizer = TapGestureRecognizer();
        recognizer.onTap = () {
            HapticFeedback.mediumImpact();
            if (item.type == TickerType.prayer) {
                widget.onNavigateToPrayers?.call();
                navigatorKey.currentState?.pushNamed('/prayers_screen');
            } else if (item.type == TickerType.ayah || item.type == TickerType.kursy) {
                final page = item.targetPage ?? (item.type == TickerType.kursy ? 42 : 1);
                widget.onNavigateToQuran?.call(page);
                navigatorKey.currentState?.push(
                    MaterialPageRoute(builder: (context) => QuranPageScreen(startPage: page)),
                );
            } else if (item.type == TickerType.adhkar) {
                final cat = item.subCategory ?? "أذكار الصباح";
                widget.onNavigateToAdhkar?.call(cat);
                QuranDbHelper.getAzkarByPrefix(cat).then((list) {
                    if (mounted && list.isNotEmpty) {
                        navigatorKey.currentState?.push(
                            MaterialPageRoute(builder: (context) => AzkarDetailsPage(title: cat, azkarList: list)),
                        );
                    }
                });
            } else if (item.type == TickerType.qibla) {
                navigatorKey.currentState?.push(
                    MaterialPageRoute(builder: (context) => const QiblaScreen()),
                );
            } else if (item.type == TickerType.ramadan) {
                navigatorKey.currentState?.push(
                    MaterialPageRoute(builder: (context) => const ImsakiyahScreen()),
                );
            } else if (item.type == TickerType.general) {
                navigatorKey.currentState?.push(
                    MaterialPageRoute(builder: (context) => const SebhaScreen()),
                );
            }
        };
        _recognizers.add(recognizer);
        return recognizer;
    }

    List<InlineSpan> _buildMarqueeSpans(
        Color defaultTextColor,
        String defaultFontFamily,
        ) {
        _clearRecognizers();

        if (_tickerItems.isEmpty) {
            return [const TextSpan(text: '')];
        }

        final List<InlineSpan> spans = [];

        const TextSpan separator = TextSpan(
            text: '           ❖           ',
            style: TextStyle(
                fontSize: 18,
                color: Color(0xFFDCD6CD),
                fontWeight: FontWeight.normal,
            ),
        );

        List<InlineSpan> buildItemSpans(TickerItem item) {
            final itemRecognizer = _createRecognizerForTicker(item);

            if (item.type == TickerType.ayah || item.type == TickerType.kursy) {
                final parts = item.text.split(RegExp(r'(?=﴿)|(?<=﴾)'));
                List<InlineSpan> itemSpans = [];
                for (final part in parts) {
                    if (part.isEmpty) continue;
                    bool isVerse = part.startsWith('﴿') && part.endsWith('﴾');

                    double verseFontSize = item.fontSize ?? 18;
                    if (item.type == TickerType.ayah && isVerse) {
                        verseFontSize = 26;
                    }

                    itemSpans.add(
                        TextSpan(
                            text: isVerse ? " $part " : part,
                            recognizer: itemRecognizer,
                            style: TextStyle(
                                fontSize: isVerse ? verseFontSize : (item.fontSize ?? 18),
                                fontWeight: isVerse ? FontWeight.w900 : FontWeight.bold,
                                color: isVerse ? (item.textColor ?? const Color(0xFFB08D2C)) : defaultTextColor,
                                fontFamily: isVerse ? (item.fontFamily ?? 'HafsUthmanic') : defaultFontFamily,
                                height: 1.5,
                            ),
                        ),
                    );
                }
                return itemSpans;
            } else {
                return [
                    TextSpan(
                        text: item.text,
                        recognizer: itemRecognizer,
                        style: TextStyle(
                            fontSize: item.fontSize ?? 18,
                            fontWeight: FontWeight.bold,
                            color: item.textColor ?? defaultTextColor,
                            fontFamily: item.fontFamily ?? defaultFontFamily,
                            height: 1.5,
                        ),
                    ),
                ];
            }
        }

        for (final TickerItem item in _tickerItems) {
            spans.addAll(buildItemSpans(item));
            spans.add(separator);
        }

        for (final TickerItem item in _tickerItems) {
            if (item.type == TickerType.kursy) {
                continue;
            }
            spans.addAll(buildItemSpans(item));
            spans.add(separator);
        }

        return spans;
    }

    // 🌟 أيقونات التحكم على يمين الشريط:
    // - زر الصوت: يشغّل/يوقف آية الكرسي بصوت القارئ مع تمرير النص.
    // - زر التكرار: يكرر الآية حتى يوقفها المستخدم.
    // - وقت الأذان: يتحول الزر إلى إيقاف الأذان.
    Widget _buildLeadingControls(Color iconColor) {
        final t = _tickerTranslations[_langCode] ?? _tickerTranslations['ar']!;
        const Color activeColor = Color(0xFFB08D2C);

        Widget control({
            required IconData icon,
            required Color color,
            required String tooltip,
            required VoidCallback onTap,
            double size = 22,
        }) {
            return Tooltip(
                message: tooltip,
                child: InkResponse(
                    onTap: onTap,
                    radius: 22,
                    child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(icon, color: color, size: size),
                    ),
                ),
            );
        }

        if (_isAdhanTimeActive) {
            return control(
                icon: Icons.notifications_off_rounded,
                color: const Color(0xFFD32F2F),
                tooltip: t['adhanStop']!,
                onTap: () {
                    HapticFeedback.mediumImpact();
                    _stopAllAudioAndAlerts();
                },
            );
        }

        return Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
                control(
                    icon: _isKursyPlaying ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
                    color: _isKursyPlaying ? activeColor : iconColor,
                    tooltip: _isKursyPlaying ? t['kursyStop']! : t['kursyPlay']!,
                    onTap: _toggleKursy,
                ),
                control(
                    icon: Icons.repeat_rounded,
                    color: _kursyRepeat ? activeColor : iconColor.withValues(alpha: 0.45),
                    tooltip: _kursyRepeat ? t['repeatOn']! : t['repeatOff']!,
                    onTap: _toggleKursyRepeat,
                    size: 19,
                ),
            ],
        );
    }

    @override
    Widget build(BuildContext context) {
        final DateTime now = DateTime.now(); // 🌟 أضف هذا السطر هنا لحل مشكلة الـ Undefined name

        return FutureBuilder<SharedPreferences>(
            future: SharedPreferences.getInstance(),
            builder: (context, snapshot) {
                String theme = snapshot.hasData ? (snapshot.data!.getString('app_theme') ?? 'classic') : 'classic';

                final bool isDark = (theme == 'dark');
                final bool isGreen = (theme == 'green');

                // 🌟 تحديد الخلفية بدقة حسب الحالة النشطة الحالية للشريط
                Color dynamicContainerBg;
                if (isDark) {
                    dynamicContainerBg = const Color(0xFF2C2C2C);
                } else if (_isAdhanTimeActive) {
                    dynamicContainerBg = const Color(0xFFFFEBEE); // خلفية الأذان
                } else if (_isKursyPlaying) {
                    dynamicContainerBg = const Color(0xFFE8F5E9); // خلفية آية الكرسي
                } else if (_isIftarDuaActive) {
                    dynamicContainerBg = const Color(0xFFFFF3E0); // 🌙 خلفية دعاء الإفطار
                } else if (_isSuhoorDuaActive) {
                    dynamicContainerBg = const Color(0xFFEDE7F6); // 🌙 خلفية السحور
                } else if (_isInAdhkarWindow(_fajrTime, now)) {
                    dynamicContainerBg = const Color(0xFFFFF8E1); // ☀️ خلفية أذكار الصباح
                } else if (_isInAdhkarWindow(_maghribTime, now)) {
                    dynamicContainerBg = const Color(0xFFE8EAF6); // 🌙 خلفية أذكار المساء
                } else {
                    dynamicContainerBg = isGreen ? const Color(0xFFDCEFE1) : Colors.white;
                }

                final Color borderColor = isDark
                    ? const Color(0xFF444444)
                    : (_isAdhanTimeActive
                    ? const Color(0xFFE57373)
                    : (_isKursyPlaying
                    ? const Color(0xFFFBC02D)
                    : (isGreen ? const Color(0xFF2E8B57) : const Color(0xFFDCD6CD))));

                final Color defaultTextColor = isDark
                    ? Colors.white
                    : (isGreen ? const Color(0xFF0B3B1F) : const Color(0xFF2E1A16));

                final Color iconColor = isDark
                    ? const Color(0xFFCFB53B)
                    : (isGreen ? const Color(0xFF145A32) : const Color(0xFF5A5A5A));

                return AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    width: double.infinity,
                    height: 70,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                        color: dynamicContainerBg, // 🌟 الخلفية الديناميكية المتغيرة
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: borderColor, width: 1.5),
                        boxShadow: [
                            BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                            ),
                        ],
                    ),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                            _buildLeadingControls(iconColor),
                            const SizedBox(width: 8),
                            Expanded(
                                child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 450),
                                    curve: Curves.easeOut,
                                    opacity: _isKursyFadingOut ? 0.0 : 1.0,
                                    child: SingleChildScrollView(
                                        controller: _scrollController,
                                        scrollDirection: Axis.horizontal,
                                        physics: const NeverScrollableScrollPhysics(),
                                        padding: EdgeInsets.zero,
                                        child: Text.rich(
                                            TextSpan(
                                                children: _buildMarqueeSpans(defaultTextColor, 'KSAfont1'),
                                            ),
                                            textAlign: TextAlign.right,
                                            maxLines: 1,
                                        ),
                                    ),
                                ),
                            ),
                        ],
                    ),
                );
            },
        );
    }
}