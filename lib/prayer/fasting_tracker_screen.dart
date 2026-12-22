import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_palette.dart';
import 'prayer_palette.dart';
import 'hijri_uq.dart';

// متتبع صيام رمضان: يعلّم المستخدم كل يوم (صمت / أفطرت) ويحسب أيام القضاء.
// كل البيانات تُحفظ على هاتف المستخدم فقط (SharedPreferences) ولا تُرسل لأي جهة.

const Map<String, Map<String, String>> _t = {
  'ar': {
    'title': 'متتبع الصيام',
    'ramadan_of': 'رمضان {y} هـ',
    'tomorrow': 'يبدأ رمضان غداً بإذن الله',
    'days_to': 'يبدأ رمضان بعد {n} يوماً',
    'day_of': 'اليوم {n} من {c}',
    'ended': 'انتهى الشهر، تقبّل الله منا ومنكم',
    'fasted': 'صمتُ',
    'missed': 'أفطرتُ',
    'left': 'المتبقي',
    'today_q': 'اليوم {n}: هل صمتَ؟',
    'yes_fasted': 'نعم، صمتُ',
    'no_missed': 'لم أصم',
    'accepted': 'تقبّل الله صيامك',
    'locked': 'لا يمكن تعليم يوم لم يأتِ بعد',
    'before_hint': 'سيُفتح التعليم عند بداية رمضان. تقبّل الله طاعتكم.',
    'legend_fasted': 'صمت',
    'legend_missed': 'أفطرت',
    'legend_none': 'لم يُعلَّم',
    'qada_title': 'قضاء الأيام',
    'qada_none': 'لا أيام عليك قضاؤها',
    'qada_due': 'عليك قضاء {n} يوماً',
    'qada_done': 'قضيتُ يوماً',
    'qada_undo': 'تراجع',
    'note': 'بياناتك تُحفظ على هاتفك فقط. الأيام المعلَّمة «أفطرتُ» تُحسب عليك أيام قضاء بعد رمضان.',
    'help_title': 'كيف يعمل المتتبع؟',
    'help_body': 'اضغط على أي يوم ليتبدّل بين: صمتُ ← أفطرتُ ← بلا علامة.\nيمكنك تعليم اليوم الحالي من البطاقة العلوية مباشرة.\nالأيام المعلَّمة «أفطرتُ» تظهر في قسم قضاء الأيام، وتخصم منها كلما قضيتَ يوماً.',
    'close': 'إغلاق',
  },
  'en': {
    'title': 'Fasting Tracker',
    'ramadan_of': 'Ramadan {y} AH',
    'tomorrow': 'Ramadan begins tomorrow, God willing',
    'days_to': 'Ramadan starts in {n} days',
    'day_of': 'Day {n} of {c}',
    'ended': 'The month has ended. May Allah accept from us all',
    'fasted': 'Fasted',
    'missed': 'Missed',
    'left': 'Remaining',
    'today_q': 'Day {n}: did you fast?',
    'yes_fasted': 'Yes, I fasted',
    'no_missed': 'I did not fast',
    'accepted': 'May Allah accept your fast',
    'locked': 'You can’t mark a day that hasn’t come yet',
    'before_hint': 'Marking opens when Ramadan begins. May Allah accept your worship.',
    'legend_fasted': 'Fasted',
    'legend_missed': 'Missed',
    'legend_none': 'Not marked',
    'qada_title': 'Make-up days',
    'qada_none': 'You have no days to make up',
    'qada_due': 'You have {n} days to make up',
    'qada_done': 'I made up a day',
    'qada_undo': 'Undo',
    'note': 'Your data stays on your phone only. Days marked “Missed” count as make-up days after Ramadan.',
    'help_title': 'How does it work?',
    'help_body': 'Tap any day to cycle: Fasted → Missed → unmarked.\nYou can mark today directly from the top card.\nDays marked “Missed” appear in Make-up days, and decrease each time you make one up.',
    'close': 'Close',
  },
  'fr': {
    'title': 'Suivi du jeûne',
    'ramadan_of': 'Ramadan {y} H',
    'tomorrow': 'Le Ramadan commence demain, si Dieu le veut',
    'days_to': 'Le Ramadan commence dans {n} jours',
    'day_of': 'Jour {n} sur {c}',
    'ended': 'Le mois est terminé. Qu’Allah accepte de nous tous',
    'fasted': 'Jeûnés',
    'missed': 'Manqués',
    'left': 'Restants',
    'today_q': 'Jour {n} : avez-vous jeûné ?',
    'yes_fasted': 'Oui, j’ai jeûné',
    'no_missed': 'Je n’ai pas jeûné',
    'accepted': 'Qu’Allah accepte votre jeûne',
    'locked': 'Impossible de marquer un jour qui n’est pas encore venu',
    'before_hint': 'Le suivi s’ouvre au début du Ramadan. Qu’Allah accepte votre adoration.',
    'legend_fasted': 'Jeûné',
    'legend_missed': 'Manqué',
    'legend_none': 'Non marqué',
    'qada_title': 'Jours à rattraper',
    'qada_none': 'Aucun jour à rattraper',
    'qada_due': '{n} jours à rattraper',
    'qada_done': 'J’ai rattrapé un jour',
    'qada_undo': 'Annuler',
    'note': 'Vos données restent sur votre téléphone uniquement. Les jours marqués « Manqué » sont à rattraper après le Ramadan.',
    'help_title': 'Comment ça marche ?',
    'help_body': 'Touchez un jour pour alterner : Jeûné → Manqué → non marqué.\nVous pouvez marquer aujourd’hui depuis la carte du haut.\nLes jours « Manqués » apparaissent dans Jours à rattraper, et diminuent à chaque jour rattrapé.',
    'close': 'Fermer',
  },
  'hi': {
    'title': 'रोज़ा ट्रैकर',
    'ramadan_of': 'रमज़ान {y} हिजरी',
    'tomorrow': 'इन्शा अल्लाह रमज़ान कल से शुरू',
    'days_to': 'रमज़ान {n} दिन में शुरू होगा',
    'day_of': 'दिन {n} / {c}',
    'ended': 'महीना पूरा हुआ। अल्लाह हम सबसे क़ुबूल करे',
    'fasted': 'रोज़े रखे',
    'missed': 'छूटे',
    'left': 'बाकी',
    'today_q': 'दिन {n}: क्या आपने रोज़ा रखा?',
    'yes_fasted': 'हाँ, रोज़ा रखा',
    'no_missed': 'रोज़ा नहीं रखा',
    'accepted': 'अल्लाह आपका रोज़ा क़ुबूल करे',
    'locked': 'जो दिन अभी आया नहीं उसे चिह्नित नहीं कर सकते',
    'before_hint': 'रमज़ान शुरू होने पर चिह्नित करना खुलेगा। अल्लाह आपकी इबादत क़ुबूल करे।',
    'legend_fasted': 'रखा',
    'legend_missed': 'छूटा',
    'legend_none': 'चिह्नित नहीं',
    'qada_title': 'क़ज़ा के दिन',
    'qada_none': 'आपके ज़िम्मे कोई क़ज़ा नहीं',
    'qada_due': '{n} दिन क़ज़ा बाकी हैं',
    'qada_done': 'एक दिन क़ज़ा किया',
    'qada_undo': 'वापस',
    'note': 'आपका डेटा सिर्फ़ आपके फ़ोन में रहता है। «छूटे» चिह्नित दिन रमज़ान के बाद क़ज़ा गिने जाते हैं।',
    'help_title': 'यह कैसे काम करता है?',
    'help_body': 'किसी भी दिन पर टैप करें: रखा → छूटा → बिना चिह्न।\nआज का दिन ऊपर वाले कार्ड से सीधे चिह्नित कर सकते हैं।\n«छूटे» दिन क़ज़ा वाले हिस्से में दिखते हैं और हर क़ज़ा के साथ घटते हैं।',
    'close': 'बंद करें',
  },
};

