import 'package:flutter/material.dart';

import '../core/app_palette.dart';

// لوحة الأخضر النعناعي لشاشات الصلاة (نفس ألوان الأذكار والسبحة).
// تخص ثيم الأخضر فقط، وبقية الثيمات تبقى على اللوحة المشتركة.
const AppPalette _kMintPalette = AppPalette(
  bg: Color(0xFFDCEFE2),
  overlay: Color(0xDDDCEFE2),
  pattern: Color(0x262E7D4F),
  gold: Color(0xFF8A6D1B),
  tileA: Color(0xFFDDF7E9),
  tileB: Color(0xFFA8E6C4),
  text: Color(0xFF0B3B26),
  muted: Color(0xFF3F6B55),
);

AppPalette prayerPalette(String theme) => theme == 'green' ? _kMintPalette : AppPalette.of(theme);
