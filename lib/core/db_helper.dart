import 'dart:io';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TafseerBook {
  final String id;
  final String name;
  final String en;

  const TafseerBook({required this.id, required this.name, this.en = ''});
}

class QuranDbHelper {
  static Database? _quranDb;
  static Database? _azkarDb;
  static Database? _tafseerDb; // قاعدة مستقلة للتفاسير المحمّلة (لا تُمسح عند تحديث quran_app.db)

  static QuranDbHelper? _instance;
  QuranDbHelper._internal();
  static QuranDbHelper get instance => _instance ??= QuranDbHelper._internal();

  // ارفع هذا الرقم (2، 3...) كلما غيّرت quran_app.db أو qn_azkar_final.db في assets
  static const int _assetsVersion = 1;
  static const String _assetsVersionKey = 'db_assets_version';

  // --- 1. دالة التهيئة الشاملة ---
  static Future<void> initAllDatabases() async {
    String databasesPath = await getDatabasesPath();

    // النسخ من الأصول يتم مرة واحدة فقط (أو عند رفع _assetsVersion) بدل كل تشغيل
    final prefs = await SharedPreferences.getInstance();
    final bool needRefresh = (prefs.getInt(_assetsVersionKey) ?? 0) != _assetsVersion;

    await _copyAssetToFile(databasesPath, "quran_app.db", needRefresh);
    await _copyAssetToFile(databasesPath, "q_cities.db", false);
    await _copyAssetToFile(databasesPath, "qn_azkar_final.db", needRefresh);

    if (needRefresh) {
      await prefs.setInt(_assetsVersionKey, _assetsVersion);
    }

    _quranDb = await openDatabase(join(databasesPath, "quran_app.db"));
    _azkarDb = await openDatabase(join(databasesPath, "qn_azkar_final.db"));

    // التفاسير في قاعدة مستقلة: quran_app.db يُعاد نسخها من الأصول عند كل تشغيل
    // فكانت التفاسير المحمّلة تُمسح معها.
    _tafseerDb = await openDatabase(join(databasesPath, "tafseers.db"));
    await _tafseerDb!.execute('''
      CREATE TABLE IF NOT EXISTS tafseers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        surah INTEGER,
        ayah INTEGER,
        book_id TEXT,
        text TEXT
      )
    ''');
    await _tafseerDb!.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_tafseers_unique ON tafseers (book_id, surah, ayah)',
    );

