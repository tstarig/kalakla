import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_palette.dart';
import '../core/db_helper.dart';
import 'quran_audio.dart';

const Map<String, Map<String, String>> _tt = {
  'ar': {
    'title': 'التحفيظ',
    'surah': 'السورة',
    'from': 'من آية',
    'to': 'إلى آية',
    'ayahs': 'آية',
    'mode_full': 'كاملة',
    'mode_part': 'إخفاء كلمات',
    'mode_hide': 'إخفاء كل النص',
    'tap_hint': 'اضغط على الآية لإظهارها أو إخفائها',
    'play': 'استمع للنطاق',
    'stop': 'إيقاف',
    'mark': 'حفظت هذا النطاق',
    'unmark': 'إلغاء علامة الحفظ',
    'progress': 'تقدم الحفظ',
    'memorized': 'آية محفوظة',
    'in_surah': 'في هذه السورة',
    'of_quran': 'من القرآن',
    'repeat': 'التكرار',
    'prev_range': 'النطاق السابق',
    'next_range': 'النطاق التالي',
    'whole': 'السورة كاملة',
    'grow_hint': 'مدّ نهاية النطاق بسرعة',
    'double': 'ضِعف النطاق',
    'ok': 'تم',
    'cancel': 'إلغاء',
    'type_hint': 'اكتب رقم الآية (١ - {n})',
  },
  'en': {
    'title': 'Memorization',
    'surah': 'Surah',
    'from': 'From ayah',
    'to': 'To ayah',
    'ayahs': 'ayahs',
    'mode_full': 'Full',
    'mode_part': 'Hide words',
    'mode_hide': 'Hide all',
    'tap_hint': 'Tap an ayah to reveal or hide it',
    'play': 'Listen to range',
    'stop': 'Stop',
    'mark': 'I memorized this range',
    'unmark': 'Remove memorized mark',
    'progress': 'Memorization progress',
    'memorized': 'ayahs memorized',
    'in_surah': 'In this surah',
    'of_quran': 'of the Quran',
    'repeat': 'Repeat',
    'prev_range': 'Previous range',
    'next_range': 'Next range',
    'whole': 'Whole surah',
    'grow_hint': 'Extend the end of the range fast',
    'double': 'Double range',
    'ok': 'OK',
    'cancel': 'Cancel',
    'type_hint': 'Type the ayah number (1 - {n})',
  },
};

class TahfeezScreen extends StatefulWidget {
  const TahfeezScreen({super.key});

  @override
  State<TahfeezScreen> createState() => _TahfeezScreenState();
}

class _TahfeezScreenState extends State<TahfeezScreen> {
  String _theme = 'classic';
  String _lang = 'ar';
  bool _loading = true;

  final QuranAudioController _audio = QuranAudioController();
  final Map<int, List<Map<String, dynamic>>> _bySurah = {};
  List<Map<String, dynamic>> _surahs = [];

  int _surah = 1;
  int _from = 1;
  int _to = 7;
  int _mode = 0; // 0 كاملة، 1 إخفاء كلمات، 2 إخفاء الكل
  final Set<int> _revealed = {};
  Set<String> _done = {};

  // ضغطة مطوّلة على + / - تكرّر الخطوة بسرعة متزايدة
  Timer? _repeatTimer;
  int _repeatTicks = 0;
  bool _repeating = false;

  Map<String, String> get _t => _tt[_lang] ?? _tt['en']!;

  @override
  void initState() {
    super.initState();
    _audio.addListener(_onAudio);
    _load();
  }

