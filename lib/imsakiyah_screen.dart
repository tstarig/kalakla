import 'dart:async';
import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_palette.dart';
import 'hijri_uq.dart';

// ===========================================================================
// إمساكية رمضان: أوقات الإمساك والفجر والظهر والعصر والمغرب (الإفطار) والعشاء
// لكل يوم من رمضان القادم (أو الحالي)، حسب الموقع المحفوظ وطريقة أم القرى.
// ===========================================================================

class _ImDay {
  final int hDay;
  final DateTime date;
  final DateTime imsak;
  final DateTime fajr;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  const _ImDay({
    required this.hDay,
    required this.date,
    required this.imsak,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });
}

const Map<String, Map<String, String>> _t = {
  'ar': {
    'title': 'إمساكية رمضان',
    'ramadan_of': 'رمضان {y} هـ',
    'starts': 'يبدأ {d}',
    'days_to': 'رمضان بعد {n} يوم',
    'tomorrow': 'رمضان غداً بإذن الله',
    'ramadan_day': 'اليوم {n} من رمضان',
    'iftar_in': 'الإفطار بعد',
    'imsak_in': 'الإمساك بعد',
    'imsak': 'الإمساك',
    'fajr': 'الفجر',
    'dhuhr': 'الظهر',
    'asr': 'العصر',
    'iftar': 'المغرب · الإفطار',
    'iftar_short': 'الإفطار',
    'isha': 'العشاء',
    'today': 'اليوم',
    'd1': 'العشر الأولى',
    'd2': 'العشر الوسطى',
    'd3': 'العشر الأخيرة',
    'share_title': 'إمساكية رمضان {y} هـ - {c}',
    'note': 'الأوقات بحسب طريقة أم القرى لموقعك المحفوظ. الإمساك قبل الفجر بعشر دقائق احتياطاً.',
  },
  'en': {
    'title': 'Ramadan Imsakiyah',
    'ramadan_of': 'Ramadan {y} AH',
    'starts': 'Starts {d}',
    'days_to': 'Ramadan in {n} days',
    'tomorrow': 'Ramadan starts tomorrow',
    'ramadan_day': 'Day {n} of Ramadan',
    'iftar_in': 'Iftar in',
    'imsak_in': 'Imsak in',
    'imsak': 'Imsak',
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'iftar': 'Maghrib · Iftar',
    'iftar_short': 'Iftar',
    'isha': 'Isha',
    'today': 'Today',
    'd1': 'First ten days',
    'd2': 'Middle ten days',
    'd3': 'Last ten days',
    'share_title': 'Ramadan {y} AH Imsakiyah - {c}',
    'note': 'Times follow the Umm al-Qura method for your saved location. Imsak is set 10 minutes before Fajr as a precaution.',
  },
  'fr': {
    'title': 'Imsakiyah du Ramadan',
    'ramadan_of': 'Ramadan {y} H',
    'starts': 'Début : {d}',
    'days_to': 'Ramadan dans {n} jours',
    'tomorrow': 'Le Ramadan commence demain',
    'ramadan_day': 'Jour {n} du Ramadan',
    'iftar_in': 'Iftar dans',
    'imsak_in': 'Imsak dans',
    'imsak': 'Imsak',
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'iftar': 'Maghrib · Iftar',
    'iftar_short': 'Iftar',
    'isha': 'Icha',
    'today': 'Aujourd\'hui',
    'd1': 'Les dix premiers jours',
    'd2': 'Les dix jours du milieu',
    'd3': 'Les dix derniers jours',
    'share_title': 'Imsakiyah Ramadan {y} H - {c}',
    'note': 'Horaires selon la méthode Umm al-Qura pour votre position enregistrée. L\'Imsak est fixé 10 minutes avant le Fajr par précaution.',
  },
  'hi': {
    'title': 'रमज़ान इम्साकिया',
    'ramadan_of': 'रमज़ान {y} हि.',
    'starts': 'शुरू: {d}',
    'days_to': 'रमज़ान में {n} दिन',
    'tomorrow': 'रमज़ान कल से शुरू',
    'ramadan_day': 'रमज़ान का दिन {n}',
    'iftar_in': 'इफ़्तार में',
    'imsak_in': 'इम्साक में',
    'imsak': 'इम्साक',
    'fajr': 'फ़ज्र',
    'dhuhr': 'ज़ुहर',
    'asr': 'असर',
    'iftar': 'मग़रिब · इफ़्तार',
    'iftar_short': 'इफ़्तार',
    'isha': 'इशा',
    'today': 'आज',
    'd1': 'पहले दस दिन',
    'd2': 'बीच के दस दिन',
    'd3': 'आख़िरी दस दिन',
    'share_title': 'रमज़ान {y} हि. इम्साकिया - {c}',
    'note': 'समय आपकी सहेजी जगह के लिए उम्म अल-क़ुरा पद्धति से हैं। इम्साक फ़ज्र से 10 मिनट पहले एहतियातन रखा गया है।',
  },
};

