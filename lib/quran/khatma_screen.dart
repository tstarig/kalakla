import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_palette.dart';
import 'quran_screen.dart';

const int _kTotalPages = 604;

const Map<String, Map<String, String>> _kt = {
  'ar': {
    'title': 'ختمة القرآن',
    'choose': 'اختر مدة الختمة',
    'days': 'يوماً',
    'custom': 'عدد أيام مخصص',
    'custom_hint': 'من ١ إلى ٣٦٥',
    'start': 'ابدأ الختمة',
    'cancel': 'إلغاء',
    'today_wird': 'وِرد اليوم',
    'pages': 'صفحة',
    'from': 'من صفحة',
    'to': 'إلى صفحة',
    'juz': 'الجزء',
    'open': 'افتح الورد',
    'done': 'تم',
    'done_today': 'أتممت وِرد اليوم، تقبّل الله',
    'day_of': 'اليوم {d} من {n}',
    'progress': 'التقدم',
    'left': 'المتبقي {n} يوماً',
    'behind': 'تأخرت قليلاً عن الخطة، فأُعيد توزيع الباقي على الأيام المتبقية.',
    'finished_title': 'ما شاء الله، ختمت القرآن!',
    'finished_sub': 'تقبّل الله منك وبارك فيك. ابدأ ختمة جديدة متى شئت.',
    'new': 'بدء ختمة جديدة',
    'confirm_new': 'سيُحذف تقدم الختمة الحالية. هل تريد المتابعة؟',
    'yes': 'نعم',
    'no': 'لا',
    'last_day': 'اليوم الأخير في الخطة',
    'intro': 'قسّم القرآن على أيام تناسبك، وتابع ورد كل يوم.',
  },
  'en': {
    'title': 'Quran Khatma',
    'choose': 'Choose the plan length',
    'days': 'days',
    'custom': 'Custom number of days',
    'custom_hint': '1 to 365',
    'start': 'Start Khatma',
    'cancel': 'Cancel',
    'today_wird': "Today's portion",
    'pages': 'pages',
    'from': 'From page',
    'to': 'to page',
    'juz': 'Juz',
    'open': 'Open portion',
    'done': 'Done',
    'done_today': "You completed today's portion",
    'day_of': 'Day {d} of {n}',
    'progress': 'Progress',
    'left': '{n} days left',
    'behind': 'You are a little behind, so the rest was redistributed over the remaining days.',
    'finished_title': 'You completed the Quran!',
    'finished_sub': 'May Allah accept it from you. Start a new khatma anytime.',
    'new': 'Start a new khatma',
    'confirm_new': 'The current khatma progress will be deleted. Continue?',
    'yes': 'Yes',
    'no': 'No',
    'last_day': 'Last day of the plan',
    'intro': 'Split the Quran over days that suit you, and follow each day\'s portion.',
  },
  'fr': {
    'title': 'Khatma du Coran',
    'choose': 'Choisissez la durée',
    'days': 'jours',
    'custom': 'Nombre de jours personnalisé',
    'custom_hint': '1 à 365',
    'start': 'Commencer la Khatma',
    'cancel': 'Annuler',
    'today_wird': 'Lecture du jour',
    'pages': 'pages',
    'from': 'De la page',
    'to': 'à la page',
    'juz': 'Juz',
    'open': 'Ouvrir la lecture',
    'done': 'Terminé',
    'done_today': 'Vous avez terminé la lecture du jour',
    'day_of': 'Jour {d} sur {n}',
    'progress': 'Progression',
    'left': '{n} jours restants',
    'behind': 'Vous avez un peu de retard : le reste a été réparti sur les jours restants.',
    'finished_title': 'Vous avez terminé le Coran !',
    'finished_sub': 'Qu\'Allah l\'accepte de vous. Commencez une nouvelle khatma quand vous voulez.',
    'new': 'Nouvelle khatma',
    'confirm_new': 'La progression actuelle sera supprimée. Continuer ?',
    'yes': 'Oui',
    'no': 'Non',
    'last_day': 'Dernier jour du plan',
    'intro': 'Répartissez le Coran sur les jours qui vous conviennent.',
  },
  'hi': {
    'title': 'क़ुरआन ख़त्म',
    'choose': 'अवधि चुनें',
    'days': 'दिन',
    'custom': 'अपने दिनों की संख्या',
    'custom_hint': '1 से 365',
    'start': 'ख़त्म शुरू करें',
    'cancel': 'रद्द करें',
    'today_wird': 'आज का हिस्सा',
    'pages': 'पृष्ठ',
    'from': 'पृष्ठ',
    'to': 'से पृष्ठ',
    'juz': 'पारा',
    'open': 'हिस्सा खोलें',
    'done': 'पूरा',
    'done_today': 'आपने आज का हिस्सा पूरा किया',
    'day_of': 'दिन {d} / {n}',
    'progress': 'प्रगति',
    'left': '{n} दिन शेष',
    'behind': 'आप थोड़ा पीछे हैं, इसलिए बाकी को शेष दिनों में बाँट दिया गया।',
    'finished_title': 'आपने क़ुरआन पूरा किया!',
    'finished_sub': 'अल्लाह कबूल करे। जब चाहें नया ख़त्म शुरू करें।',
    'new': 'नया ख़त्म शुरू करें',
    'confirm_new': 'मौजूदा प्रगति हट जाएगी। जारी रखें?',
    'yes': 'हाँ',
    'no': 'नहीं',
    'last_day': 'योजना का अंतिम दिन',
    'intro': 'अपने अनुसार दिनों में क़ुरआन बाँटें।',
  },
};