  void _onAudio() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _repeatTimer?.cancel();
    _audio.removeListener(_onAudio);
    _audio.dispose();
    super.dispose();
  }

  String _d(int n) {
    final String s = n.toString();
    if (_lang != 'ar') return s;
    const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s.split('').map((String ch) => ar[int.parse(ch)]).join();
  }

  String _clean(String raw) =>
      raw.replaceAll(RegExp(r'[\d۰-۹()\[\]{}﴿﴾۝ڬڭچگژپـ\s]+$'), '').trim();

  int _count(int surah) => _bySurah[surah]?.length ?? 0;

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String theme = prefs.getString('app_theme') ?? 'classic';
    final String lang = prefs.getString('selected_language') ?? 'ar';
    final List<Map<String, dynamic>> surahs = await QuranDbHelper.getSurahs();
    final List<Map<String, dynamic>> ayahs = await QuranDbHelper.getAllAyahs();
    await _audio.load();

    _bySurah.clear();
    for (final Map<String, dynamic> a in ayahs) {
      final int s = (a['surah_num'] as num).toInt();
      _bySurah.putIfAbsent(s, () => []).add(a);
    }

    int surah = prefs.getInt('tahfeez_surah') ?? 1;
    if (surah < 1 || surah > 114 || _count(surah) == 0) surah = 1;
    final int count = _count(surah);
    int from = (prefs.getInt('tahfeez_from') ?? 1).clamp(1, math.max(1, count));
    int to = (prefs.getInt('tahfeez_to') ?? math.min(count, 7)).clamp(from, math.max(from, count));

    if (!mounted) return;
    setState(() {
      _theme = theme;
      _lang = lang;
      _surahs = surahs;
      _surah = surah;
      _from = from;
      _to = to;
      _done = (prefs.getStringList('tahfeez_done') ?? []).toSet();
      _loading = false;
    });
  }

  Future<void> _saveRange() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tahfeez_surah', _surah);
    await prefs.setInt('tahfeez_from', _from);
    await prefs.setInt('tahfeez_to', _to);
  }

  void _rangeChanged() {
    _revealed.clear();
    _audio.stop();
    _saveRange();
  }

  // يضبط النطاق مع إبقاء (من) <= (إلى): رفع (من) فوق (إلى) يسحب (إلى) معه، وخفض (إلى) تحت (من) يسحب (من) معه.
  // يعيد true إن تغيّر النطاق. الحفظ يتم بـ _rangeChanged() بعد انتهاء التعديل.
  bool _setRange(int from, int to, {bool fromChanged = true}) {
    final int count = _count(_surah);
    if (count < 1) return false;
    int f = math.max(1, math.min(from, count));
    int t = math.max(1, math.min(to, count));
    if (f > t) {
      if (fromChanged) {
        t = f;
      } else {
        f = t;
      }
    }
    if (f == _from && t == _to) return false;
    setState(() {
      _from = f;
      _to = t;
    });
    return true;
  }

  bool _nudge(bool isFrom, int delta) {
    return _setRange(isFrom ? _from + delta : _from, isFrom ? _to : _to + delta, fromChanged: isFrom);
  }

  void _startRepeat(bool Function() step) {
    _repeatTimer?.cancel();
    _repeating = true;
    _repeatTicks = 0;
    step();
    _repeatTimer = Timer.periodic(const Duration(milliseconds: 110), (Timer t) {
      _repeatTicks++;
      step();
      if (_repeatTicks > 12) step();
      if (_repeatTicks > 30) {
        step();
        step();
      }
    });
  }

  void _stopRepeat() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
    if (_repeating) {
      _repeating = false;
      _rangeChanged();
    }
  }

  Future<void> _typeValue(bool isFrom) async {
    final AppPalette p = AppPalette.of(_theme);
    final int count = _count(_surah);
    final int? v = await showDialog<int>(
      context: context,
      builder: (BuildContext ctx) => _NumberDialog(
        title: isFrom ? _t['from']! : _t['to']!,
        hint: _t['type_hint']!.replaceAll('{n}', _d(count)),
        initial: isFrom ? _from : _to,
        p: p,
        okLabel: _t['ok']!,
        cancelLabel: _t['cancel']!,
        rtl: _lang == 'ar',
      ),
    );
    if (v == null) return;
    if (_setRange(isFrom ? v : _from, isFrom ? _to : v, fromChanged: isFrom)) _rangeChanged();
  }

  List<Map<String, dynamic>> get _range {
    final List<Map<String, dynamic>> all = _bySurah[_surah] ?? [];
    return [
      for (final Map<String, dynamic> a in all)
        if ((a['ayah_num'] as num).toInt() >= _from && (a['ayah_num'] as num).toInt() <= _to) a,
    ];
  }

  bool get _rangeDone {
    final List<Map<String, dynamic>> r = _range;
    if (r.isEmpty) return false;
    return r.every((a) => _done.contains('$_surah:${(a['ayah_num'] as num).toInt()}'));
  }

  Future<void> _toggleMark() async {
    final bool remove = _rangeDone;
    setState(() {
      for (final Map<String, dynamic> a in _range) {
        final String k = '$_surah:${(a['ayah_num'] as num).toInt()}';
        if (remove) {
          _done.remove(k);
        } else {
          _done.add(k);
        }
      }
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('tahfeez_done', _done.toList());
  }

  int get _doneInSurah => _done.where((k) => k.startsWith('$_surah:')).length;

  Future<void> _pickSurah() async {
    final AppPalette p = AppPalette.of(_theme);
    final int? picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.tileA,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.7,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
          itemCount: _surahs.length,
          itemBuilder: (c, i) {
            final Map<String, dynamic> s = _surahs[i];
            final int n = (s['number'] as num).toInt();
            return ListTile(
              leading: appMedallion(p, label: _d(n), size: 40, fontSize: 13),
              title: Text('${s['name_ar']}', style: TextStyle(fontFamily: 'KSARegularBold', fontWeight: FontWeight.bold, color: p.text)),
              subtitle: Text('${_d(_count(n))} ${_t['ayahs']}', style: TextStyle(color: p.muted, fontSize: 12)),
              selected: n == _surah,
              selectedTileColor: p.gold.withValues(alpha: 0.12),
              onTap: () => Navigator.pop(ctx, n),
            );
          },
        ),
      ),
    );
    if (picked == null) return;
    final int count = _count(picked);
    setState(() {
      _surah = picked;
      _from = 1;
      _to = math.min(count, 10);
    });
    _rangeChanged();
  }

  String get _surahName {
    for (final Map<String, dynamic> s in _surahs) {
      if ((s['number'] as num).toInt() == _surah) return '${s['name_ar']}';
    }
    return '$_surah';
  }

  // ---------------------------------------------------------------------------
  // الواجهة
  // ---------------------------------------------------------------------------

  // عدّاد (من / إلى): ضغطة = آية، ضغطة مطوّلة = تكرار متسارع، والضغط على الرقم يفتح كتابة الرقم مباشرة
  Widget _stepper(AppPalette p, String label, int value, bool isFrom) {
    Widget btn(IconData icon, int delta) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (_nudge(isFrom, delta)) _rangeChanged();
      },
      onLongPressStart: (_) => _startRepeat(() => _nudge(isFrom, delta)),
      onLongPressEnd: (_) => _stopRepeat(),
      onLongPressCancel: _stopRepeat,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: p.gold, width: 1.3)),
        child: Icon(icon, size: 20, color: p.gold),
      ),
    );
    return Expanded(
      child: Column(
        children: [
          Text(label, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted)),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              btn(Icons.remove_rounded, -1),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _typeValue(isFrom),
                child: Container(
                  width: 56,
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.gold.withValues(alpha: 0.5), width: 1.2))),
                  child: Text(_d(value), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 18, fontWeight: FontWeight.bold, color: p.gold)),
                ),
              ),
              btn(Icons.add_rounded, 1),
            ],
          ),
        ],
      ),
    );
  }

  // شريط سحب لضبط النطاق كله بحركة واحدة
  Widget _rangeSlider(AppPalette p, int count) {
    if (count < 2) return const SizedBox.shrink();
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: p.gold,
        inactiveTrackColor: p.gold.withValues(alpha: 0.22),
        thumbColor: p.gold,
        overlayColor: p.gold.withValues(alpha: 0.16),
        valueIndicatorColor: p.gold,
        valueIndicatorTextStyle: TextStyle(color: appOnGold, fontWeight: FontWeight.bold),
      ),
      child: RangeSlider(
        values: RangeValues(_from.toDouble(), _to.toDouble()),
        min: 1,
        max: count.toDouble(),
        divisions: count - 1,
        labels: RangeLabels(_d(_from), _d(_to)),
        onChanged: (RangeValues v) {
          final int f = v.start.round();
          final int t = v.end.round();
          if (f != _from || t != _to) {
            setState(() {
              _from = f;
              _to = t;
            });
          }
        },
        onChangeEnd: (RangeValues v) => _rangeChanged(),
      ),
    );
  }

  Widget _shortcut(AppPalette p, String label, IconData icon, VoidCallback? onTap) {
    final bool on = onTap != null;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: on ? 1.0 : 0.35,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: p.gold.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.gold.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 14, color: p.gold),
                const SizedBox(width: 4),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, fontWeight: FontWeight.bold, color: p.text)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // السابق / السورة كاملة / التالي: انتقال سريع بنفس حجم النطاق الحالي
  Widget _rangeShortcuts(AppPalette p, int count) {
    final int size = _to - _from + 1;
    return Row(
      children: [
        _shortcut(
          p,
          _t['prev_range']!,
          Icons.arrow_back_ios_new_rounded,
          _from > 1
              ? () {
            final int nt = _from - 1;
            final int nf = math.max(1, nt - size + 1);
            if (_setRange(nf, nt, fromChanged: false)) _rangeChanged();
          }
              : null,
        ),
        _shortcut(
          p,
          _t['whole']!,
          Icons.select_all_rounded,
          (_from == 1 && _to == count)
              ? null
              : () {
            if (_setRange(1, count)) _rangeChanged();
          },
        ),
        _shortcut(
          p,
          _t['next_range']!,
          Icons.arrow_forward_ios_rounded,
          _to < count
              ? () {
            final int nf = _to + 1;
            final int nt = math.min(count, nf + size - 1);
            if (_setRange(nf, nt)) _rangeChanged();
          }
              : null,
        ),
      ],
    );
  }

  // تمديد النطاق بسرعة: (من) ثابتة و(إلى) تتقدم بخطوات أكبر، حتى نهاية السورة
  Widget _growShortcuts(AppPalette p, int count) {
    final int size = _to - _from + 1;
    final bool canGrow = _to < count;

    VoidCallback? grow(int add) => canGrow
        ? () {
      if (_setRange(_from, math.min(count, _to + add), fromChanged: false)) _rangeChanged();
    }
        : null;

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(_t['grow_hint']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: p.muted)),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _shortcut(p, '+${_d(3)}', Icons.add_rounded, grow(3)),
              _shortcut(p, '+${_d(5)}', Icons.add_rounded, grow(5)),
              _shortcut(p, '+${_d(10)}', Icons.add_rounded, grow(10)),
              _shortcut(p, _t['double']!, Icons.unfold_more_rounded, grow(size)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _modeChip(AppPalette p, String label, int m) {
    final bool sel = _mode == m;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _mode = m;
          _revealed.clear();
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            gradient: sel ? const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]) : null,
            color: sel ? null : p.gold.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.gold.withValues(alpha: sel ? 0.9 : 0.4)),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, fontWeight: FontWeight.bold, color: sel ? appOnGold : p.text)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _controls(AppPalette p) {
    final int count = _count(_surah);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: appCardDecoration(p, radius: 22),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _pickSurah,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: p.gold.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.gold.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.menu_book_rounded, color: p.gold, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('${_t['surah']}: $_surahName  (${_d(count)} ${_t['ayahs']})',
                        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14.5, fontWeight: FontWeight.bold, color: p.text)),
                  ),
                  Icon(Icons.unfold_more_rounded, color: p.gold),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _stepper(p, _t['from']!, _from, true),
              _stepper(p, _t['to']!, _to, false),
            ],
          ),
          const SizedBox(height: 4),
          _rangeSlider(p, count),
          _rangeShortcuts(p, count),
          _growShortcuts(p, count),
          const SizedBox(height: 12),
          Row(
            children: [
              _modeChip(p, _t['mode_full']!, 0),
              _modeChip(p, _t['mode_part']!, 1),
              _modeChip(p, _t['mode_hide']!, 2),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stats(AppPalette p) {
    final double pct = (_done.length / 6236).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: appCardDecoration(p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(_t['progress']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: p.text)),
              const Spacer(),
              Text('${_d(_done.length)} ${_t['memorized']}', style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, fontWeight: FontWeight.bold, color: p.gold)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(height: 9, color: p.gold.withValues(alpha: 0.18)),
                FractionallySizedBox(
                  widthFactor: pct,
                  child: Container(height: 9, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${_t['in_surah']}: ${_d(_doneInSurah)} / ${_d(_count(_surah))}   •   ${_d((pct * 100).round())}% ${_t['of_quran']}',
            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted),
          ),
        ],
      ),
    );
  }

  Widget _ayahCard(AppPalette p, Map<String, dynamic> a) {
    final int n = (a['ayah_num'] as num).toInt();
    final bool playing = _audio.isCurrent(a['surah_num'], a['ayah_num']);
    final bool done = _done.contains('$_surah:$n');
    final bool show = _mode == 0 || _revealed.contains(n);
    final String text = _clean((a['text'] ?? '').toString());

    final TextStyle base = TextStyle(fontFamily: 'HafsUthmanic', fontSize: 24, height: 2.2, color: p.text);
    final List<InlineSpan> spans;
    if (show) {
      spans = [TextSpan(text: text, style: base)];
    } else {
      final List<String> words = text.split(' ').where((w) => w.isNotEmpty).toList();
      spans = [];
      for (int i = 0; i < words.length; i++) {
        final bool hide = _mode == 2 || (i + n) % 2 == 1;
        if (hide) {
          final int len = math.max(3, (words[i].length * 0.8).round());
          spans.add(TextSpan(text: '${'ـ' * len} ', style: base.copyWith(color: p.muted.withValues(alpha: 0.7))));
        } else {
          spans.add(TextSpan(text: '${words[i]} ', style: base));
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _mode == 0
            ? null
            : () => setState(() {
          if (!_revealed.add(n)) _revealed.remove(n);
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: appCardDecoration(p, radius: 18).copyWith(
            color: playing ? quranHighlightFor(_theme) : null,
            gradient: playing ? null : LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            border: Border.all(color: p.gold.withValues(alpha: playing ? 0.95 : 0.45), width: playing ? 2 : 1.2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  appMedallion(p, label: _d(n), size: 38, fontSize: 12),
                  if (done) ...[
                    const SizedBox(height: 6),
                    const Icon(Icons.check_circle_rounded, color: Color(0xFF2E9E57), size: 18),
                  ],
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RichText(
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  text: TextSpan(children: spans),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(AppPalette p) {
    final bool active = _audio.active;
    return Container(
      padding: EdgeInsets.fromLTRB(14, 10, 14, 10 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: p.tileA.withValues(alpha: 0.97),
        border: Border(top: BorderSide(color: p.gold.withValues(alpha: 0.6), width: 1.4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    if (active) {
                      _audio.stop();
                    } else {
                      final List<Map<String, dynamic>> r = _range;
                      if (r.isNotEmpty) _audio.start(r, 0);
                    }
                  },
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(active ? Icons.stop_rounded : Icons.play_arrow_rounded, color: appOnGold),
                        const SizedBox(width: 6),
                        Text(active ? _t['stop']! : _t['play']!, style: const TextStyle(fontFamily: 'KSARegularBold', fontWeight: FontWeight.bold, color: appOnGold)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  await showQuranAudioSettings(context, audio: _audio, theme: _theme, cardColor: p.tileA, shadowColor: p.text);
                  if (mounted) setState(() {});
                },
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: p.gold, width: 1.4)),
                  child: Row(
                    children: [
                      Icon(Icons.repeat_rounded, color: p.gold, size: 20),
                      const SizedBox(width: 6),
                      Text('${_audio.repeat}x', style: TextStyle(fontFamily: 'KSARegularBold', fontWeight: FontWeight.bold, color: p.text)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _toggleMark,
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: const Color(0xFF2E9E57).withValues(alpha: 0.14),
                border: Border.all(color: const Color(0xFF2E9E57).withValues(alpha: 0.7)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_rangeDone ? Icons.undo_rounded : Icons.check_circle_rounded, color: const Color(0xFF2E9E57), size: 20),
                  const SizedBox(width: 8),
                  Text(_rangeDone ? _t['unmark']! : _t['mark']!, style: const TextStyle(fontFamily: 'KSARegularBold', fontWeight: FontWeight.bold, color: Color(0xFF2E9E57))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(_theme);
    final List<Map<String, dynamic>> range = _loading ? [] : _range;

    return Directionality(
      textDirection: _lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        body: Stack(
          children: [
            Positioned.fill(child: appBackground(p)),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  appHeader(context, p, _t['title']!),
                  Expanded(
                    child: _loading
                        ? Center(child: CircularProgressIndicator(color: p.gold))
                        : ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                      children: [
                        _stats(p),
                        const SizedBox(height: 12),
                        _controls(p),
                        const SizedBox(height: 10),
                        if (_mode != 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(_t['tap_hint']!, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12, color: p.muted)),
                          ),
                        for (final Map<String, dynamic> a in range) _ayahCard(p, a),
                      ],
                    ),
                  ),
                  if (!_loading) _bottomBar(p),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// نافذة كتابة رقم الآية مباشرة (تقبل الأرقام العربية والإنجليزية)
class _NumberDialog extends StatefulWidget {
  const _NumberDialog({
    required this.title,
    required this.hint,
    required this.initial,
    required this.p,
    required this.okLabel,
    required this.cancelLabel,
    required this.rtl,
  });

  final String title;
  final String hint;
  final int initial;
  final AppPalette p;
  final String okLabel;
  final String cancelLabel;
  final bool rtl;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final TextEditingController _c = TextEditingController(text: '${widget.initial}');

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  int? _parse(String text) {
    const String arabic = '٠١٢٣٤٥٦٧٨٩';
    final StringBuffer b = StringBuffer();
    for (final int rune in text.runes) {
      final String ch = String.fromCharCode(rune);
      final int i = arabic.indexOf(ch);
      b.write(i >= 0 ? '$i' : ch);
    }
    return int.tryParse(b.toString());
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = widget.p;
    return Directionality(
      textDirection: widget.rtl ? TextDirection.rtl : TextDirection.ltr,
      child: AlertDialog(
        backgroundColor: p.tileA,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: p.gold.withValues(alpha: 0.6))),
        title: Text(widget.title, style: TextStyle(fontFamily: 'KSARegularBold', fontWeight: FontWeight.bold, color: p.text)),
        content: TextField(
          controller: _c,
          autofocus: true,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]'))],
          style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 24, fontWeight: FontWeight.bold, color: p.gold),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(fontSize: 12, color: p.muted),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: p.gold.withValues(alpha: 0.5))),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: p.gold)),
          ),
          onSubmitted: (String text) => Navigator.pop(context, _parse(text)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.cancelLabel, style: TextStyle(fontFamily: 'KSARegularBold', color: p.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _parse(_c.text)),
            child: Text(widget.okLabel, style: TextStyle(fontFamily: 'KSARegularBold', fontWeight: FontWeight.bold, color: p.gold)),
          ),
        ],
      ),
    );
  }
}