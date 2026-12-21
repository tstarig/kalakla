import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_palette.dart';
import 'hijri_uq.dart';

// متتبع الصلوات: يعلّم المستخدم الصلوات الخمس التي أدّاها كل يوم،
// ويعرض السلسلة المتواصلة ونسبة الالتزام الأسبوعية والشهرية.
// كل البيانات تُحفظ على هاتف المستخدم فقط (SharedPreferences) ولا تُرسل لأي جهة.

const Map<String, Map<String, String>> _t = {
  'ar': {
    'title': 'متتبع الصلوات',
    'today': 'اليوم',
    'yesterday': 'أمس',
    'done_of': '{n} من ٥ صلوات',
    'streak': 'السلسلة',
    'best': 'أفضل سلسلة',
    'month': 'هذا الشهر',
    'days': '{n} يوم',
    'all_done': 'أتممتَ صلوات اليوم، تقبّل الله منك',
    'keep_on': 'حافظ على صلواتك',
    'mark_all': 'تحديد الكل',
    'clear': 'مسح',
    'week': 'آخر سبعة أيام',
    'fajr': 'الفجر',
    'dhuhr': 'الظهر',
    'asr': 'العصر',
    'maghrib': 'المغرب',
    'isha': 'العشاء',
    'note': 'بياناتك تُحفظ على هاتفك فقط. اضغط على أي يوم من الأسبوع لتعديل صلواته.',
  },
  'en': {
    'title': 'Prayer Tracker',
    'today': 'Today',
    'yesterday': 'Yesterday',
    'done_of': '{n} of 5 prayers',
    'streak': 'Streak',
    'best': 'Best streak',
    'month': 'This month',
    'days': '{n} days',
    'all_done': 'You completed today’s prayers. May Allah accept',
    'keep_on': 'Keep up your prayers',
    'mark_all': 'Mark all',
    'clear': 'Clear',
    'week': 'Last seven days',
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'maghrib': 'Maghrib',
    'isha': 'Isha',
    'note': 'Your data stays on your phone only. Tap any day of the week to edit its prayers.',
  },
  'fr': {
    'title': 'Suivi des prières',
    'today': 'Aujourd’hui',
    'yesterday': 'Hier',
    'done_of': '{n} prières sur 5',
    'streak': 'Série',
    'best': 'Meilleure série',
    'month': 'Ce mois',
    'days': '{n} jours',
    'all_done': 'Vous avez accompli les prières du jour. Qu’Allah accepte',
    'keep_on': 'Persévérez dans vos prières',
    'mark_all': 'Tout cocher',
    'clear': 'Effacer',
    'week': 'Sept derniers jours',
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'maghrib': 'Maghrib',
    'isha': 'Icha',
    'note': 'Vos données restent sur votre téléphone uniquement. Touchez un jour de la semaine pour modifier ses prières.',
  },
  'hi': {
    'title': 'नमाज़ ट्रैकर',
    'today': 'आज',
    'yesterday': 'कल',
    'done_of': '5 में से {n} नमाज़ें',
    'streak': 'लगातार',
    'best': 'सबसे लंबी',
    'month': 'इस महीने',
    'days': '{n} दिन',
    'all_done': 'आज की नमाज़ें पूरी हुईं। अल्लाह क़ुबूल करे',
    'keep_on': 'अपनी नमाज़ें जारी रखें',
    'mark_all': 'सब चिह्नित करें',
    'clear': 'मिटाएँ',
    'week': 'पिछले सात दिन',
    'fajr': 'फ़ज्र',
    'dhuhr': 'ज़ुहर',
    'asr': 'असर',
    'maghrib': 'मग़रिब',
    'isha': 'इशा',
    'note': 'आपका डेटा सिर्फ़ आपके फ़ोन में रहता है। किसी भी दिन पर टैप करके उसकी नमाज़ें बदलें।',
  },
};

// اختصارات أيام الأسبوع (الإثنين أولاً) لكل لغة
const Map<String, List<String>> _weekdays = {
  'ar': ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'],
  'en': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
  'fr': ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'],
  'hi': ['सोम', 'मंगल', 'बुध', 'गुरु', 'शुक्र', 'शनि', 'रवि'],
};

const List<String> _keys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
const List<IconData> _icons = [
  Icons.nightlight_round,
  Icons.wb_sunny_rounded,
  Icons.brightness_6_rounded,
  Icons.nights_stay_rounded,
  Icons.bedtime_rounded,
];

// لوحة الأخضر النعناعي (نفس ألوان شاشات الصلاة)، وبقية الثيمات على اللوحة المشتركة
const AppPalette _kMint = AppPalette(
  bg: Color(0xFFDCEFE2),
  overlay: Color(0xDDDCEFE2),
  pattern: Color(0x262E7D4F),
  gold: Color(0xFF8A6D1B),
  tileA: Color(0xFFDDF7E9),
  tileB: Color(0xFFA8E6C4),
  text: Color(0xFF0B3B26),
  muted: Color(0xFF3F6B55),
);