class FastingTrackerScreen extends StatefulWidget {
  const FastingTrackerScreen({super.key});

  @override
  State<FastingTrackerScreen> createState() => _FastingTrackerScreenState();
}

class _FastingTrackerScreenState extends State<FastingTrackerScreen> {
  static const String _kYearPrefix = 'fasting_ramadan_';
  static const String _kQadaDone = 'fasting_qada_done';

  // حالة اليوم: 0 بلا علامة، 1 صمت، 2 أفطرت
  static const int _none = 0;
  static const int _fasted = 1;
  static const int _missed = 2;

  static const Color _missedColor = Color(0xFFD64545);

  String _theme = 'classic';
  String _lang = 'ar';
  bool _loading = true;

  int _hYear = 1448;
  List<int> _states = [];
  int _todayIndex = -1;
  int _phase = 0; // -1 قبل رمضان، 0 أثناءه، 1 بعد انتهائه
  int _daysToStart = 0;
  int _qadaDue = 0;
  int _qadaDone = 0;
  SharedPreferences? _prefs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Map<String, String> get _tr => _t[_lang] ?? _t['ar']!;

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String theme = prefs.getString('app_theme') ?? 'classic';
    final String lang = prefs.getString('selected_language') ?? 'ar';

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final HijriDate? hj = HijriUq.fromGregorian(today);
    int year = hj?.year ?? 1448;
    if (hj != null && hj.month >= 11) year += 1; // بعد شوال نعرض رمضان القادم
    if (!HijriUq.supports(year)) year = HijriUq.lastYear;

