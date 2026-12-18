import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// النسخ الاحتياطي والاستعادة: يحفظ مرجعيات المستخدم وإعداداته وعدّاد السبحة
/// وتقدّم الختمة والتحفيظ في ملف JSON. لا يشمل التفاسير والتلاوات المحمّلة.
class BackupService {
  BackupService._();

  static const String _appTag = 'nour_alhuda_backup';
  static const int _formatVersion = 1;

  // مفاتيح مسموحة بأسمائها (قائمة بيضاء: أي مفتاح غيرها لا يُنسخ ولا يُستعاد)
  static const Set<String> _keys = {
    // الإعدادات العامة
    'app_theme', 'selected_language', 'selected_tafseer', 'selected_clock_style',
    'hijri_adjustment_days', 'zekr_list_horizontal_scroll',
    // الموقع
    'city', 'country', 'selectedCity', 'latitude', 'longitude',
    // الإشعارات والتذكيرات
    'azan_notifications_enabled', 'kursy_repeat',
    'suhoor_enabled', 'suhoor_minutes_before', 'suhoor_text',
    'adhkar_notifications_enabled',
    'daily_verse_enabled', 'daily_verse_hour', 'daily_verse_minute',
    // المصحف والمرجعيات
    'saved_bookmarks_list', 'last_quran_page',
    'quran_audio_continuous', 'quran_ayah_repeat', 'quran_horizontal_scroll',
    'quran_reciter', 'quran_saved_font', 'quran_saved_font_size', 'quran_saved_weight',
    // الأذكار والسبحة
    'permanent_azkar_font', 'permanent_azkar_font_size', 'permanent_azkar_weight',
    'sebha_sound_enabled', 'sebha_style_mode',
    // الختمة والتحفيظ
    'khatma_days', 'khatma_manual_day', 'khatma_max_page', 'khatma_start', 'khatma_start_page',
    'tahfeez_done', 'tahfeez_from', 'tahfeez_surah', 'tahfeez_to',
  };

  // مفاتيح ديناميكية (تحمل اسم الذكر): عدّادات السبحة وإحصاءاتها
  static const List<String> _prefixes = [
    'counter_',
    'daily_stat_', 'weekly_stat_', 'monthly_stat_', 'yearly_stat_',
    'last_day_key_', 'last_week_key_', 'last_month_key_', 'last_year_key_',
  ];

  static bool _allowed(String k) => _keys.contains(k) || _prefixes.any(k.startsWith);

  /// يبني نص النسخة الاحتياطية (JSON).
  static Future<String> exportJson() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> data = {};
    for (final String k in prefs.getKeys()) {
      if (!_allowed(k)) continue;
      final Object? v = prefs.get(k);
      if (v is bool) {
        data[k] = {'t': 'b', 'v': v};
      } else if (v is int) {
        data[k] = {'t': 'i', 'v': v};
      } else if (v is double) {
        data[k] = {'t': 'd', 'v': v};
      } else if (v is String) {
        data[k] = {'t': 's', 'v': v};
      } else if (v is List) {
        data[k] = {'t': 'l', 'v': v.map((e) => e.toString()).toList()};
      }
    }
    return const JsonEncoder.withIndent('  ').convert({
      'app': _appTag,
      'format': _formatVersion,
      'created': DateTime.now().toIso8601String(),
      'count': data.length,
      'data': data,
    });
  }

  /// يشارك النسخة كملف .json عبر نافذة المشاركة.
  static Future<void> shareFile() async {
    final String json = await exportJson();
    final Directory dir = await getTemporaryDirectory();
    final DateTime n = DateTime.now();
    final String stamp =
        '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
    final File file = File('${dir.path}/nour_alhuda_backup_$stamp.json');
    await file.writeAsString(json, flush: true);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'Nour Al-Huda backup $stamp',
    );
  }

  static Future<void> copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: await exportJson()));
  }

  static Future<String> readClipboard() async {
    final ClipboardData? d = await Clipboard.getData(Clipboard.kTextPlain);
    return d?.text ?? '';
  }

  /// يتحقق من النص ويعيد القيم الجاهزة للكتابة. يرمي FormatException إن لم يكن نسخة صالحة.
  /// لا يكتب شيئاً: الكتابة في apply فقط بعد تأكيد المستخدم.
  static Map<String, Object> parse(String text) {
    final String clean = text.replaceFirst('\uFEFF', '').trim();
    final dynamic root;
    try {
      root = jsonDecode(clean);
    } catch (_) {
      throw const FormatException('not json');
    }
    if (root is! Map || root['app'] != _appTag) {
      throw const FormatException('not a backup');
    }
    final dynamic fmt = root['format'];
    if (fmt is! int || fmt > _formatVersion) {
      throw const FormatException('unsupported format');
    }
    final dynamic data = root['data'];
    if (data is! Map) throw const FormatException('no data');

    final Map<String, Object> out = {};
    data.forEach((dynamic key, dynamic entry) {
      if (key is! String || !_allowed(key) || entry is! Map) return;
      final dynamic t = entry['t'];
      final dynamic v = entry['v'];
      switch (t) {
        case 'b':
          if (v is bool) out[key] = v;
          break;
        case 'i':
          if (v is num) out[key] = v.toInt();
          break;
        case 'd':
          if (v is num) out[key] = v.toDouble();
          break;
        case 's':
          if (v is String) out[key] = v;
          break;
        case 'l':
          if (v is List && v.every((e) => e is String)) {
            out[key] = List<String>.from(v);
          }
          break;
      }
    });
    if (out.isEmpty) throw const FormatException('empty');
    return out;
  }

  /// يكتب القيم المتحقَّق منها في الإعدادات. يعيد عدد العناصر المستعادة.
  static Future<int> apply(Map<String, Object> values) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    int n = 0;
    for (final MapEntry<String, Object> e in values.entries) {
      final Object v = e.value;
      if (v is bool) {
        await prefs.setBool(e.key, v);
      } else if (v is int) {
        await prefs.setInt(e.key, v);
      } else if (v is double) {
        await prefs.setDouble(e.key, v);
      } else if (v is String) {
        await prefs.setString(e.key, v);
      } else if (v is List<String>) {
        await prefs.setStringList(e.key, v);
      } else {
        continue;
      }
      n++;
    }
    return n;
  }
}
