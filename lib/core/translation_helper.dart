import 'package:translator/translator.dart';

class TranslationHelper {
  static final GoogleTranslator _translator = GoogleTranslator();

  // 🌟 كاش بالذاكرة: يمنع إعادة إرسال نفس النص للترجمة أكثر من مرة
  // بنفس الجلسة، يسرّع الواجهة ويقلل الضغط على خدمة الترجمة غير الرسمية.
  static final Map<String, String> _cache = {};

  static Future<String> translateText(String text, String targetLanguage) async {
    if (text.trim().isEmpty) return text;

    final String cacheKey = '${targetLanguage}_$text';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }

    try {
      // 🌟 Timeout يحمي من تعليق الطلب لفترة غير محددة لو الاتصال بطيء أو معلّق
      var translation = await _translator
          .translate(text, to: targetLanguage)
          .timeout(const Duration(seconds: 5));

      _cache[cacheKey] = translation.text;
      return translation.text;
    } catch (e) {
      // في حال حدث خطأ في الاتصال أو الترجمة أو انتهت المهلة، يتم إرجاع النص الأصلي دون أي أخطاء
      return text;
    }
  }
}