    final int count = HijriUq.daysInMonth(year, 9);
    final List<DateTime> dates = [];
    for (int d = 1; d <= count; d++) {
      final DateTime g = HijriUq.toGregorian(year, 9, d);
      dates.add(DateTime(g.year, g.month, g.day));
    }

    int todayIndex = -1;
    for (int i = 0; i < dates.length; i++) {
      if (dates[i] == today) todayIndex = i;
    }
    int phase = 0;
    if (today.isBefore(dates.first)) phase = -1;
    if (today.isAfter(dates.last)) phase = 1;

    final String saved = prefs.getString('$_kYearPrefix$year') ?? '';
    final List<int> states = List<int>.generate(count, (int i) {
      if (i >= saved.length) return _none;
      final int v = int.tryParse(saved[i]) ?? 0;
      return (v < 0 || v > 2) ? _none : v;
    });

    if (!mounted) return;
    setState(() {
      _prefs = prefs;
      _theme = theme;
      _lang = lang;
      _hYear = year;
      _states = states;
      _todayIndex = todayIndex;
      _phase = phase;
      _daysToStart = phase < 0 ? dates.first.difference(today).inDays : 0;
      _loading = false;
    });
    _recomputeQada();
  }

  // مجموع الأيام المعلَّمة «أفطرت» في كل السنوات المحفوظة، مطروحاً منه ما قُضي
  void _recomputeQada() {
    final SharedPreferences? prefs = _prefs;
    if (prefs == null) return;
    int due = 0;
    for (final String k in prefs.getKeys()) {
      if (!k.startsWith(_kYearPrefix)) continue;
      final String v = prefs.getString(k) ?? '';
      due += v.split('').where((String c) => c == '2').length;
    }
    final int done = prefs.getInt(_kQadaDone) ?? 0;
    if (!mounted) return;
    setState(() {
      _qadaDue = due;
      _qadaDone = done;
    });
  }

  Future<void> _save() async {
    final SharedPreferences? prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString('$_kYearPrefix$_hYear', _states.join());
    _recomputeQada();
  }

  bool _canMark(int i) {
    if (_phase < 0) return false;
    if (_phase > 0) return true;
    return i <= _todayIndex;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text, style: const TextStyle(fontFamily: 'KSARegularBold')), duration: const Duration(seconds: 2)));
  }

  void _setDay(int i, int value) {
    if (i < 0 || i >= _states.length) return;
    setState(() => _states[i] = value);
    _save();
    if (value == _fasted) _message(_tr['accepted']!);
  }

  void _cycleDay(int i) {
    if (!_canMark(i)) {
      _message(_phase < 0 ? _tr['before_hint']! : _tr['locked']!);
      return;
    }
    _setDay(i, (_states[i] + 1) % 3);
  }

  Future<void> _changeQada(int delta) async {
    final SharedPreferences? prefs = _prefs;
    if (prefs == null) return;
    final int remaining = _qadaDue - _qadaDone;
    if (delta > 0 && remaining <= 0) return;
    if (delta < 0 && _qadaDone <= 0) return;
    await prefs.setInt(_kQadaDone, _qadaDone + delta);
    _recomputeQada();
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

  int get _fastedCount => _states.where((int s) => s == _fasted).length;
  int get _missedCount => _states.where((int s) => s == _missed).length;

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
            Text(value, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: accent)),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(AppPalette p) {
    final Map<String, String> t = _tr;
    final List<Color> hc = _heroColors();
    final int count = _states.length;
    final int fasted = _fastedCount;

    String headline;
    if (_phase < 0) {
      headline = _daysToStart <= 1 ? t['tomorrow']! : t['days_to']!.replaceAll('{n}', _n(_daysToStart));
    } else if (_phase == 0) {
      headline = t['day_of']!.replaceAll('{n}', _n(_todayIndex + 1)).replaceAll('{c}', _n(count));
    } else {
      headline = t['ended']!;
    }
    final int left = _phase < 0 ? count : (_phase == 0 ? count - _todayIndex - 1 : 0);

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
            t['ramadan_of']!.replaceAll('{y}', _n(_hYear)),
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
                    value: count == 0 ? 0 : fasted / count,
                    strokeWidth: 9,
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFE082)),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_n(fasted), style: const TextStyle(fontFamily: 'KSAfont1', fontSize: 32, color: Colors.white, height: 1.1)),
                    Text('/ ${_n(count)}', style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, color: Colors.white70)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            headline,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 14.5, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _heroStat(t['fasted']!, _n(fasted), const Color(0xFFFFE082)),
              const SizedBox(width: 8),
              _heroStat(t['missed']!, _n(_missedCount), const Color(0xFFFF8A80)),
              const SizedBox(width: 8),
              _heroStat(t['left']!, _n(left), Colors.white),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionButton(AppPalette p, String label, IconData icon, Color color, bool selected, VoidCallback onTap) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: color.withValues(alpha: selected ? 0.9 : 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: selected ? 1.0 : 0.5), width: 1.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: selected ? Colors.white : color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: selected ? Colors.white : p.text),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTodayCard(AppPalette p) {
    if (_phase != 0 || _todayIndex < 0) return const SizedBox.shrink();
    final Map<String, String> t = _tr;
    final int state = _states[_todayIndex];
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: appCardDecoration(p),
      child: Column(
        children: [
          Text(
            t['today_q']!.replaceAll('{n}', _n(_todayIndex + 1)),
            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 15, fontWeight: FontWeight.bold, color: p.text),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _actionButton(p, t['yes_fasted']!, Icons.check_circle_outline_rounded, const Color(0xFF2E9E57), state == _fasted, () => _setDay(_todayIndex, state == _fasted ? _none : _fasted)),
              const SizedBox(width: 10),
              _actionButton(p, t['no_missed']!, Icons.remove_circle_outline_rounded, _missedColor, state == _missed, () => _setDay(_todayIndex, state == _missed ? _none : _missed)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dayCell(AppPalette p, int i) {
    final int state = _states[i];
    final bool locked = !_canMark(i);
    final bool isToday = _phase == 0 && i == _todayIndex;

    Color fill = Colors.transparent;
    Color border = p.gold.withValues(alpha: locked ? 0.18 : 0.5);
    Color numColor = locked ? p.muted.withValues(alpha: 0.5) : p.text;
    IconData? badge;
    Gradient? gradient;

    if (state == _fasted) {
      gradient = const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)], begin: Alignment.topCenter, end: Alignment.bottomCenter);
      border = const Color(0xFFC5953B);
      numColor = appOnGold;
      badge = Icons.check_rounded;
    } else if (state == _missed) {
      fill = _missedColor.withValues(alpha: 0.14);
      border = _missedColor;
      numColor = _missedColor;
      badge = Icons.close_rounded;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _cycleDay(i),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: gradient == null ? fill : null,
                gradient: gradient,
                border: Border.all(color: isToday ? p.gold : border, width: isToday ? 2.4 : 1.3),
                boxShadow: isToday ? [BoxShadow(color: p.gold.withValues(alpha: 0.4), blurRadius: 10)] : null,
              ),
              alignment: Alignment.center,
              child: Text(
                _n(i + 1),
                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 15, fontWeight: FontWeight.bold, color: numColor),
              ),
            ),
          ),
          if (badge != null)
            Positioned(
              top: -3,
              right: -3,
              child: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(shape: BoxShape.circle, color: state == _fasted ? const Color(0xFF2E9E57) : _missedColor),
                child: Icon(badge, size: 11, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _legendItem(AppPalette p, Color color, String label, {bool filled = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color : color.withValues(alpha: 0.15),
            border: Border.all(color: color, width: 1.2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted)),
      ],
    );
  }

  Widget _buildGrid(AppPalette p) {
    final Map<String, String> t = _tr;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: appCardDecoration(p),
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 9,
            crossAxisSpacing: 9,
            childAspectRatio: 1.0,
            children: [for (int i = 0; i < _states.length; i++) _dayCell(p, i)],
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 6,
            children: [
              _legendItem(p, const Color(0xFFC5953B), t['legend_fasted']!, filled: true),
              _legendItem(p, _missedColor, t['legend_missed']!),
              _legendItem(p, p.gold, t['legend_none']!),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQada(AppPalette p) {
    final Map<String, String> t = _tr;
    final int remaining = (_qadaDue - _qadaDone) < 0 ? 0 : (_qadaDue - _qadaDone);
    final bool none = remaining == 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: appCardDecoration(p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.event_repeat_rounded, color: p.gold, size: 22),
              const SizedBox(width: 8),
              Text(t['qada_title']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 15, fontWeight: FontWeight.bold, color: p.text)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            none ? t['qada_none']! : t['qada_due']!.replaceAll('{n}', _n(remaining)),
            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, color: none ? p.muted : _missedColor, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _actionButton(p, t['qada_done']!, Icons.done_all_rounded, const Color(0xFF2E9E57), false, none ? () {} : () => _changeQada(1)),
              const SizedBox(width: 10),
              _actionButton(p, t['qada_undo']!, Icons.undo_rounded, p.gold, false, _qadaDone <= 0 ? () {} : () => _changeQada(-1)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNote(AppPalette p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: p.gold.withValues(alpha: 0.07), borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, color: p.gold, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(_tr['note']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted, height: 1.6)),
          ),
        ],
      ),
    );
  }

  void _showHelp(AppPalette p) {
    final Map<String, String> t = _tr;
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => Directionality(
        textDirection: _lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: p.tileA,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: p.gold.withValues(alpha: 0.6))),
          title: Text(t['help_title']!, style: TextStyle(fontFamily: 'KSARegularBold', fontWeight: FontWeight.bold, color: p.text)),
          content: Text(t['help_body']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, height: 1.8, color: p.text)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(t['close']!, style: TextStyle(fontFamily: 'KSARegularBold', color: p.gold, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _helpButton(AppPalette p) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _showHelp(p),
        child: Ink(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [p.tileA, p.tileB]),
            border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.3),
          ),
          child: Icon(Icons.help_outline_rounded, size: 20, color: p.gold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = prayerPalette(_theme);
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
                  appHeader(context, p, t['title']!, action: _helpButton(p)),
                  Expanded(
                    child: _loading
                        ? Center(child: CircularProgressIndicator(color: p.gold))
                        : ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
                      children: [
                        _buildHero(p),
                        _buildTodayCard(p),
                        _buildGrid(p),
                        _buildQada(p),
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
