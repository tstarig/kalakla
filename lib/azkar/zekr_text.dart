import 'package:flutter/material.dart';

// معالجة نص الذكر: التشكيل، كشف الآيات، وتلوين العبارات (دوال مستقلة بلا حالة)

bool hasQuranicVerse(String text) {
  return text.contains('﴿') && text.contains('﴾');
}

// 🌟 تنفيذ دالة التشكيل والتنظيف مرة واحدة وتخزينها
String processZekrText(String text) {
  if (hasQuranicVerse(text)) return text;

  String cleanedText = text
      .replaceAll(RegExp(r'الل[هـ]\s*[\u200B\u200C]?\s*[مـ]', caseSensitive: false), 'اللهم')
      .replaceAll(RegExp(r'الله\s+م', caseSensitive: false), 'اللهم')
      .replaceAll(RegExp(r'اللّه\s+م', caseSensitive: false), 'اللهم')
      .replaceAll(RegExp(r'اللَّ?ه\s*م', caseSensitive: false), 'اللهم')
      .replaceAll(RegExp(r'اللَّه\s*م', caseSensitive: false), 'اللهم');

  return cleanedText
      .replaceAll('اللهم', 'اللَّهُمَّ')
      .replaceAll('الله', 'اللَّه')
      .replaceAll('اللّه', 'اللَّه')
      .replaceAll('لله', 'لِلَّهِ')
      .replaceAll('لِلّه', 'لِلَّهِ')
      .replaceAll('لا اله الا الله', 'لَا إِلَهَ إِلَّا اللَّه')
      .replaceAll('لا إله إلا الله', 'لَا إِلَهَ إِلَّا اللَّه')
      .replaceAll('محمد', 'مُحَمَّد')
      .replaceAll('رسول الله', 'رَسُولُ اللَّه')
      .replaceAll('سبحان الله وبحمده', 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ')
      .replaceAll('سبحان الله العظيم', 'سُبْحَانَ اللَّهِ الْعَظِيم')
      .replaceAll('استغفر الله', 'أَسْتَغْفِرُ اللَّه')
      .replaceAll('لاحول ولاقوة الا بالله', 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّه')
      .replaceAll('لا حول ولا قوة إلا بالله', 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّه')
      .replaceAll('حسبي الله لا إله إلا هو عليه توكلت وهو رب العرش العظيم', 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيم')
      .replaceAll('رضيت بالله رباً وبالاسلام ديناً وبمحمد صلى الله عليه وسلم نبياً', 'رَضِيتُ بِاللَّهِ رَبّاً، وَبِالْإِسْلَامِ دِيناً، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيّاً');
}

List<InlineSpan> buildFormattedTextSpans(String text, TextStyle baseStyle, Color defaultHighlightColor, String theme) {
  if (theme != 'colorful') {
    const String harakat = r'[\u064B-\u065F\u0670]*';
    final RegExp standardRegex = RegExp(
      r'(?<![\u0621-\u064A])'
      r'(?:[وفبك]?)'
      r'(?:'
      'ا$harakat' 'ل$harakat' 'ل$harakat' 'ه$harakat' 'م$harakat'
          '|' 'ا$harakat' 'ل$harakat' 'ل$harakat' 'ه$harakat'
          '|' 'ل$harakat' 'ل$harakat' 'ه$harakat'
          ')'
      r'(?![\u0621-\u064A])',
      caseSensitive: false,
    );

    final standardMatches = standardRegex.allMatches(text);
    if (standardMatches.isEmpty) {
      return [TextSpan(text: text, style: baseStyle)];
    }

    final List<InlineSpan> spans = [];
    int currentIndex = 0;

    for (final match in standardMatches) {
      final String matchedText = match.group(0) ?? '';
      if (matchedText.isEmpty) continue;

      if (match.start > currentIndex) {
        spans.add(TextSpan(text: text.substring(currentIndex, match.start), style: baseStyle));
      }
      spans.add(TextSpan(
          text: matchedText,
          style: baseStyle.copyWith(color: defaultHighlightColor, fontWeight: FontWeight.bold)
      ));
      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      spans.add(TextSpan(text: text.substring(currentIndex), style: baseStyle));
    }
    return spans;
  }

  const String h = r'[\u064B-\u065F\u0670]*';
  final RegExp colorfulRegex = RegExp(
    r'(?<![\u0621-\u064A])'
    r'(?:'
    'س$h' 'ب$h' 'ح$h' 'ا$h' 'ن$h' '\\s+' 'ا$h' 'ل$h' 'ل$h' 'ه$h'
        '|' 'ا$h' 'ل$h' 'ح$h' 'م$h' 'د$h' '\\s*' '(?:ل$h)?' 'ا$h' 'ل$h' 'ل$h' 'ه$h'
        '|' 'أ$h' 'س$h' 'ت$h' 'غ$h' 'ف$h' 'ر$h' '\\s+' 'ا$h' 'ل$h' 'ل$h' 'ه$h'
        '|' 'ا$h' 'ل$h' 'ل$h' 'ه$h' '\\s+' 'أ$h' 'ك$h' 'ب$h' 'ر$h'
        '|' '[وفبك]?' 'ا$h' 'ل$h' 'ل$h' 'ه$h' 'م$h'
        '|' '(?:س$h' 'ي$h' 'د$h' 'ن$h' 'ا$h' '\\s+)?' 'm$h' 'ح$h' 'م$h' 'د$h'
        '|' 'أ$h' 'ع$h' 'و$h' 'ذ$h'
        '|' 'ي$h' '\\s*' 'ر$h' 'ب$h'
        '|' 'ا$h' 'ل$h' 'ل$h' 'ه$h'
        '|' 'ل$h' 'ل$h' 'ه$h'
        ')'
    r'(?![\u0621-\u064A])',
    caseSensitive: false,
  );

  final matches = colorfulRegex.allMatches(text);
  if (matches.isEmpty) {
    return [TextSpan(text: text, style: baseStyle)];
  }

  final List<Color> multiColors = [
    defaultHighlightColor,
    const Color(0xFF00E5FF),
    const Color(0xFFFF4081),
    const Color(0xFF69F0AE),
    const Color(0xFFFFD700),
  ];

  final List<InlineSpan> spans = [];
  int currentIndex = 0;
  int colorIndex = 0;

  for (final match in matches) {
    final String matchedText = match.group(0) ?? '';
    if (matchedText.isEmpty) continue;

    if (match.start > currentIndex) {
      spans.add(TextSpan(text: text.substring(currentIndex, match.start), style: baseStyle));
    }

    Color dynamicColor = multiColors[colorIndex % multiColors.length];
    colorIndex++;

    spans.add(TextSpan(
      text: matchedText,
      style: baseStyle.copyWith(
          color: dynamicColor,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(color: dynamicColor.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 1))
          ]
      ),
    ));

    currentIndex = match.end;
  }

  if (currentIndex < text.length) {
    spans.add(TextSpan(text: text.substring(currentIndex), style: baseStyle));
  }
  return spans;
}