AppPalette _trackerPalette(String theme) => theme == 'green' ? _kMint : AppPalette.of(theme);

class PrayerTrackerScreen extends StatefulWidget {
  const PrayerTrackerScreen({super.key});

  @override
  State<PrayerTrackerScreen> createState() => _PrayerTrackerScreenState();
}

class _PrayerTrackerScreenState extends State<PrayerTrackerScreen> {
  static const String _kPrefix = 'ptrack_';
  static const Color _okColor = Color(0xFF2E9E57);

  String _theme = 'classic';
  String _lang = 'ar';
  bool _loading = true;
  SharedPreferences? _prefs;

  late DateTime _today;
  int _sel = 0; // عدد الأيام الماضية للتاريخ المحدّد (0 = اليوم)

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _load();
  }

  Map<String, String> get _tr => _t[_lang] ?? _t['ar']!;

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _prefs = prefs;
      _theme = prefs.getString('app_theme') ?? 'classic';
      _lang = prefs.getString('selected_language') ?? 'ar';
      _loading = false;
    });
  }

  // ---------------------------------------------------------------------------
  // البيانات
  // ---------------------------------------------------------------------------

  DateTime _dayAt(int daysAgo) => DateTime(_today.year, _today.month, _today.day - daysAgo);

  String _key(DateTime d) =>
      '$_kPrefix${d.year.toString().padLeft(4, '0')}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';

  List<bool> _bits(DateTime d) {
    final String s = _prefs?.getString(_key(d)) ?? '';
    return List<bool>.generate(5, (int i) => i < s.length && s[i] == '1');
  }

  int _count(DateTime d) => _bits(d).where((bool b) => b).length;

  Future<void> _saveBits(DateTime d, List<bool> bits) async {
    final SharedPreferences? prefs = _prefs;
    if (prefs == null) return;
    final String s = bits.map((bool b) => b ? '1' : '0').join();
    if (s == '00000') {
      await prefs.remove(_key(d));
    } else {
      await prefs.setString(_key(d), s);
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggle(int index) async {
    final DateTime d = _dayAt(_sel);
    final List<bool> bits = _bits(d);
    bits[index] = !bits[index];
    HapticFeedback.selectionClick();
    await _saveBits(d, bits);
  }

  Future<void> _setAll(bool value) async {
    HapticFeedback.selectionClick();
    await _saveBits(_dayAt(_sel), List<bool>.filled(5, value));
  }

  // السلسلة الحالية: أيام متتالية اكتملت فيها الصلوات الخمس.
  // إن لم يكتمل اليوم بعد فتُحسب من أمس حتى لا تنقطع السلسلة قبل نهاية اليوم.
  int get _streak {
    int n = 0;
    int i = _count(_today) == 5 ? 0 : 1;
    while (i < 1000 && _count(_dayAt(i)) == 5) {
      n++;
      i++;
    }
    return n;
  }

  int get _bestStreak {
    int best = 0;
    int run = 0;
    for (int i = 400; i >= 0; i--) {
      if (_count(_dayAt(i)) == 5) {
        run++;
        if (run > best) best = run;
      } else {
        run = 0;
      }
    }
    return best;
  }

  // نسبة الالتزام من بداية الشهر الميلادي حتى اليوم
  int get _monthPercent {
    int done = 0;
    for (int d = 1; d <= _today.day; d++) {
      done += _count(DateTime(_today.year, _today.month, d));
    }
    final int total = _today.day * 5;
    return total == 0 ? 0 : (done * 100 / total).round();
  }

  // ---------------------------------------------------------------------------
  // أدوات مساعدة
  // ---------------------------------------------------------------------------

  String _n(int v) => HijriUq.digits(v, _lang);

  List<Color> _heroColors() {
    switch (_theme) {
      case 'dark':
        return const [Color(0xFF2B2B2B), Color(0xFF141414)];
      case 'green':
        return const [Color(0xFF2E9A68), Color(0xFF175F3E)];
      case 'colorful':
        return const [Color(0xFF1E3A8A), Color(0xFF0B1B4D)];
      default:
        return const [Color(0xFF4E3B33), Color(0xFF2A1812)];
    }
  }

  String _dayLabel(int daysAgo) {
    final Map<String, String> t = _tr;
    if (daysAgo == 0) return t['today']!;
    if (daysAgo == 1) return t['yesterday']!;
    final DateTime d = _dayAt(daysAgo);
    final List<String> names = _weekdays[_lang] ?? _weekdays['ar']!;
    return '${names[d.weekday - 1]} ${_n(d.day)}/${_n(d.month)}';
  }

  // ---------------------------------------------------------------------------
  // الواجهة
  // ---------------------------------------------------------------------------

  Widget _heroStat(String label, String value, Color accent) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.5), width: 1.0),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: Colors.white70)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, fontWeight: FontWeight.bold, color: accent)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(AppPalette p) {
    final Map<String, String> t = _tr;
    final List<Color> hc = _heroColors();
    final int done = _count(_dayAt(_sel));
    final String message = done == 5 ? t['all_done']! : t['keep_on']!;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: hc, begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.gold.withValues(alpha: 0.75), width: 1.4),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), offset: const Offset(0, 5), blurRadius: 12)],
      ),
      child: Column(
        children: [
          Text(
            _dayLabel(_sel),
            style: const TextStyle(fontFamily: 'Zakhrfa', fontSize: 22, color: Color(0xFFFFE082)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 108,
            height: 108,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: done / 5,
                    strokeWidth: 9,
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFE082)),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_n(done), style: const TextStyle(fontFamily: 'KSAfont1', fontSize: 32, color: Colors.white, height: 1.1)),
                    Text('/ ${_n(5)}', style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, color: Colors.white70)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 14.5, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _heroStat(t['streak']!, t['days']!.replaceAll('{n}', _n(_streak)), const Color(0xFFFFE082)),
              const SizedBox(width: 8),
              _heroStat(t['best']!, t['days']!.replaceAll('{n}', _n(_bestStreak)), Colors.white),
              const SizedBox(width: 8),
              _heroStat(t['month']!, '${_n(_monthPercent)}%', const Color(0xFF9BE7B4)),
            ],
          ),
        ],
      ),
    );
  }

  // شريط الأسبوع: عمود لكل يوم بارتفاع يتناسب مع عدد الصلوات، والضغط عليه يحدّده للتعديل
  Widget _buildWeek(AppPalette p) {
    final Map<String, String> t = _tr;
    final bool rtl = _lang == 'ar';
    // اليوم الحالي دائماً في أقصى اليمين: الترتيب الطبيعي في العربية ومعكوس في اللغات الأخرى
    final List<int> order = List<int>.generate(7, (int i) => i);
    final List<int> shown = rtl ? order : order.reversed.toList();

    Widget col(int daysAgo) {
      final int c = _count(_dayAt(daysAgo));
      final bool selected = daysAgo == _sel;
      final bool full = c == 5;
      final DateTime d = _dayAt(daysAgo);
      final List<String> names = _weekdays[_lang] ?? _weekdays['ar']!;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _sel = daysAgo),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
            decoration: BoxDecoration(
              color: selected ? p.gold.withValues(alpha: 0.18) : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.gold.withValues(alpha: selected ? 0.9 : 0.25), width: selected ? 1.4 : 1.0),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 54,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 14,
                      height: 4 + 50 * c / 5,
                      decoration: BoxDecoration(
                        color: full ? _okColor : p.gold.withValues(alpha: c == 0 ? 0.25 : 0.85),
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    names[d.weekday - 1],
                    style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, fontWeight: selected ? FontWeight.bold : FontWeight.normal, color: p.text),
                  ),
                ),
                const SizedBox(height: 2),
                Text(_n(d.day), style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: p.muted)),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      decoration: appCardDecoration(p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, right: 6, bottom: 8),
            child: Text(t['week']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: p.gold)),
          ),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: shown.map(col).toList()),
        ],
      ),
    );
  }

  Widget _prayerRow(AppPalette p, int i) {
    final Map<String, String> t = _tr;
    final bool on = _bits(_dayAt(_sel))[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _toggle(i),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: appCardDecoration(p, radius: 18).copyWith(
              border: Border.all(color: (on ? _okColor : p.gold).withValues(alpha: on ? 0.9 : 0.5), width: on ? 1.6 : 1.3),
            ),
            child: Row(
              children: [
                Icon(_icons[i], size: 24, color: p.gold),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    t[_keys[i]]!,
                    style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.text),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? _okColor : Colors.transparent,
                    border: Border.all(color: on ? _okColor : p.muted.withValues(alpha: 0.6), width: 1.6),
                  ),
                  child: on ? const Icon(Icons.check_rounded, size: 19, color: Colors.white) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _smallButton(AppPalette p, String label, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: p.gold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: p.gold),
                const SizedBox(width: 6),
                Text(label, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNote(AppPalette p) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, size: 16, color: p.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(_tr['note']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12, height: 1.6, color: p.muted)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = _trackerPalette(_theme);
    final Map<String, String> t = _tr;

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
                  appHeader(context, p, t['title']!),
                  Expanded(
                    child: _loading
                        ? Center(child: CircularProgressIndicator(color: p.gold))
                        : ListView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
                            children: [
                              _buildHero(p),
                              _buildWeek(p),
                              for (int i = 0; i < 5; i++) _prayerRow(p, i),
                              Row(
                                children: [
                                  _smallButton(p, t['mark_all']!, Icons.done_all_rounded, () => _setAll(true)),
                                  const SizedBox(width: 10),
                                  _smallButton(p, t['clear']!, Icons.refresh_rounded, () => _setAll(false)),
                                ],
                              ),
                              const SizedBox(height: 14),
                              _buildNote(p),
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
