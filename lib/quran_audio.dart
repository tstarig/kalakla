import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuranReciter {
  final String id;
  final String folder; // اسم المجلد في everyayah.com
  final String ar;
  final String en;
  const QuranReciter(this.id, this.folder, this.ar, this.en);
}

const List<QuranReciter> kQuranReciters = [
  QuranReciter('alafasy', 'Alafasy_128kbps', 'مشاري العفاسي', 'Mishary Alafasy'),
  QuranReciter('husary', 'Husary_128kbps', 'محمود خليل الحصري', 'Mahmoud Al-Husary'),
  QuranReciter('minshawi', 'Minshawy_Murattal_128kbps', 'محمد صديق المنشاوي', 'Al-Minshawi'),
  QuranReciter('abdulbasit', 'Abdul_Basit_Murattal_192kbps', 'عبد الباسط عبد الصمد', 'Abdul Basit'),
  QuranReciter('sudais', 'Abdurrahmaan_As-Sudais_192kbps', 'عبد الرحمن السديس', 'Abdurrahman As-Sudais'),
  QuranReciter('shuraim', 'Saood_ash-Shuraym_128kbps', 'سعود الشريم', 'Saud Ash-Shuraim'),
  QuranReciter('hudhaify', 'Hudhaify_128kbps', 'علي الحذيفي', 'Ali Al-Hudhaify'),
  QuranReciter('maher', 'MaherAlMuaiqly128kbps', 'ماهر المعيقلي', 'Maher Al-Muaiqly'),
];

const List<int> kQuranRepeatOptions = [1, 2, 3, 5, 7, 10];

// لون تظليل الآية الجارية: لون الثيم بشفافية خفيفة
Color quranHighlightFor(String theme) {
  switch (theme) {
    case 'dark':
      return const Color(0x40D4B24C);
    case 'green':
      return const Color(0x4781C784);
    case 'colorful':
      return const Color(0x3300E5FF);
    default:
      return const Color(0x4DD4AF37);
  }
}

class QuranAudioController extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<void>? _completeSub;

  List<Map<String, dynamic>> _queue = const [];
  int _index = -1;
  int _played = 0;
  bool _active = false;
  bool _paused = false;
  bool _disposed = false;

  String reciterId = 'alafasy';
  int repeat = 1;
  bool continuous = true;
  void Function(Map<String, dynamic> ayah)? onAyahChanged;

  QuranAudioController() {
    _completeSub = _player.onPlayerComplete.listen((_) => _onComplete());
  }

  bool get active => _active;
  bool get paused => _paused;
  int get played => _played;

  Map<String, dynamic>? get currentAyah =>
      (_active && _index >= 0 && _index < _queue.length) ? _queue[_index] : null;

  QuranReciter get reciter =>
      kQuranReciters.firstWhere((r) => r.id == reciterId, orElse: () => kQuranReciters.first);

  bool isCurrent(dynamic surah, dynamic ayah) {
    final Map<String, dynamic>? a = currentAyah;
    if (a == null) return false;
    return '${a['surah_num']}' == '$surah' && '${a['ayah_num']}' == '$ayah';
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    reciterId = prefs.getString('quran_reciter') ?? 'alafasy';
    repeat = prefs.getInt('quran_ayah_repeat') ?? 1;
    continuous = prefs.getBool('quran_audio_continuous') ?? true;
    _notify();
  }

  Future<void> setReciter(String id) async {
    reciterId = id;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('quran_reciter', id);
    _notify();
    if (_active) {
      _played = 0;
      await _playCurrent();
    }
  }

  Future<void> setRepeat(int n) async {
    repeat = n;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('quran_ayah_repeat', n);
    _notify();
  }

  Future<void> setContinuous(bool v) async {
    continuous = v;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('quran_audio_continuous', v);
    _notify();
  }

  Future<void> start(List<Map<String, dynamic>> queue, int index) async {
    if (index < 0 || index >= queue.length) return;
    _queue = queue;
    _index = index;
    _played = 0;
    _active = true;
    _paused = false;
    await _playCurrent();
  }

  String _url(Map<String, dynamic> a) {
    final String s = (a['surah_num'] as num).toInt().toString().padLeft(3, '0');
    final String n = (a['ayah_num'] as num).toInt().toString().padLeft(3, '0');
    return 'https://everyayah.com/data/${reciter.folder}/$s$n.mp3';
  }

  Future<void> _playCurrent() async {
    final Map<String, dynamic>? a = currentAyah;
    if (a == null) return;
    _paused = false;
    _notify();
    onAyahChanged?.call(a);
    try {
      await _player.stop();
      await _player.play(UrlSource(_url(a)));
    } catch (e) {
      debugPrint('خطأ في تشغيل التلاوة: $e');
      await stop();
    }
  }

  void _onComplete() {
    if (!_active) return;
    _played++;
    if (_played < repeat) {
      _playCurrent();
      return;
    }
    _played = 0;
    if (!continuous) {
      stop();
      return;
    }
    final int next = _index + 1;
    // نتوقف عند نهاية السورة
    if (next >= _queue.length || '${_queue[next]['surah_num']}' != '${_queue[_index]['surah_num']}') {
      stop();
      return;
    }
    _index = next;
    _playCurrent();
  }

  Future<void> togglePause() async {
    if (!_active) return;
    if (_paused) {
      await _player.resume();
      _paused = false;
    } else {
      await _player.pause();
      _paused = true;
    }
    _notify();
  }

  Future<void> next() async {
    if (!_active || _index + 1 >= _queue.length) return;
    _index++;
    _played = 0;
    await _playCurrent();
  }

  Future<void> previous() async {
    if (!_active || _index <= 0) return;
    _index--;
    _played = 0;
    await _playCurrent();
  }

  Future<void> stop() async {
    _active = false;
    _paused = false;
    _index = -1;
    _played = 0;
    try {
      await _player.stop();
    } catch (_) {}
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }
}