class ImsakiyahScreen extends StatefulWidget {
  const ImsakiyahScreen({super.key});

  @override
  State<ImsakiyahScreen> createState() => _ImsakiyahScreenState();
}

class _ImsakiyahScreenState extends State<ImsakiyahScreen> {
  static const double _heroHeight = 236;
  static const double _cardHeight = 178;
  static const double _decadeHeight = 50;

  String _theme = 'classic';
  String _lang = 'ar';
  String _city = '';
  bool _loading = true;
  int _hYear = 1448;
  List<_ImDay> _days = [];
  int _todayIndex = -1;
  DateTime _now = DateTime.now();
  Timer? _timer;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Map<String, String> get _tr => _t[_lang] ?? _t['ar']!;

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String theme = prefs.getString('app_theme') ?? 'classic';
    final String lang = prefs.getString('selected_language') ?? 'ar';
    final String city = prefs.getString('selectedCity') ?? 'الرياض';
    final double lat = prefs.getDouble('latitude') ?? 24.7136;
    final double lng = prefs.getDouble('longitude') ?? 46.6753;

    final DateTime today = DateTime.now();
    final HijriDate? hj = HijriUq.fromGregorian(today);
    int year = hj?.year ?? 1448;
    if (hj != null && hj.month >= 10) year += 1; // بعد رمضان نعرض رمضان القادم
    if (!HijriUq.supports(year)) year = HijriUq.lastYear;

    final Coordinates coords = Coordinates(lat, lng);
    final CalculationParameters params = CalculationMethod.umm_al_qura.getParameters();
    final int count = HijriUq.daysInMonth(year, 9);

    final List<_ImDay> days = [];
    int todayIdx = -1;
    for (int d = 1; d <= count; d++) {
      final DateTime g = HijriUq.toGregorian(year, 9, d);
      final PrayerTimes pt = PrayerTimes(coords, DateComponents(g.year, g.month, g.day), params);
      days.add(_ImDay(
        hDay: d,
        date: g,
        imsak: pt.fajr.subtract(const Duration(minutes: 10)),
        fajr: pt.fajr,
        dhuhr: pt.dhuhr,
        asr: pt.asr,
        maghrib: pt.maghrib,
        isha: pt.isha,
      ));
      if (g.year == today.year && g.month == today.month && g.day == today.day) todayIdx = d - 1;
    }

    if (!mounted) return;
    setState(() {
      _theme = theme;
      _lang = lang;
      _city = city;
      _hYear = year;
      _days = days;
      _todayIndex = todayIdx;
      _loading = false;
    });