class KhatmaScreen extends StatefulWidget {
  const KhatmaScreen({super.key});

  @override
  State<KhatmaScreen> createState() => _KhatmaScreenState();
}

class _KhatmaScreenState extends State<KhatmaScreen> with WidgetsBindingObserver {
  String _theme = 'classic';
  String _lang = 'ar';
  bool _loading = true;

  // الخطة المحفوظة
  int _planDays = 0; // 0 = لا توجد خطة
  DateTime? _startDate;
  int _donePages = 0; // عدد الصفحات المنجزة (آخر صفحة قرأها ضمن الخطة)
  int _manualDoneDay = -1; // رقم اليوم الذي ضُغط عليه «تم» (بالنسبة لبداية الخطة)

  Map<String, String> get _t => _kt[_lang] ?? _kt['ar']!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  String _d(int n) {
    final String s = n.toString();
    if (_lang != 'ar') return s;
    const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s.split('').map((String ch) => ar[int.parse(ch)]).join();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String theme = prefs.getString('app_theme') ?? 'classic';
    final String lang = prefs.getString('selected_language') ?? 'ar';
    final int days = prefs.getInt('khatma_days') ?? 0;
    final String? startStr = prefs.getString('khatma_start');
    final int startPage = prefs.getInt('khatma_start_page') ?? 1;
    final int lastPage = prefs.getInt('last_quran_page') ?? startPage;
    final int manual = prefs.getInt('khatma_manual_day') ?? -1;

    int done = 0;
    if (days > 0 && startStr != null) {
      // الصفحات المنجزة: ما قُرئ منذ بداية الخطة (وأقصى ما بلغه)
      final int maxRead = prefs.getInt('khatma_max_page') ?? startPage;
      final int reached = math.max(maxRead, lastPage);
      if (reached != maxRead) await prefs.setInt('khatma_max_page', reached);
      done = (reached - startPage + 1).clamp(0, _kTotalPages);
    }

    if (!mounted) return;
    setState(() {
      _theme = theme;
      _lang = lang;
      _planDays = days;
      _startDate = startStr == null ? null : DateTime.tryParse(startStr);
      _donePages = done;
      _manualDoneDay = manual;
      _loading = false;
    });
  }

