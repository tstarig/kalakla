import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_palette.dart';
import 'hijri_uq.dart';
import 'prayer_palette.dart';

// ===========================================================================
// التقويم الهجري (أم القرى): شبكة الشهر بالتاريخين، ومناسبات إسلامية بعلامات ملونة،
// وبطاقة اليوم مع المناسبة القادمة، ومحوّل بين الهجري والميلادي.
// ===========================================================================

class _Ev {
  final int month;
  final int day;
  final String key;
  final int type; // 0 مناسبة كبرى (ذهبي)، 1 صيام مستحب (أخضر)، 2 ليالي الوتر (بنفسجي)
  const _Ev(this.month, this.day, this.key, this.type);
}

const List<_Ev> _events = [
  _Ev(1, 1, 'new_year', 0),
  _Ev(1, 9, 'tasua', 1),
  _Ev(1, 10, 'ashura', 1),
  _Ev(9, 1, 'ramadan', 0),
  _Ev(9, 21, 'qadr', 2),
  _Ev(9, 23, 'qadr', 2),
  _Ev(9, 25, 'qadr', 2),
  _Ev(9, 27, 'qadr', 2),
  _Ev(9, 29, 'qadr', 2),
  _Ev(10, 1, 'eid_fitr', 0),
  _Ev(10, 2, 'shawwal6', 1),
  _Ev(12, 1, 'dhul10', 1),
  _Ev(12, 9, 'arafah', 1),
  _Ev(12, 10, 'eid_adha', 0),
  _Ev(12, 11, 'tashreeq', 0),
  _Ev(12, 12, 'tashreeq', 0),
  _Ev(12, 13, 'tashreeq', 0),
];

const Map<String, Map<String, String>> _evNames = {
  'ar': {
    'new_year': 'رأس السنة الهجرية',
    'tasua': 'تاسوعاء (صيام مستحب)',
    'ashura': 'عاشوراء (صيام مستحب)',
    'ramadan': 'أول أيام رمضان المبارك',
    'qadr': 'ليلة {n} من رمضان (من ليالي الوتر في العشر الأواخر)',
    'eid_fitr': 'عيد الفطر المبارك',
    'shawwal6': 'بداية صيام ست من شوال (مستحب)',
    'dhul10': 'بداية العشر الأوائل من ذي الحجة',
    'arafah': 'يوم عرفة (صيام مستحب لغير الحاج)',
    'eid_adha': 'عيد الأضحى المبارك',
    'tashreeq': 'من أيام التشريق',
    'white': 'من الأيام البيض (صيام مستحب)',
  },
  'en': {
    'new_year': 'Islamic New Year',
    'tasua': 'Tasu\'a (recommended fast)',
    'ashura': 'Ashura (recommended fast)',
    'ramadan': 'First day of Ramadan',
    'qadr': 'Night {n} of Ramadan (odd night of the last ten)',
    'eid_fitr': 'Eid al-Fitr',
    'shawwal6': 'Six days of Shawwal begin (recommended fast)',
    'dhul10': 'First ten days of Dhu al-Hijjah begin',
    'arafah': 'Day of Arafah (recommended fast for non-pilgrims)',
    'eid_adha': 'Eid al-Adha',
    'tashreeq': 'Days of Tashreeq',
    'white': 'White day (recommended fast)',
  },
  'fr': {
    'new_year': 'Nouvel an hégirien',
    'tasua': 'Tasu\'a (jeûne recommandé)',
    'ashura': 'Achoura (jeûne recommandé)',
    'ramadan': 'Premier jour du Ramadan',
    'qadr': 'Nuit {n} du Ramadan (nuit impaire des dix dernières)',
    'eid_fitr': 'Aïd al-Fitr',
    'shawwal6': 'Début des six jours de Chawwal (jeûne recommandé)',
    'dhul10': 'Début des dix premiers jours de Dhou al-hijja',
    'arafah': 'Jour d\'Arafat (jeûne recommandé hors pèlerins)',
    'eid_adha': 'Aïd al-Adha',
    'tashreeq': 'Jours de Tachriq',
    'white': 'Jour blanc (jeûne recommandé)',
  },
  'hi': {
    'new_year': 'इस्लामी नववर्ष',
    'tasua': 'तासूआ (नफ़्ल रोज़ा)',
    'ashura': 'आशूरा (नफ़्ल रोज़ा)',
    'ramadan': 'रमज़ान का पहला दिन',
    'qadr': 'रमज़ान की रात {n} (आख़िरी दस की ताक़ रात)',
    'eid_fitr': 'ईद-उल-फ़ित्र',
    'shawwal6': 'शव्वाल के छह रोज़े शुरू (नफ़्ल)',
    'dhul10': 'ज़ुल हिज्जा के पहले दस दिन शुरू',
    'arafah': 'अरफ़ा का दिन (ग़ैर-हाजी के लिए नफ़्ल रोज़ा)',
    'eid_adha': 'ईद-उल-अज़हा',
    'tashreeq': 'अय्याम-ए-तशरीक़',
    'white': 'अय्याम-ए-बीज़ (नफ़्ल रोज़ा)',
  },
};

