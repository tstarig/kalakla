import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';

class QuranDbHelper {
  static Database? _quranDb;
  static Database? _azkarDb;

  static QuranDbHelper? _instance;
  QuranDbHelper._internal();
  static QuranDbHelper get instance => _instance ??= QuranDbHelper._internal();

  // --- 1. دالة التهيئة الشاملة (تستدعى في main.dart) ---
  static Future<void> initAllDatabases() async {
    String databasesPath = await getDatabasesPath();

    // تهيئة الملفات الثلاثة الأساسية
    await _copyAssetToFile(databasesPath, "quran_app.db", false);
    await _copyAssetToFile(databasesPath, "q_cities.db", false);
    await _copyAssetToFile(databasesPath, "qn_azkar_final.db", true); // true للتحديث الدائم

    // فتح الاتصالات للاستخدام اللاحق
    _quranDb = await openDatabase(join(databasesPath, "quran_app.db"));
    _azkarDb = await openDatabase(join(databasesPath, "qn_azkar_final.db"));

    debugPrint("✅ تم تجهيز جميع قواعد البيانات بنجاح");
  }

  static Future<void> _copyAssetToFile(String dir, String fileName, bool overwrite) async {
    String path = join(dir, fileName);
    if (overwrite && await databaseExists(path)) {
      await deleteDatabase(path);
    }

    if (!await databaseExists(path)) {
      try {
        ByteData data = await rootBundle.load("assets/$fileName");
        List<int> bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        await File(path).writeAsBytes(bytes, flush: true);
      } catch (e) {
        debugPrint("❌ خطأ في نسخ $fileName: $e");
      }
    }
  }

  // --- 2. دالات القرآن (التي كانت مفقودة) ---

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

  // --- 3. دالات الأذكار ---

  static Future<List<String>> getAzkarCategories() async {
    if (_azkarDb == null) await initAllDatabases();
    final List<Map<String, dynamic>> maps = await _azkarDb!.rawQuery('SELECT DISTINCT category FROM azkar');
    return List.generate(maps.length, (i) => maps[i]['category'] as String);
  }

  static Future<List<Map<String, dynamic>>> getAzkarByCategory(String category) async {
    if (_azkarDb == null) await initAllDatabases();
    return await _azkarDb!.query('azkar', where: 'category = ?', whereArgs: [category]);
  }

  // --- 4. دالة المدن (التي كانت مفقودة) ---

  static Future<List<Map<String, dynamic>>> getAllCities() async {
    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, "q_cities.db");
    Database db = await openDatabase(path);
    return await db.query('cities', orderBy: 'country ASC, city ASC');
  }
}