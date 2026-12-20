import 'package:flutter/material.dart';

// أدوات وألوان مشتركة بين شاشة الإعدادات ونوافذها (الدليل، الأذان، التذكيرات، التفسير).
// أي تعديل هنا ينعكس على كل أجزاء الإعدادات.

const Color kSetOnGold = Color(0xFF3E2A12);
const List<Color> kSetGoldGradient = [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)];

// ألوان الشاشة حسب الثيم (classic / dark / green / colorful)
class SetPalette {
  final Color overlay;
  final Color pattern;
  final Color gold;
  final Color tileA;
  final Color tileB;
  final Color text;
  final Color muted;

  const SetPalette({
    required this.overlay,
    required this.pattern,
    required this.gold,
    required this.tileA,
    required this.tileB,
    required this.text,
    required this.muted,
  });

  factory SetPalette.of(String theme) {
    switch (theme) {
      case 'dark':
        return const SetPalette(
          overlay: Color(0xEB101010),
          pattern: Color(0x14D4B24C),
          gold: Color(0xFFD4B24C),
          tileA: Color(0xFF262626),
          tileB: Color(0xFF1A1A1A),
          text: Color(0xFFF3ECDA),
          muted: Color(0xFFA8A08C),
        );
      case 'green':
        return const SetPalette(
          overlay: Color(0xDDDCEFE2),
          pattern: Color(0x262E7D4F),
          gold: Color(0xFF8A6D1B),
          tileA: Color(0xFFDDF7E9),
          tileB: Color(0xFFA8E6C4),
          text: Color(0xFF0B3B26),
          muted: Color(0xFF3F6B55),
        );
      case 'colorful':
        return const SetPalette(
          overlay: Color(0xEB0F172A),
          pattern: Color(0x14FFD166),
          gold: Color(0xFFFFD166),
          tileA: Color(0xFF1E293B),
          tileB: Color(0xFF172033),
          text: Color(0xFFF1F5F9),
          muted: Color(0xFF94A3B8),
        );
      default:
        return const SetPalette(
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

// يحذف الرموز التعبيرية من بداية العنوان (الأيقونة صارت منفصلة)
String setClean(String text) =>
    text.replaceFirst(RegExp(r'^[^\p{L}\p{N}]+', unicode: true), '').trim();

Widget setMedallion(IconData icon, {double size = 38}) {
  return Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(colors: kSetGoldGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
    ),
    child: Icon(icon, size: size * 0.55, color: kSetOnGold),
  );
}

// بطاقة قسم: ميدالية أيقونة + عنوان + فاصل ذهبي + المحتوى
Widget setSection(SetPalette p, IconData icon, String title, Widget child) {
  return Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: p.gold.withValues(alpha: 0.5), width: 1.3),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), offset: const Offset(0, 4), blurRadius: 10)],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            setMedallion(icon),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, fontWeight: FontWeight.bold, color: p.text),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(height: 1, color: p.gold.withValues(alpha: 0.25)),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

// شبكة اختيار من عمودين متساويين (للغة والتفسير)
Widget setChoiceGrid(SetPalette p, List<(String, String)> items, String selectedId, void Function(String) onSelect) {
  return LayoutBuilder(
    builder: (BuildContext context, BoxConstraints c) {
      final double w = (c.maxWidth - 10) / 2;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final (String, String) it in items)
            SizedBox(
              width: w,
              height: 46,
              child: setChoiceTile(p, it.$2, selectedId == it.$1, () => onSelect(it.$1)),
            ),
        ],
      );
    },
  );
}

Widget setChoiceTile(SetPalette p, String label, bool selected, VoidCallback onTap) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]) : null,
          color: selected ? null : p.gold.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.gold.withValues(alpha: selected ? 0.9 : 0.4), width: 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              const Icon(Icons.check_rounded, size: 16, color: kSetOnGold),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'KSARegularBold',
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: selected ? kSetOnGold : p.text,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// سطر خدمة قابل للضغط (قبلة، أذان، مساعدة...)
Widget setActionTile(SetPalette p, {required IconData icon, required String title, String? status, Color? statusColor, required VoidCallback onTap}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: p.gold.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.gold.withValues(alpha: 0.3), width: 1.0),
        ),
        child: Row(
          children: [
            setMedallion(icon, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, fontWeight: FontWeight.bold, color: p.text),
              ),
            ),
            if (status != null)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: (statusColor ?? p.gold).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status,
                  style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, fontWeight: FontWeight.bold, color: statusColor ?? p.gold),
                ),
              ),
            Icon(Icons.chevron_left_rounded, color: p.gold.withValues(alpha: 0.85), size: 24),
          ],
        ),
      ),
    ),
  );
}

// حقل اختيار قابل للضغط (يفتح قائمة بحث)
Widget setPickerField(SetPalette p, {required String label, required String value, required IconData icon, required VoidCallback onTap}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: p.gold.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.gold.withValues(alpha: 0.4), width: 1.1),
        ),
        child: Row(
          children: [
            Icon(icon, color: p.gold, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: p.muted)),
                  Text(
                    value.isEmpty ? '—' : value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14.5, fontWeight: FontWeight.bold, color: p.text),
                  ),
                ],
              ),
            ),
            Icon(Icons.unfold_more_rounded, color: p.gold.withValues(alpha: 0.85), size: 22),
          ],
        ),
      ),
    ),
  );
}