const Map<String, Map<String, String>> _t = {
  'ar': {
    'title': 'التقويم الهجري',
    'next_event': 'المناسبة القادمة',
    'in_days': 'بعد {n} يوم',
    'tomorrow': 'غداً',
    'today': 'اليوم',
    'month_events': 'مناسبات الشهر',
    'no_events': 'لا مناسبات مسجّلة في هذا الشهر',
    'converter': 'محوّل التاريخ',
    'g2h': 'ميلادي ← هجري',
    'h2g': 'هجري ← ميلادي',
    'pick_date': 'اختر تاريخاً ميلادياً',
    'night_note': 'تبدأ ليلة هذا اليوم عند غروب شمس اليوم الذي قبله.',
    'pick_month': 'اختر الشهر',
    'ah': 'هـ',
    'out_of_range': 'خارج المدى المدعوم (1440 - 1480 هـ)',
  },
  'en': {
    'title': 'Hijri Calendar',
    'next_event': 'Next occasion',
    'in_days': 'in {n} days',
    'tomorrow': 'tomorrow',
    'today': 'today',
    'month_events': 'This month\'s occasions',
    'no_events': 'No occasions recorded this month',
    'converter': 'Date converter',
    'g2h': 'Gregorian → Hijri',
    'h2g': 'Hijri → Gregorian',
    'pick_date': 'Pick a Gregorian date',
    'night_note': 'The night of this day begins at sunset of the previous day.',
    'pick_month': 'Choose month',
    'ah': 'AH',
    'out_of_range': 'Outside the supported range (1440 - 1480 AH)',
  },
  'fr': {
    'title': 'Calendrier hégirien',
    'next_event': 'Prochaine occasion',
    'in_days': 'dans {n} jours',
    'tomorrow': 'demain',
    'today': 'aujourd\'hui',
    'month_events': 'Occasions du mois',
    'no_events': 'Aucune occasion enregistrée ce mois-ci',
    'converter': 'Convertisseur de dates',
    'g2h': 'Grégorien → Hégirien',
    'h2g': 'Hégirien → Grégorien',
    'pick_date': 'Choisir une date grégorienne',
    'night_note': 'La nuit de ce jour commence au coucher du soleil de la veille.',
    'pick_month': 'Choisir le mois',
    'ah': 'H',
    'out_of_range': 'Hors de la plage prise en charge (1440 - 1480 H)',
  },
  'hi': {
    'title': 'हिजरी कैलेंडर',
    'next_event': 'अगला अवसर',
    'in_days': '{n} दिन में',
    'tomorrow': 'कल',
    'today': 'आज',
    'month_events': 'इस माह के अवसर',
    'no_events': 'इस माह कोई अवसर दर्ज नहीं',
    'converter': 'तारीख़ कन्वर्टर',
    'g2h': 'ग्रेगोरियन → हिजरी',
    'h2g': 'हिजरी → ग्रेगोरियन',
    'pick_date': 'ग्रेगोरियन तारीख़ चुनें',
    'night_note': 'इस दिन की रात पिछले दिन के सूर्यास्त से शुरू होती है।',
    'pick_month': 'माह चुनें',
    'ah': 'हि.',
    'out_of_range': 'समर्थित सीमा (1440 - 1480 हि.) से बाहर',
  },
};

