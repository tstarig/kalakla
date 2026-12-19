import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QPalette {
  final Color bg;
  final Color overlay;
  final Color pattern;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const QPalette({
    required this.bg,
    required this.overlay,
    required this.pattern,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  static QPalette of(String theme) {
    switch (theme) {
      case 'dark':
        return const QPalette(
          bg: Color(0xFF121212),
          overlay: Color(0xEB101010),
          pattern: Color(0x14D4B24C),
          gold: Color(0xFFD4B24C),
          tileA: Color(0xFF262626),
          tileB: Color(0xFF1A1A1A),
          text: Color(0xFFF3ECDA),
          muted: Color(0xFFA8A08C),
        );
      case 'green':
        return const QPalette(
          bg: Color(0xFFE8F5E9),
          overlay: Color(0xD9E8F5E9),
          pattern: Color(0x1A1B5E20),
          gold: Color(0xFF9A7B16),
          tileA: Color(0xFFFFFFFF),
          tileB: Color(0xFFEAF5EA),
          text: Color(0xFF1B3A1F),
          muted: Color(0xFF4E6B52),
        );
      case 'colorful':
        return const QPalette(
          bg: Color(0xFF0F172A),
          overlay: Color(0xEB0F172A),
          pattern: Color(0x14FFD166),
          gold: Color(0xFFFFD166),
          tileA: Color(0xFF1E293B),
          tileB: Color(0xFF172033),
          text: Color(0xFFF1F5F9),
          muted: Color(0xFF94A3B8),
        );
      default:
        return const QPalette(
          bg: Color(0xFFFDF5E6),
          overlay: Color(0xDBF6EEDF),
          pattern: Color(0x1F8D6E63),
          gold: Color(0xFFB88426),
          tileA: Color(0xFFFFFFFF),
          tileB: Color(0xFFF4EBDA),
          text: Color(0xFF2E1A16),
          muted: Color(0xFF7A6A5E),
        );
    }
  }
}

const Color qOnGold = Color(0xFF3E2A12);
const List<Color> qGoldGradient = [
  Color(0xFFFFF3C4),
  Color(0xFFD4AF37),
  Color(0xFF8B6508),
];

BoxDecoration qCardDecoration(QPalette p, {double radius = 20}) {
  return BoxDecoration(
    gradient: LinearGradient(
      colors: [p.tileA, p.tileB],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.10),
        offset: const Offset(0, 4),
        blurRadius: 10,
      ),
    ],
  );
}

Future<String> qLoadTheme() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('app_theme') ?? 'classic';
}