// ===========================================================================
// شريط التحكم العائم (يظهر أثناء التلاوة فقط)
// ===========================================================================
class QuranAudioBar extends StatelessWidget {
  final QuranAudioController audio;
  final String theme;
  final Color cardColor;
  final Color shadowColor;

  const QuranAudioBar({
    super.key,
    required this.audio,
    required this.theme,
    required this.cardColor,
    required this.shadowColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: audio,
      builder: (context, _) {
        final Map<String, dynamic>? a = audio.currentAyah;
        if (a == null) return const SizedBox.shrink();

        final bool classic = theme == 'classic';
        final Color fg = classic ? shadowColor : Colors.white;
        final Color bg = classic ? Colors.white : cardColor;
        const Color gold = Color(0xFFD4AF37);
        final bool ar = Localizations.localeOf(context).languageCode == 'ar';
        final QuranReciter r = audio.reciter;
        final String sub = ar
            ? 'سورة ${a['surah_num']} • آية ${a['ayah_num']}'
            : 'Surah ${a['surah_num']} • Ayah ${a['ayah_num']}';
        final String rep = audio.repeat > 1 ? '   x${audio.played + 1}/${audio.repeat}' : '';

        Widget btn(IconData icon, VoidCallback onTap, {double size = 24, Color? color}) {
          return IconButton(
            icon: Icon(icon, color: color ?? fg, size: size),
            onPressed: onTap,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.all(7),
            constraints: const BoxConstraints(),
          );
        }

        return Positioned(
          left: 12,
          right: 12,
          bottom: MediaQuery.of(context).padding.bottom + 56,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: bg.withValues(alpha: 0.97),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: gold, width: 1.5),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 3))],
                ),
                child: Row(
                  children: [
                    btn(Icons.close_rounded, () => audio.stop()),
                    btn(Icons.skip_previous_rounded, () => audio.previous()),
                    btn(audio.paused ? Icons.play_circle_filled_rounded : Icons.pause_circle_filled_rounded,
                        () => audio.togglePause(), size: 34, color: gold),
                    btn(Icons.skip_next_rounded, () => audio.next()),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            ar ? r.ar : r.en,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, fontWeight: FontWeight.bold, color: fg),
                          ),
                          Text(
                            '$sub$rep',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: fg.withValues(alpha: 0.7)),
                          ),
                        ],
                      ),
                    ),
                    btn(Icons.tune_rounded, () {
                      showQuranAudioSettings(
                        context,
                        audio: audio,
                        theme: theme,
                        cardColor: cardColor,
                        shadowColor: shadowColor,
                      );
                    }, color: gold),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ===========================================================================
// نافذة إعدادات التلاوة: القارئ + تكرار الآية + المتابعة
// ===========================================================================
Future<void> showQuranAudioSettings(
  BuildContext context, {
  required QuranAudioController audio,
  required String theme,
  required Color cardColor,
  required Color shadowColor,
}) {
  final bool classic = theme == 'classic';
  final Color fg = classic ? shadowColor : Colors.white;
  final Color bg = classic ? Colors.white : cardColor;
  const Color gold = Color(0xFFD4AF37);
  final bool ar = Localizations.localeOf(context).languageCode == 'ar';

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: bg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheet) {
          Widget header(String text) => Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 8),
                child: Text(
                  text,
                  style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: gold),
                ),
              );

          return Directionality(
            textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      ar ? 'إعدادات التلاوة' : 'Recitation settings',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: fg),
                    ),
                    header(ar ? 'القارئ' : 'Reciter'),
                    for (final QuranReciter r in kQuranReciters)
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          await audio.setReciter(r.id);
                          setSheet(() {});
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                          child: Row(
                            children: [
                              Icon(
                                audio.reciterId == r.id
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: gold,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  ar ? r.ar : r.en,
                                  style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, color: fg),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    header(ar ? 'تكرار كل آية' : 'Repeat each ayah'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final int n in kQuranRepeatOptions)
                          ChoiceChip(
                            label: Text(
                              '$n x',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: audio.repeat == n ? const Color(0xFF3E2A12) : fg,
                              ),
                            ),
                            selected: audio.repeat == n,
                            selectedColor: gold,
                            onSelected: (_) async {
                              await audio.setRepeat(n);
                              setSheet(() {});
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: gold,
                      value: audio.continuous,
                      onChanged: (v) async {
                        await audio.setContinuous(v);
                        setSheet(() {});
                      },
                      title: Text(
                        ar ? 'متابعة الآيات التالية تلقائياً (حتى نهاية السورة)' : 'Continue to next ayahs (until end of surah)',
                        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, color: fg),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}