const Color _greenDot = Color(0xFF2E9E57);
const Color _purpleDot = Color(0xFF8E6BD8);

Color _typeColor(int type, AppPalette p) {
  switch (type) {
    case 1:
      return _greenDot;
    case 2:
      return _purpleDot;
    default:
      return p.gold;
  }
}

/// مناسبات يوم هجري معيّن (الثابتة + الأيام البيض).
List<_Ev> _eventsFor(int month, int day) {
  final List<_Ev> out = _events.where((e) => e.month == month && e.day == day).toList();
  if (day >= 13 && day <= 15 && month != 9 && month != 12) {
    out.add(_Ev(month, day, 'white', 1));
  }
  return out;
}

class _NextEvent {
  final String name;
  final int days;
  const _NextEvent(this.name, this.days);
}

class HijriCalendarScreen extends StatefulWidget {
  const HijriCalendarScreen({super.key});

  @override
  State<HijriCalendarScreen> createState() => _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends State<HijriCalendarScreen> {
  static const double _cellH = 58;
  static const int _pagesCount = (HijriUq.lastYear - HijriUq.firstYear + 1) * 12;

  String _theme = 'classic';
  String _lang = 'ar';
  late final DateTime _today;
  HijriDate? _todayHijri;
  late PageController _pageController;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    final DateTime n = DateTime.now();
    _today = DateTime(n.year, n.month, n.day);
    _todayHijri = HijriUq.fromGregorian(_today);
    final HijriDate? h = _todayHijri;
    _page = h == null ? 0 : (h.year - HijriUq.firstYear) * 12 + (h.month - 1);
    _pageController = PageController(initialPage: _page);
    _loadPrefs();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _theme = prefs.getString('app_theme') ?? 'classic';
      _lang = prefs.getString('selected_language') ?? 'ar';
    });
  }

  Map<String, String> get _tr => _t[_lang] ?? _t['ar']!;
  Map<String, String> get _ev => _evNames[_lang] ?? _evNames['ar']!;

  String _eventName(_Ev e) => _ev[e.key]!.replaceAll('{n}', HijriUq.digits(e.day, _lang));

  int get _startWeekday => _lang == 'ar' ? DateTime.saturday : DateTime.sunday;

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

  String _hijriText(HijriDate h) =>
      '${HijriUq.digits(h.day, _lang)} ${HijriUq.monthName(h.month, _lang)} ${HijriUq.digits(h.year, _lang)} ${_tr['ah']}';

  _NextEvent? _findNextEvent() {
    for (int i = 0; i <= 420; i++) {
      final DateTime d = DateTime(_today.year, _today.month, _today.day + i);
      final HijriDate? h = HijriUq.fromGregorian(d);
      if (h == null) return null;
      for (final _Ev e in _eventsFor(h.month, h.day)) {
        final bool important = e.type == 0 || e.key == 'ashura' || e.key == 'arafah';
        if (important) return _NextEvent(_eventName(e), i);
      }
    }
    return null;
  }

  String _daysText(int days) {
    final Map<String, String> t = _tr;
    if (days == 0) return t['today']!;
    if (days == 1) return t['tomorrow']!;
    return t['in_days']!.replaceAll('{n}', HijriUq.digits(days, _lang));
  }

  // ---------------------------------------------------------------------------
  // بطاقة اليوم
  // ---------------------------------------------------------------------------
  Widget _buildHero(AppPalette p) {
    final HijriDate? h = _todayHijri;
    if (h == null) return const SizedBox.shrink();
    final Map<String, String> t = _tr;
    final _NextEvent? next = _findNextEvent();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: _heroColors(), begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.gold.withValues(alpha: 0.75), width: 1.4),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), offset: const Offset(0, 5), blurRadius: 12)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: appGoldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
                      ),
                    ),
                    Container(margin: const EdgeInsets.all(4), decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF1E1410))),
                    Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 68, height: 1.0, color: const Color(0xFFFFE082).withValues(alpha: 0.14))),
                    Text(
                      HijriUq.digits(h.day, _lang),
                      style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 32, fontWeight: FontWeight.bold, height: 1.0, color: Color(0xFFFFE082)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${HijriUq.monthName(h.month, _lang)} ${HijriUq.digits(h.year, _lang)} ${t['ah']}',
                      style: const TextStyle(fontFamily: 'Zakhrfa', fontSize: 25, color: Color(0xFFFFE082), height: 1.2),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${HijriUq.weekdayName(_today, _lang)}  ·  ${HijriUq.gregorianText(_today, _lang)}',
                      style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (next != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFFE082).withValues(alpha: 0.4), width: 1.0),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_rounded, color: Color(0xFFFFE082), size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t['next_event']!, style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 10.5, color: Colors.white60)),
                        Text(
                          next.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _daysText(next.days),
                    style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFFFFE082)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // التنقل بين الأشهر
  // ---------------------------------------------------------------------------
  Widget _navButton(AppPalette p, IconData icon, VoidCallback? onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Ink(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [p.tileA, p.tileB]),
            border: Border.all(color: p.gold.withValues(alpha: onTap == null ? 0.25 : 0.6), width: 1.2),
          ),
          child: Icon(icon, size: 17, color: p.gold.withValues(alpha: onTap == null ? 0.4 : 1.0)),
        ),
      ),
    );
  }

  Widget _buildMonthBar(AppPalette p) {
    final int year = HijriUq.firstYear + _page ~/ 12;
    final int month = _page % 12 + 1;
    final DateTime g1 = HijriUq.toGregorian(year, month, 1);
    final DateTime gEnd = HijriUq.toGregorian(year, month, HijriUq.daysInMonth(year, month));
    final List<String> gm = HijriUq.gregorianMonthNames[_lang] ?? HijriUq.gregorianMonthNames['ar']!;
    final String gRange = g1.month == gEnd.month && g1.year == gEnd.year
        ? '${gm[g1.month - 1]} ${HijriUq.digits(g1.year, _lang)}'
        : '${gm[g1.month - 1]} - ${gm[gEnd.month - 1]} ${HijriUq.digits(gEnd.year, _lang)}';

    return Row(
      children: [
        _navButton(p, Icons.arrow_back_ios_new_rounded, _page > 0 ? () => _goToPage(_page - 1) : null),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showMonthPicker,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        '${HijriUq.monthName(month, _lang)} ${HijriUq.digits(year, _lang)} ${_tr['ah']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 18, fontWeight: FontWeight.bold, color: p.text),
                      ),
                    ),
                    Icon(Icons.arrow_drop_down_rounded, color: p.gold, size: 26),
                  ],
                ),
                Text(gRange, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted)),
              ],
            ),
          ),
        ),
        _navButton(p, Icons.arrow_forward_ios_rounded, _page < _pagesCount - 1 ? () => _goToPage(_page + 1) : null),
      ],
    );
  }

  void _goToPage(int page) {
    _pageController.animateToPage(page, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  Widget _buildWeekHeader(AppPalette p) {
    final List<String> names = HijriUq.weekdayShort[_lang] ?? HijriUq.weekdayShort['ar']!;
    return Row(
      children: [
        for (int i = 0; i < 7; i++)
          Expanded(
            child: Center(
              child: Builder(builder: (context) {
                final int wd = ((_startWeekday - 1 + i) % 7) + 1;
                return Text(
                  names[wd - 1],
                  style: TextStyle(
                    fontFamily: 'KSARegularBold',
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: wd == DateTime.friday ? p.gold : p.muted,
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // شبكة الشهر
  // ---------------------------------------------------------------------------
  Widget _buildMonthPage(AppPalette p, int pageIndex) {
    final int year = HijriUq.firstYear + pageIndex ~/ 12;
    final int month = pageIndex % 12 + 1;
    final int dim = HijriUq.daysInMonth(year, month);
    final DateTime first = HijriUq.toGregorian(year, month, 1);
    final int lead = (first.weekday - _startWeekday + 7) % 7;
    final int rows = ((lead + dim) / 7).ceil();

    return Column(
      children: [
        for (int r = 0; r < rows; r++)
          Row(
            children: [
              for (int c = 0; c < 7; c++)
                Expanded(
                  child: Builder(builder: (context) {
                    final int day = r * 7 + c - lead + 1;
                    if (day < 1 || day > dim) return const SizedBox(height: _cellH);
                    final DateTime g = DateTime(first.year, first.month, first.day + day - 1);
                    return _dayCell(p, year, month, day, g);
                  }),
                ),
            ],
          ),
      ],
    );
  }

  Widget _dayCell(AppPalette p, int year, int month, int day, DateTime g) {
    final bool isToday = g.year == _today.year && g.month == _today.month && g.day == _today.day;
    final bool friday = g.weekday == DateTime.friday;
    final List<_Ev> evs = _eventsFor(month, day);
    final Set<int> types = evs.map((e) => e.type).toSet();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _showDaySheet(p, year, month, day, g),
      child: Container(
        height: _cellH,
        margin: const EdgeInsets.all(2),
        decoration: isToday
            ? BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: p.gold.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 3))],
              )
            : BoxDecoration(
                color: friday ? p.gold.withValues(alpha: 0.07) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              HijriUq.digits(day, _lang),
              style: TextStyle(
                fontFamily: 'KSARegularBold',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.1,
                color: isToday ? appOnGold : (friday ? p.gold : p.text),
              ),
            ),
            Text(
              '${g.day}',
              style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 10, color: isToday ? appOnGold.withValues(alpha: 0.7) : p.muted),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 6,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final int ty in types)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(shape: BoxShape.circle, color: isToday ? appOnGold : _typeColor(ty, p)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // نوافذ سفلية
  // ---------------------------------------------------------------------------
  Widget _sheetShell(AppPalette p, Widget child) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: p.gold.withValues(alpha: 0.7), width: 1.6)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(color: p.gold.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(4)),
                ),
              ),
              const SizedBox(height: 14),
              child,
            ],
          ),
        ),
      ),
    );
  }

  void _showDaySheet(AppPalette p, int year, int month, int day, DateTime g) {
    final Map<String, String> t = _tr;
    final List<_Ev> evs = _eventsFor(month, day);
    final bool hasNight = evs.any((e) => e.key == 'qadr');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Directionality(
        textDirection: _lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: _sheetShell(
          p,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  appMedallion(p, label: HijriUq.digits(day, _lang), size: 60, fontSize: 22),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${HijriUq.monthName(month, _lang)} ${HijriUq.digits(year, _lang)} ${t['ah']}',
                          style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 18, fontWeight: FontWeight.bold, color: p.text),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${HijriUq.weekdayName(g, _lang)}  ·  ${HijriUq.gregorianText(g, _lang)}',
                          style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(height: 1, color: p.gold.withValues(alpha: 0.28)),
              const SizedBox(height: 12),
              if (evs.isEmpty)
                Text(t['no_events']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, color: p.muted))
              else
                for (final _Ev e in evs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.only(top: 5, left: 4, right: 4),
                          decoration: BoxDecoration(shape: BoxShape.circle, color: _typeColor(e.type, p)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _eventName(e),
                            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: p.text, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
              if (hasNight)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: _purpleDot.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.nights_stay_rounded, color: _purpleDot, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(t['night_note']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12, color: p.muted, height: 1.6))),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMonthPicker() {
    final AppPalette p = prayerPalette(_theme);
    final Map<String, String> t = _tr;
    int year = HijriUq.firstYear + _page ~/ 12;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) => Directionality(
          textDirection: _lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: _sheetShell(
            p,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t['pick_month']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.text)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _navButton(p, Icons.arrow_back_ios_new_rounded, year > HijriUq.firstYear ? () => setSheet(() => year--) : null),
                    Text(
                      '${HijriUq.digits(year, _lang)} ${t['ah']}',
                      style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 20, fontWeight: FontWeight.bold, color: p.gold),
                    ),
                    _navButton(p, Icons.arrow_forward_ios_rounded, year < HijriUq.lastYear ? () => setSheet(() => year++) : null),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (int m = 1; m <= 12; m++)
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _goToPage((year - HijriUq.firstYear) * 12 + (m - 1));
                        },
                        child: Container(
                          width: 96,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: p.gold.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.gold.withValues(alpha: 0.4), width: 1.1),
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                HijriUq.monthName(m, _lang),
                                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, fontWeight: FontWeight.bold, color: p.text),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showConverter() {
    final AppPalette p = prayerPalette(_theme);
    final Map<String, String> t = _tr;
    final HijriDate base = _todayHijri ?? const HijriDate(1448, 1, 1);
    DateTime gDate = _today;
    int hy = base.year;
    int hm = base.month;
    int hd = base.day;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) {
          final HijriDate? conv = HijriUq.fromGregorian(gDate);
          final int dim = HijriUq.daysInMonth(hy, hm);
          if (hd > dim) hd = dim;
          final DateTime hg = HijriUq.toGregorian(hy, hm, hd);

          Widget dropdown<T>(T value, List<DropdownMenuItem<T>> items, ValueChanged<T?> onChanged) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: p.gold.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.gold.withValues(alpha: 0.4), width: 1.1),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<T>(
                    value: value,
                    isExpanded: true,
                    dropdownColor: p.tileA,
                    iconEnabledColor: p.gold,
                    style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, color: p.text),
                    items: items,
                    onChanged: onChanged,
                  ),
                ),
              ),
            );
          }

          Widget result(String text) {
            return Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.18), p.gold.withValues(alpha: 0.08)]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.1),
              ),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 15, fontWeight: FontWeight.bold, color: p.text, height: 1.5),
              ),
            );
          }

          return Directionality(
            textDirection: _lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            child: _sheetShell(
              p,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      appMedallion(p, icon: Icons.swap_horiz_rounded, size: 40),
                      const SizedBox(width: 12),
                      Text(t['converter']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.text)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(t['g2h']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, fontWeight: FontWeight.bold, color: p.gold)),
                  const SizedBox(height: 8),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: gDate,
                          firstDate: DateTime(2018, 11, 1),
                          lastDate: DateTime(2058, 1, 1),
                          helpText: t['pick_date'],
                          builder: (BuildContext ctx, Widget? child) {
                            final bool darkTheme = _theme == 'dark' || _theme == 'colorful';
                            final ColorScheme base = darkTheme
                                ? ColorScheme.dark(primary: p.gold, onPrimary: appOnGold, surface: p.tileA, onSurface: p.text)
                                : ColorScheme.light(primary: p.gold, onPrimary: appOnGold, surface: p.tileA, onSurface: p.text);
                            return Theme(data: Theme.of(ctx).copyWith(colorScheme: base), child: child!);
                          },
                        );
                        if (picked != null) setSheet(() => gDate = picked);
                      },
                      child: Ink(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                        decoration: BoxDecoration(
                          color: p.gold.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.gold.withValues(alpha: 0.4), width: 1.1),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_month_rounded, color: p.gold, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${HijriUq.weekdayName(gDate, _lang)}  ·  ${HijriUq.gregorianText(gDate, _lang)}',
                                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  result(conv == null ? t['out_of_range']! : _hijriText(conv)),
                  const SizedBox(height: 22),
                  Text(t['h2g']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, fontWeight: FontWeight.bold, color: p.gold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      dropdown<int>(
                        hd,
                        [for (int d = 1; d <= dim; d++) DropdownMenuItem(value: d, child: Text(HijriUq.digits(d, _lang)))],
                        (v) => setSheet(() => hd = v ?? hd),
                      ),
                      dropdown<int>(
                        hm,
                        [for (int m = 1; m <= 12; m++) DropdownMenuItem(value: m, child: Text(HijriUq.monthName(m, _lang), overflow: TextOverflow.ellipsis))],
                        (v) => setSheet(() => hm = v ?? hm),
                      ),
                      dropdown<int>(
                        hy,
                        [
                          for (int y = HijriUq.firstYear; y <= HijriUq.lastYear; y++)
                            DropdownMenuItem(value: y, child: Text(HijriUq.digits(y, _lang))),
                        ],
                        (v) => setSheet(() => hy = v ?? hy),
                      ),
                    ],
                  ),
                  result('${HijriUq.weekdayName(hg, _lang)}  ·  ${HijriUq.gregorianText(hg, _lang)}'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // مناسبات الشهر المعروض
  // ---------------------------------------------------------------------------
  Widget _buildMonthEvents(AppPalette p) {
    final Map<String, String> t = _tr;
    final int year = HijriUq.firstYear + _page ~/ 12;
    final int month = _page % 12 + 1;
    final int dim = HijriUq.daysInMonth(year, month);

    final List<Widget> rows = [];
    for (int d = 1; d <= dim; d++) {
      for (final _Ev e in _eventsFor(month, d)) {
        final Color c = _typeColor(e.type, p);
        rows.add(
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: appCardDecoration(p, radius: 14).copyWith(
              border: Border.all(color: c.withValues(alpha: 0.65), width: 1.2),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: c.withValues(alpha: 0.18)),
                  child: Center(
                    child: Text(
                      HijriUq.digits(d, _lang),
                      style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: c),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _eventName(e),
                    style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, fontWeight: FontWeight.bold, color: p.text, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t['month_events']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 15, fontWeight: FontWeight.bold, color: p.text)),
        const SizedBox(height: 10),
        if (rows.isEmpty) Text(t['no_events']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, color: p.muted)) else ...rows,
      ],
    );
  }

  Widget _converterButton(AppPalette p) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _showConverter,
        child: Ink(
          height: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)]),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: p.gold.withValues(alpha: 0.35), offset: const Offset(0, 4), blurRadius: 10)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.swap_horiz_rounded, color: appOnGold, size: 24),
              const SizedBox(width: 8),
              Text(_tr['converter']!, style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, fontWeight: FontWeight.bold, color: appOnGold)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = prayerPalette(_theme);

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
                  appHeader(context, p, _tr['title']!),
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
                      children: [
                        _buildHero(p),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
                          decoration: appCardDecoration(p, radius: 22),
                          child: Column(
                            children: [
                              _buildMonthBar(p),
                              const SizedBox(height: 10),
                              _buildWeekHeader(p),
                              const SizedBox(height: 4),
                              SizedBox(
                                height: _cellH * 6 + 8,
                                child: PageView.builder(
                                  controller: _pageController,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: _pagesCount,
                                  onPageChanged: (i) => setState(() => _page = i),
                                  itemBuilder: (context, i) => Align(alignment: Alignment.topCenter, child: _buildMonthPage(p, i)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildMonthEvents(p),
                        const SizedBox(height: 16),
                        _converterButton(p),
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