    if (todayIdx > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToToday());
    }
  }

  void _scrollToToday() {
    if (!_scroll.hasClients || _todayIndex < 0) return;
    final double offset = _heroHeight + _todayIndex * (_cardHeight + 12) + (_todayIndex ~/ 10 + 1) * _decadeHeight - 8;
    _scroll.animateTo(
      math.min(offset, _scroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
    );
  }

  // ---------------------------------------------------------------------------
  // أدوات مساعدة
  // ---------------------------------------------------------------------------

  String _fmt(DateTime t) {
    final int h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final String m = t.minute.toString().padLeft(2, '0');
    final String suffix = t.hour < 12 ? (_lang == 'ar' ? 'ص' : 'AM') : (_lang == 'ar' ? 'م' : 'PM');
    return '$h:$m $suffix';
  }

  String _fmtDuration(Duration d) {
    final int total = d.inSeconds < 0 ? 0 : d.inSeconds;
    final String h = (total ~/ 3600).toString().padLeft(2, '0');
    final String m = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
    final String s = (total % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _dateLine(DateTime d) {
    final List<String> months = HijriUq.gregorianMonthNames[_lang] ?? HijriUq.gregorianMonthNames['ar']!;
    return '${HijriUq.weekdayName(d, _lang)} ${HijriUq.digits(d.day, _lang)} ${months[d.month - 1]}';
  }

  List<Color> _heroColors() {
    switch (_theme) {
      case 'dark':
        return const [Color(0xFF2B2B2B), Color(0xFF141414)];
      case 'green':
        return const [Color(0xFF1F6B27), Color(0xFF0B3010)];
      case 'colorful':
        return const [Color(0xFF1E3A8A), Color(0xFF0B1B4D)];
      default:
        return const [Color(0xFF4E3B33), Color(0xFF2A1812)];
    }
  }

  String _shareText() {
    final Map<String, String> t = _tr;
    final StringBuffer b = StringBuffer();
    b.writeln(t['share_title']!.replaceAll('{y}', HijriUq.digits(_hYear, _lang)).replaceAll('{c}', _city));
    b.writeln();
    for (final _ImDay d in _days) {
      b.writeln('${HijriUq.digits(d.hDay, _lang)} • ${_dateLine(d.date)}');
      b.writeln('${t['imsak']} ${_fmt(d.imsak)}  |  ${t['fajr']} ${_fmt(d.fajr)}  |  ${t['iftar_short']} ${_fmt(d.maghrib)}');
    }
    return b.toString();
  }

  // ---------------------------------------------------------------------------
  // الواجهة
  // ---------------------------------------------------------------------------

  Widget _buildHero(AppPalette p) {
    final Map<String, String> t = _tr;
    final List<Color> hc = _heroColors();
    final List<Widget> inner = [];

    if (_days.isNotEmpty && _todayIndex >= 0) {
      final _ImDay d = _days[_todayIndex];
      String label = '';
      Duration remain = Duration.zero;
      if (_now.isBefore(d.imsak)) {
        label = t['imsak_in']!;
        remain = d.imsak.difference(_now);
      } else if (_now.isBefore(d.maghrib)) {
        label = t['iftar_in']!;
        remain = d.maghrib.difference(_now);
      } else if (_todayIndex + 1 < _days.length) {
        label = t['imsak_in']!;
        remain = _days[_todayIndex + 1].imsak.difference(_now);
      }
      inner.addAll([
        Text(
          t['ramadan_day']!.replaceAll('{n}', HijriUq.digits(d.hDay, _lang)),
          style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFFFE082)),
        ),
        const SizedBox(height: 8),
        if (label.isNotEmpty) ...[
          Text(label, style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, color: Colors.white70)),
          const SizedBox(height: 2),
          Text(
            _fmtDuration(remain),
            style: const TextStyle(fontFamily: 'KSAfont1', fontSize: 38, color: Colors.white, letterSpacing: 1.5, height: 1.15),
          ),
        ],
        const SizedBox(height: 10),
        Row(
          children: [
            _heroTime(t['imsak']!, _fmt(d.imsak)),
            const SizedBox(width: 10),
            _heroTime(t['iftar_short']!, _fmt(d.maghrib)),
          ],
        ),
      ]);
    } else if (_days.isNotEmpty) {
      final DateTime first = _days.first.date;
      final DateTime today = DateTime(_now.year, _now.month, _now.day);
      final int daysTo = first.difference(today).inDays;
      final String headline = daysTo <= 1 ? t['tomorrow']! : t['days_to']!.replaceAll('{n}', HijriUq.digits(daysTo, _lang));
      inner.addAll([
        Text(
          headline,
          textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 21, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 6),
        Text(
          t['starts']!.replaceAll('{d}', '${_dateLine(first)} ${HijriUq.digits(first.year, _lang)}'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, color: Colors.white70),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _heroTime(t['imsak']!, _fmt(_days.first.imsak)),
            const SizedBox(width: 10),
            _heroTime(t['iftar_short']!, _fmt(_days.first.maghrib)),
          ],
        ),
      ]);
    }

    return Container(
      height: _heroHeight - 16,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: hc, begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.gold.withValues(alpha: 0.75), width: 1.4),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), offset: const Offset(0, 5), blurRadius: 12)],
      ),
      child: Stack(
        children: [
          Positioned(
            left: -6,
            top: -4,
            child: Icon(Icons.nightlight_round, size: 74, color: const Color(0xFFFFE082).withValues(alpha: 0.16)),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                t['ramadan_of']!.replaceAll('{y}', HijriUq.digits(_hYear, _lang)),
                style: const TextStyle(fontFamily: 'Zakhrfa', fontSize: 22, color: Color(0xFFFFE082)),
              ),
              const SizedBox(height: 6),
              ...inner,
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroTime(String label, String time) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFFE082).withValues(alpha: 0.45), width: 1.0),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: Colors.white70)),
            const SizedBox(height: 2),
            Text(time, style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _decadeHeader(AppPalette p, String text) {
    return SizedBox(
      height: _decadeHeight,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1.2,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.0), p.gold.withValues(alpha: 0.7)])),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              text,
              style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: p.gold),
            ),
          ),
          Expanded(
            child: Container(
              height: 1.2,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.7), p.gold.withValues(alpha: 0.0)])),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(AppPalette p, String label, String time, {Color? tint}) {
    final Color c = tint ?? p.gold;
    final bool special = tint != null;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        decoration: BoxDecoration(
          color: c.withValues(alpha: special ? 0.16 : 0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.withValues(alpha: special ? 0.75 : 0.28), width: special ? 1.3 : 1.0),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 10.5, color: special ? c : p.muted, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(time, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14.5, fontWeight: FontWeight.bold, color: p.text)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dayCard(AppPalette p, _ImDay d, bool isToday) {
    final Map<String, String> t = _tr;
    const Color imsakColor = Color(0xFF2E9E8F);
    const Color iftarColor = Color(0xFFE08A2B);
    final HijriDate? hj = HijriUq.fromGregorian(d.date);
    final String hijriText = hj == null
        ? ''
        : '${HijriUq.digits(hj.day, _lang)} ${HijriUq.monthName(hj.month, _lang)} ${HijriUq.digits(hj.year, _lang)}';

    return Container(
      height: _cardHeight,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: appCardDecoration(p).copyWith(
        border: Border.all(color: p.gold.withValues(alpha: isToday ? 0.95 : 0.5), width: isToday ? 2.0 : 1.3),
        boxShadow: [
          BoxShadow(
            color: isToday ? p.gold.withValues(alpha: 0.35) : Colors.black.withValues(alpha: 0.10),
            offset: const Offset(0, 4),
            blurRadius: isToday ? 14 : 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              appMedallion(p, label: HijriUq.digits(d.hDay, _lang), size: 46, fontSize: 17),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _dateLine(d.date),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: p.text),
                    ),
                    const SizedBox(height: 2),
                    Text(hijriText, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted)),
                  ],
                ),
              ),
              if (isToday)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Text(t['today']!, style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, fontWeight: FontWeight.bold, color: appOnGold)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _chip(p, t['imsak']!, _fmt(d.imsak), tint: imsakColor),
              _chip(p, t['fajr']!, _fmt(d.fajr)),
              _chip(p, t['dhuhr']!, _fmt(d.dhuhr)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _chip(p, t['asr']!, _fmt(d.asr)),
              _chip(p, t['iftar']!, _fmt(d.maghrib), tint: iftarColor),
              _chip(p, t['isha']!, _fmt(d.isha)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _shareButton(AppPalette p) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _days.isEmpty ? null : () => Share.share(_shareText()),
        child: Ink(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [p.tileA, p.tileB]),
            border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.3),
          ),
          child: Icon(Icons.ios_share_rounded, size: 20, color: p.gold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(_theme);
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
                  appHeader(context, p, t['title']!, action: _shareButton(p)),
                  Expanded(
                    child: _loading
                        ? Center(child: CircularProgressIndicator(color: p.gold))
                        : ListView.builder(
                            controller: _scroll,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
                            itemCount: _days.length + 2,
                            itemBuilder: (context, index) {
                              if (index == 0) return _buildHero(p);
                              if (index == _days.length + 1) {
                                return Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: p.gold.withValues(alpha: 0.07), borderRadius: BorderRadius.circular(14)),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.info_outline_rounded, color: p.gold, size: 20),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(t['note']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted, height: 1.6)),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              final int i = index - 1;
                              final _ImDay d = _days[i];
                              final Widget card = _dayCard(p, d, i == _todayIndex);
                              if (i % 10 == 0) {
                                final String key = i == 0 ? 'd1' : (i == 10 ? 'd2' : 'd3');
                                return Column(children: [_decadeHeader(p, t[key]!), card]);
                              }
                              return card;
                            },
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