    debugPrint("✅ تم تجهيز قاعدة البيانات وجدول التفاسير بنجاح");
  }

  static Future<void> _copyAssetToFile(String dir, String fileName, bool overwrite) async {
    String path = join(dir, fileName);
    if (overwrite && await databaseExists(path)) {
      await deleteDatabase(path);
    }

    if (!await databaseExists(path)) {
      try {
        ByteData data = await rootBundle.load("assets/data/$fileName");
        List<int> bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        await File(path).writeAsBytes(bytes, flush: true);
      } catch (e) {
        debugPrint("❌ خطأ في نسخ $fileName: $e");
      }
    }
  }

  // --- 2. دالات القرآن ---

  static Future<List<Map<String, dynamic>>> getSurahs() async {
    if (_quranDb == null) await initAllDatabases();
    return await _quranDb!.rawQuery('''
      SELECT s.number, s.name_ar, s.type, s.ayah_count, MIN(a.page) as page
      FROM surahs s JOIN ayahs a ON s.number = a.surah_num
      GROUP BY s.number ORDER BY s.number ASC
    ''');
  }

  static Future<List<Map<String, dynamic>>> getAllAyahs() async {
    if (_quranDb == null) await initAllDatabases();
    try {
      return await _quranDb!.rawQuery('''
        SELECT ayahs.*, surahs.name_ar 
        FROM ayahs 
        JOIN surahs ON ayahs.surah_num = surahs.number
        ORDER BY ayahs.id ASC
      ''');
    } catch (e) {
      debugPrint("❌ خطأ في getAllAyahs: $e");
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getAyahsForTicker() async {
    if (_quranDb == null) await initAllDatabases();
    try {
      return await _quranDb!.rawQuery('''
        SELECT ayahs.text, ayahs.ayah_num, ayahs.page, surahs.name_ar as surah_name 
        FROM ayahs 
        JOIN surahs ON ayahs.surah_num = surahs.number
        ORDER BY ayahs.id ASC
      ''');
    } catch (e) {
      debugPrint("❌ خطأ في جلب آيات الشريط: $e");
      return [];
    }
  }

  // --- 3. نظام التفاسير ---

  static const List<TafseerBook> tafseerBooks = [
    TafseerBook(id: 'muyassar', name: 'التفسير الميسر', en: 'Al-Muyassar'),
    TafseerBook(id: 'jalalayn', name: 'تفسير الجلالين', en: 'Tafsir al-Jalalayn'),
    TafseerBook(id: 'saadi', name: 'تفسير السعدي', en: "Tafsir As-Sa'di"),
    TafseerBook(id: 'ibn_kathir', name: 'تفسير ابن كثير', en: 'Tafsir Ibn Kathir'),
    TafseerBook(id: 'tantawi', name: 'التفسير الوسيط (طنطاوي)', en: 'Al-Waseet (Tantawi)'),
    TafseerBook(id: 'baghawi', name: 'تفسير البغوي', en: 'Tafsir Al-Baghawi'),
    TafseerBook(id: 'qurtubi', name: 'تفسير القرطبي', en: 'Tafsir Al-Qurtubi'),
    TafseerBook(id: 'tabari', name: 'تفسير الطبري', en: 'Tafsir At-Tabari'),
  ];

  static const List<int> _ayahCounts = [
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109,
    123, 111, 43, 52, 99, 128, 111, 110, 98, 135,
    112, 78, 118, 64, 77, 227, 93, 88, 69, 60,
    34, 30, 73, 54, 45, 83, 182, 88, 75, 85,
    54, 53, 89, 59, 37, 35, 38, 29, 18, 45,
    60, 49, 62, 55, 78, 96, 29, 22, 24, 13,
    14, 11, 11, 18, 12, 12, 30, 52, 52, 44,
    28, 28, 20, 56, 40, 31, 50, 40, 46, 42,
    29, 19, 36, 25, 22, 17, 19, 26, 30, 20,
    15, 21, 11, 8, 8, 19, 5, 8, 8, 11,
    11, 8, 3, 9, 5, 4, 7, 3, 6, 3,
    5, 4, 5, 6,
  ];

  static int? _getTafseerId(String bookId) {
    switch (bookId) {
      case 'muyassar': return 1;
      case 'jalalayn': return 2;
      case 'saadi': return 3;
      case 'ibn_kathir': return 4;
      case 'tantawi': return 5;
      case 'baghawi': return 6;
      case 'qurtubi': return 7;
      case 'tabari': return 8;
      default: return null;
    }
  }

  static Future<String?> getTafseer(int surahNum, int ayahNum, String tafseerType) async {
    if (_quranDb == null) await initAllDatabases();
    // نبحث أولاً في قاعدة التفاسير المحمّلة، ثم في quran_app.db (إن كان فيها جدول مضمّن)
    for (final Database? db in <Database?>[_tafseerDb, _quranDb]) {
      if (db == null) continue;
      try {
        final List<Map<String, dynamic>> result = await db.rawQuery(
          'SELECT text FROM tafseers WHERE surah = ? AND ayah = ? AND book_id = ? LIMIT 1',
          [surahNum, ayahNum, tafseerType],
        );

        if (result.isNotEmpty && result.first['text'] != null) {
          final String savedText = result.first['text'].toString().trim();
          if (savedText.isNotEmpty && !savedText.contains('بِسۡمِ ٱللَّهِ')) {
            return savedText;
          }
        }
      } catch (e) {
        debugPrint('❌ خطأ استعلام أوفلاين: $e');
      }
    }

    final int? tafseerId = _getTafseerId(tafseerType);
    if (tafseerId != null) {
      try {
        final String url = 'http://api.quran-tafseer.com/tafseer/$tafseerId/$surahNum/$ayahNum';
        final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 3));

        if (response.statusCode == 200) {
          final Map<String, dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
          final String tafseerText = (data['text'] ?? '').toString().trim();

          if (tafseerText.isNotEmpty) {
            await _saveSingleAyah(surahNum, ayahNum, tafseerType, tafseerText);
            return tafseerText;
          }
        }
      } catch (e) {
        debugPrint('❌ انتهت مهلة الاتصال بالإنترنت: $e');
      }
    }

    return "عذراً، التفسير غير متوفر حالياً.";
  }

  static Future<void> _saveSingleAyah(int surah, int ayah, String bookId, String text) async {
    try {
      if (_tafseerDb == null) await initAllDatabases();
      await _tafseerDb!.rawInsert(
        'INSERT OR REPLACE INTO tafseers (surah, ayah, book_id, text) VALUES (?, ?, ?, ?)',
        [surah, ayah, bookId, text],
      );
    } catch (e) {
      debugPrint('❌ خطأ حفظ آية: $e');
    }
  }

  // 🌟 دالة تحميل التفسير كامل — أُعيد بناؤها بالكامل لحل مشكلتي البطء:
  //
  // 1) استئناف ذكي: قبل التحميل، نتحقق من الآيات المحفوظة فعليًا بقاعدة
  //    البيانات لهذا الكتاب تحديدًا، ونحمّل فقط الناقص. لو المستخدم كان
  //    عنده تحميل سابق متقطّع (انقطاع نت/إغلاق تطبيق)، ما يعيد من الصفر.
  //
  // 2) مجمّع عمّال (Worker Pool) بدل دفعات ثابتة: كل "عامل" من الـ
  //    concurrency يسحب الآية التالية فور ما يخلّص السابقة، بدل انتظار
  //    الدفعة كاملة (30 طلب) لحد أبطأ عنصر فيها قبل ما تبدأ الدفعة الجاية.
  //    هذا يخلي كل قنوات الاتصال مشغولة بأقصى معدل طول وقت التحميل.
  //
  // 3) كتابة دورية كل 100 آية ناجحة بدل الانتظار لنهاية كل سورة — يحافظ
  //    على التقدّم حتى لو انقطع التحميل بمنتصف سورة كبيرة زي البقرة (286 آية).
  static Future<void> downloadFullBook({
    required String bookId,
    required Function(double progress) onProgress,
    int concurrency = 30,
  }) async {
    final int? tafseerId = _getTafseerId(bookId);
    if (_quranDb == null) await initAllDatabases();

    if (tafseerId == null) {
      onProgress(1.0);
      return;
    }

    // 1) قائمة مسطّحة بكل أزواج (سورة، آية) للكتاب كامل (6236 آية)
    final List<List<int>> allPairs = [];
    for (int surah = 1; surah <= 114; surah++) {
      final int lastAyah = _ayahCounts[surah - 1];
      for (int ayah = 1; ayah <= lastAyah; ayah++) {
        allPairs.add([surah, ayah]);
      }
    }
    final int totalAyahs = allPairs.length;
    if (totalAyahs == 0) {
      onProgress(1.0);
      return;
    }

    // 2) استبعاد الآيات المحمّلة مسبقًا لنفس الكتاب — الاستئناف الذكي
    Set<String> alreadyDownloaded = {};
    for (final Database? db in <Database?>[_tafseerDb, _quranDb]) {
      if (db == null) continue;
      try {
        final List<Map<String, dynamic>> existing = await db.rawQuery(
          'SELECT surah, ayah FROM tafseers WHERE book_id = ?',
          [bookId],
        );
        alreadyDownloaded.addAll(existing.map((e) => '${e['surah']}_${e['ayah']}'));
      } catch (e) {
        debugPrint('❌ خطأ فحص التحميل السابق: $e');
      }
    }

    final List<List<int>> pending = allPairs
        .where((p) => !alreadyDownloaded.contains('${p[0]}_${p[1]}'))
        .toList();

    if (pending.isEmpty) {
      onProgress(1.0);
      return;
    }

    int completedCount = totalAyahs - pending.length;
    onProgress(completedCount / totalAyahs);

    final client = http.Client();
    int nextIndex = 0;
    final List<Map<String, dynamic>> writeBuffer = [];

    Future<void> flushBuffer() async {
      if (writeBuffer.isEmpty) return;
      final rows = List<Map<String, dynamic>>.from(writeBuffer);
      writeBuffer.clear();
      try {
        await _tafseerDb!.transaction((txn) async {
          for (var row in rows) {
            await txn.rawInsert(
              'INSERT OR REPLACE INTO tafseers (surah, ayah, book_id, text) VALUES (?, ?, ?, ?)',
              [row['surah'], row['ayah'], bookId, row['text']],
            );
          }
        });
      } catch (e) {
        debugPrint('❌ خطأ حفظ دفعة تفسير: $e');
      }
    }

    Future<void> worker() async {
      while (true) {
        final int myIndex = nextIndex;
        if (myIndex >= pending.length) return;
        nextIndex++;

        final int surah = pending[myIndex][0];
        final int ayah = pending[myIndex][1];

        final result = await _fetchSingleAyahTask(client, tafseerId, surah, ayah);
        if (result != null) {
          writeBuffer.add({
            'surah': surah,
            'ayah': result['ayah'] ?? ayah,
            'text': result['text'],
          });
        }

        completedCount++;
        onProgress(completedCount / totalAyahs);

        if (writeBuffer.length >= 100) {
          await flushBuffer();
        }
      }
    }

    try {
      final int workerCount = concurrency.clamp(1, pending.length);
      final workers = List.generate(workerCount, (_) => worker());
      await Future.wait(workers);
      await flushBuffer(); // تفريغ آخر دفعة أقل من 100 آية
    } finally {
      client.close();
    }
  }

  static Future<Map<String, dynamic>?> _fetchSingleAyahTask(
      http.Client client, int tafseerId, int surah, int ayah) async {
    for (int attempt = 1; attempt <= 2; attempt++) {
      try {
        final String url = 'http://api.quran-tafseer.com/tafseer/$tafseerId/$surah/$ayah';
        final response = await client.get(Uri.parse(url)).timeout(const Duration(seconds: 4));

        if (response.statusCode == 200) {
          final Map<String, dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
          final String fetched = (data['text'] ?? '').toString().trim();
          if (fetched.isNotEmpty) {
            return {'ayah': ayah, 'text': fetched};
          }
        }
      } catch (e) {
        // تجاهل المحاولة وإعادتها
      }
    }
    return null;
  }

  // --- 4. دالات الأذكار ---

  static Future<List<String>> getAzkarCategories() async {
    if (_azkarDb == null) await initAllDatabases();
    final List<Map<String, dynamic>> maps = await _azkarDb!.rawQuery('SELECT DISTINCT category FROM azkar');

    // 🌟 استبدال تلقائي لأي نص قديم بالنص الجديد فور جلبه من القاعدة
    return List.generate(maps.length, (i) {
      String cat = maps[i]['category'] as String;
      if (cat == "دعاء ختم القرآن") {
        return "ختم القرآن";
      }
      return cat;
    });
  }

  static Future<List<Map<String, dynamic>>> getAzkarByCategory(String category) async {
    if (_azkarDb == null) await initAllDatabases();
    return await _azkarDb!.query('azkar', where: 'category = ?', whereArgs: [category]);
  }

  static Future<List<String>> getSubCategories(String mainCategory) async {
    if (_azkarDb == null) await initAllDatabases();
    var result = await _azkarDb!.rawQuery(
      'SELECT DISTINCT sub_category FROM azkar WHERE category = ? AND sub_category IS NOT NULL AND sub_category != ""',
      [mainCategory],
    );
    return result.map((row) => row['sub_category'] as String).toList();
  }

  static Future<List<Map<String, dynamic>>> getAzkarBySubCategory(String category, String subCategory) async {
    if (_azkarDb == null) await initAllDatabases();
    return await _azkarDb!.query(
      'azkar',
      where: 'category = ? AND sub_category = ?',
      whereArgs: [category, subCategory],
    );
  }
  // دالة لجلب كل أجزاء أذكار الصباح أو المساء دفعة واحدة بناءً على البداية
  static Future<List<Map<String, dynamic>>> getAzkarByPrefix(String prefix) async {
    if (_azkarDb == null) await initAllDatabases();
    return await _azkarDb!.query(
      'azkar',
      where: 'category LIKE ?',
      whereArgs: ['$prefix%'],
    );
  }

  static Future<List<Map<String, dynamic>>> getAzkarByExactCategory(String exactCategory) async {
    if (_azkarDb == null) await initAllDatabases();
    return await _azkarDb!.query(
      'azkar',
      where: 'category = ?',
      whereArgs: [exactCategory],
    );
  }

  // --- 5. دالة المدن ---
  static Future<List<Map<String, dynamic>>> getAllCities() async {
    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, "q_cities.db");
    Database db = await openDatabase(path);
    return await db.query('cities', orderBy: 'country ASC, city ASC');
  }
}