  Future<void> _startPlan(int days) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int lastPage = prefs.getInt('last_quran_page') ?? 1;
    final DateTime now = DateTime.now();
    await prefs.setInt('khatma_days', days);
    await prefs.setString('khatma_start', DateTime(now.year, now.month, now.day).toIso8601String());
    // تبدأ الختمة من الصفحة الأولى دائماً
    await prefs.setInt('khatma_start_page', 1);
    await prefs.setInt('khatma_max_page', math.min(lastPage, 1));
    await prefs.setInt('khatma_manual_day', -1);
    await _load();
  }

  Future<void> _resetPlan() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('khatma_days');
    await prefs.remove('khatma_start');
    await prefs.remove('khatma_start_page');
    await prefs.remove('khatma_max_page');
    await prefs.remove('khatma_manual_day');
    await _load();
  }

  int get _dayIndex {
    final DateTime? s = _startDate;
    if (s == null) return 1;
    final DateTime today = DateTime.now();
    final int diff = DateTime(today.year, today.month, today.day).difference(s).inDays;
    return (diff + 1).clamp(1, 100000);
  }

  int _juzOf(int page) {
    const List<int> juzPages = [
      1, 22, 42, 62, 82, 102, 122, 142, 162, 182,
      202, 222, 242, 262, 282, 302, 322, 342, 362, 382,
      402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
    ];
    for (int i = juzPages.length - 1; i >= 0; i--) {
      if (page >= juzPages[i]) return i + 1;
    }
    return 1;
  }

  // وِرد اليوم: من أول صفحة لم تُقرأ، بعدد صفحات يُحسب من الباقي على الأيام المتبقية
  ({int from, int to, int count, bool behind, int daysLeft, bool finished, bool doneToday}) _todayPortion() {
    final int day = _dayIndex;
    final int daysLeft = math.max(1, _planDays - day + 1);
    final int remaining = _kTotalPages - _donePages;
    if (remaining <= 0) {
      return (from: _kTotalPages, to: _kTotalPages, count: 0, behind: false, daysLeft: 0, finished: true, doneToday: true);
    }
    final int perDay = (remaining / daysLeft).ceil();

    // ما كان يجب إنجازه حتى نهاية أمس حسب الخطة الأصلية
    final int expectedBefore = (((day - 1) * _kTotalPages) / _planDays).ceil().clamp(0, _kTotalPages);
    final bool behind = day > 1 && _donePages < expectedBefore - 1 && day <= _planDays;

    // هل أتمّ حصة اليوم؟ نقارن بما يجب بلوغه بنهاية اليوم
    final int expectedAfter = ((day * _kTotalPages) / _planDays).ceil().clamp(0, _kTotalPages);
    final bool reachedToday = _donePages >= expectedAfter || _manualDoneDay == day;

    final int from = (_donePages + 1).clamp(1, _kTotalPages);
    final int to = math.min(_kTotalPages, from + perDay - 1);
    return (from: from, to: to, count: to - from + 1, behind: behind, daysLeft: daysLeft, finished: false, doneToday: reachedToday);
  }

  Future<void> _markDone() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final p = _todayPortion();
    final int startPage = prefs.getInt('khatma_start_page') ?? 1;
    // «تم» يعني أنه أنهى الوِرد: نرفع التقدم إلى آخر صفحة في الوِرد
    final int newMax = math.max(prefs.getInt('khatma_max_page') ?? startPage, p.to);
    await prefs.setInt('khatma_max_page', newMax);
    await prefs.setInt('khatma_manual_day', _dayIndex);
    await _load();
  }

  Future<void> _openPortion(int page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => QuranPageScreen(startPage: page)));
    if (mounted) _load();
  }

  Future<void> _confirmNew() async {
    final AppPalette p = AppPalette.of(_theme);
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.tileA,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: p.gold, width: 1.4)),
        content: Text(_t['confirm_new']!, style: TextStyle(fontFamily: 'KSARegularBold', color: p.text, height: 1.6)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(_t['no']!, style: TextStyle(color: p.muted))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(_t['yes']!, style: TextStyle(color: p.gold, fontWeight: FontWeight.bold))),
        ],
      ),
    );
    if (ok == true) await _resetPlan();
  }

  Future<void> _askCustomDays() async {
    final AppPalette p = AppPalette.of(_theme);
    final TextEditingController ctl = TextEditingController();
    final int? n = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.tileA,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: p.gold, width: 1.4)),
        title: Text(_t['custom']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, color: p.text)),
        content: TextField(
          controller: ctl,
          keyboardType: TextInputType.number,
          autofocus: true,
          style: TextStyle(color: p.text),
          decoration: InputDecoration(
            hintText: _t['custom_hint'],
            hintStyle: TextStyle(color: p.muted),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: p.gold)),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: p.gold, width: 2)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(_t['cancel']!, style: TextStyle(color: p.muted))),
          TextButton(
            onPressed: () {
              final int? v = int.tryParse(ctl.text.trim());
              if (v != null && v >= 1 && v <= 365) Navigator.pop(ctx, v);
            },
            child: Text(_t['start']!, style: TextStyle(color: p.gold, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 600), ctl.dispose);
    if (n != null) await _startPlan(n);
  }

  // ---------------------------------------------------------------------------
  // الواجهة
  // ---------------------------------------------------------------------------

  Widget _goldButton(String label, IconData icon, VoidCallback? onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          height: 50,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: onTap == null ? [Colors.grey.shade400, Colors.grey.shade500] : const [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: appOnGold, size: 20),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'KSARegularBold',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: appOnGold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChooser(AppPalette p) {
    Widget option(int days) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _startPlan(days),
          child: Ink(
            decoration: appCardDecoration(p),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                appMedallion(p, label: _d(days), size: 54, fontSize: 17),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${_d(days)} ${_t['days']}', style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, fontWeight: FontWeight.bold, color: p.text)),
                      const SizedBox(height: 2),
                      Text(
                        '~${_d((_kTotalPages / days).ceil())} ${_t['pages']}',
                        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12, color: p.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_left_rounded, color: p.gold, size: 26),
              ],
            ),
          ),
        ),
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
      children: [
        Text(_t['intro']!, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, color: p.muted, height: 1.6)),
        const SizedBox(height: 14),
        Text(_t['choose']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, fontWeight: FontWeight.bold, color: p.gold)),
        const SizedBox(height: 10),
        for (final int d in const [15, 30, 60]) ...[option(d), const SizedBox(height: 12)],
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _askCustomDays,
            child: Ink(
              decoration: appCardDecoration(p),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Row(
                children: [
                  appMedallion(p, icon: Icons.edit_calendar_rounded, size: 54),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(_t['custom']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, fontWeight: FontWeight.bold, color: p.text)),
                  ),
                  Icon(Icons.chevron_left_rounded, color: p.gold, size: 26),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _statTile(AppPalette p, IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
        decoration: appCardDecoration(p, radius: 18),
        child: Column(
          children: [
            Icon(icon, color: p.gold, size: 22),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.gold)),
            ),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, maxLines: 2, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 10.5, color: p.muted, height: 1.3)),
          ],
        ),
      ),
    );
  }

  Widget _buildPlan(AppPalette p) {
    final portion = _todayPortion();
    final double progress = (_donePages / _kTotalPages).clamp(0.0, 1.0);
    final int day = math.min(_dayIndex, _planDays);

    if (portion.finished) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: appCardDecoration(p, radius: 26),
            child: Column(
              children: [
                appMedallion(p, icon: Icons.workspace_premium_rounded, size: 90),
                const SizedBox(height: 16),
                Text(_t['finished_title']!, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 20, fontWeight: FontWeight.bold, color: p.gold)),
                const SizedBox(height: 8),
                Text(_t['finished_sub']!, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, color: p.muted, height: 1.7)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _goldButton(_t['new']!, Icons.restart_alt_rounded, _confirmNew),
        ],
      );
    }

    final bool doneToday = portion.doneToday;
    final bool lastDay = _dayIndex >= _planDays;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
      children: [
        // بطاقة وِرد اليوم
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFE08A), Color(0xFFD4AF37), Color(0xFF8B6508), Color(0xFFF4D77B), Color(0xFFD4AF37)],
            ),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), offset: const Offset(0, 6), blurRadius: 12)],
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(23.5),
              gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    appMedallion(p, icon: doneToday ? Icons.check_rounded : Icons.auto_stories_rounded, size: 50),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_t['today_wird']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, color: p.muted)),
                          Text(
                            _t['day_of']!.replaceAll('{d}', _d(day)).replaceAll('{n}', _d(_planDays)),
                            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.gold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                appOrnamentDivider(p),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _statTile(p, Icons.play_arrow_rounded, _d(portion.from), _t['from']!),
                    const SizedBox(width: 10),
                    _statTile(p, Icons.flag_rounded, _d(portion.to), _t['to']!),
                    const SizedBox(width: 10),
                    _statTile(p, Icons.menu_book_rounded, _d(portion.count), _t['pages']!),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${_t['juz']} ${_d(_juzOf(portion.from))}',
                  style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, color: p.muted),
                ),
                const SizedBox(height: 12),
                if (doneToday)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E9E57).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF2E9E57).withValues(alpha: 0.6)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_rounded, color: Color(0xFF2E9E57), size: 20),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(_t['done_today']!, style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2E9E57))),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(flex: 3, child: _goldButton(_t['open']!, Icons.menu_book_rounded, () => _openPortion(portion.from))),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: _markDone,
                            child: Ink(
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: p.gold, width: 1.5),
                                color: p.gold.withValues(alpha: 0.10),
                              ),
                              child: Center(
                                child: Text(_t['done']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 15, fontWeight: FontWeight.bold, color: p.text)),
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
        const SizedBox(height: 14),

        if (portion.behind)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE08A2B).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE08A2B).withValues(alpha: 0.5)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, color: Color(0xFFE08A2B), size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(_t['behind']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12, color: p.text, height: 1.6))),
              ],
            ),
          ),

        // بطاقة التقدم
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: appCardDecoration(p),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(_t['progress']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: p.text)),
                  const Spacer(),
                  Text('${_d((progress * 100).round())}%', style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, fontWeight: FontWeight.bold, color: p.gold)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  children: [
                    Container(height: 10, color: p.gold.withValues(alpha: 0.18)),
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        height: 10,
                        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)])),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_d(_donePages)} / ${_d(_kTotalPages)} ${_t['pages']}   •   ${lastDay ? _t['last_day']! : _t['left']!.replaceAll('{n}', _d(portion.daysLeft))}',
                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _confirmNew,
            child: Ink(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.gold.withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restart_alt_rounded, color: p.gold, size: 20),
                  const SizedBox(width: 8),
                  Text(_t['new']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(_theme);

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
                  appHeader(context, p, _t['title']!),
                  Expanded(
                    child: _loading
                        ? Center(child: CircularProgressIndicator(color: p.gold))
                        : (_planDays == 0 ? _buildChooser(p) : _buildPlan(p)),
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
