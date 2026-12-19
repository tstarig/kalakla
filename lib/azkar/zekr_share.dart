import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:screenshot/screenshot.dart';
import 'azkar_common.dart';

// نافذة نسخ الذكر ومشاركته كبطاقة صورة

Future<void> _captureAndShareCard(BuildContext context, ScreenshotController controller) async {
  try {
    final imageBytes = await controller.capture(pixelRatio: 3.0);
    if (imageBytes == null) return;

    final directory = await getTemporaryDirectory();
    final imagePath = await File('${directory.path}/nour_alhuda_card.png').create();
    await imagePath.writeAsBytes(imageBytes);

    if (!context.mounted) return;
    Navigator.pop(context);

    await Share.shareXFiles(
      [XFile(imagePath.path)],
      text: "✨ بطاقة مباركة من تطبيق (نور الهدى)\nحمل التطبيق الآن ليكون رفيقك اليومي.",
    );
  } catch (e) {
    debugPrint("خطأ في التقاط ومشاركة البطاقة: $e");
  }
}

// نافذة خيارات النسخ والمشاركة بتصميم المصحف
void showZekrCopyOptions(BuildContext context, {required String theme, required String content}) {
  final lang = Localizations.localeOf(context).languageCode;
  final AzkarPalette p = AzkarPalette.of(theme);
  final Map<String, Map<String, String>> texts = {
    'ar': {
      'title': 'خيارات النسخ والمشاركة',
      'copy_text': 'نسخ النص منسقاً',
      'card_opt': 'عرض ومشاركة كبطاقة صورة أنيقة',
      'copied': '✅ تم نسخ النص بنجاح',
      'header': 'ذكر مبارك:\n\n',
      'footer': '\n\nحمل تطبيق نور الهدى',
      'card_title': 'ذكر مبارك',
    },
    'en': {
      'title': 'Copy & Share Options',
      'copy_text': 'Copy formatted text',
      'card_opt': 'View & share as stylish image card',
      'copied': '✅ Copied successfully',
      'header': 'Blessed Zikr:\n\n',
      'footer': '\n\nDownload Nour Al-Huda app',
      'card_title': 'Blessed Zikr',
    },
    'fr': {
      'title': 'Options de copie et partage',
      'copy_text': 'Copier le texte formaté',
      'card_opt': 'Voir et partager en image',
      'copied': '✅ Copié avec succès',
      'header': 'Zikr béni :\n\n',
      'footer': '\n\nTéléchargez l\'application Nour Al-Huda',
      'card_title': 'Invocation bénie',
    },
    'hi': {
      'title': 'कॉपी और शेयर विकल्प',
      'copy_text': 'स्वरूपित पाठ कॉपी करें',
      'card_opt': 'स्टाइलिश छवि कार्ड के रूप में देखें/शेयर करें',
      'copied': '✅ सफलतापूर्वक कॉपी किया गया',
      'header': 'धन्य ज़िक्र:\n\n',
      'footer': '\n\nनूर अल-हुदा ऐप डाउनलोड करें',
      'card_title': 'धन्य ज़िक्र',
    },
  };
  final t = texts[lang] ?? texts['ar']!;

  Widget option(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.gold.withValues(alpha: 0.4), width: 1.1),
          color: p.gold.withValues(alpha: 0.07),
        ),
        child: Row(
          children: [
            azkarMedallion(p, icon: icon, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: TextStyle(fontFamily: kAzkarUiFont, fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
            ),
          ],
        ),
      ),
    );
  }

  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: azkarGoldFramed(
          p: p,
          radius: 26,
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t['title']!, textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: p.gold, fontFamily: kAzkarUiFont)),
              const SizedBox(height: 8),
              azkarOrnamentDivider(p),
              const SizedBox(height: 8),
              option(Icons.copy_rounded, t['copy_text']!, () {
                Navigator.pop(dialogContext);
                final fullText = "${t['header']}$content${t['footer']}";
                Clipboard.setData(ClipboardData(text: fullText));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(t['copied']!), backgroundColor: Colors.green, duration: const Duration(seconds: 1)),
                );
              }),
              option(Icons.image_outlined, t['card_opt']!, () {
                Navigator.pop(dialogContext);
                showZekrShareCard(context, theme: theme, title: t['card_title']!, content: content);
              }),
            ],
          ),
        ),
      );
    },
  );
}

void showZekrShareCard(BuildContext context, {required String theme, required String title, required String content}) {
  final ScreenshotController screenshotController = ScreenshotController();
  final lang = Localizations.localeOf(context).languageCode;
  final AzkarPalette p = AzkarPalette.of(theme);
  final Map<String, Map<String, String>> texts = {
    'ar': {
      'modal_title': '✨ بطاقة المشاركة',
      'card_title': 'ذكر مبارك',
      'companion': 'رفيقك اليومي للذكر والقرآن 💎',
      'share_btn': 'مشاركة البطاقة كصورة',
    },
    'en': {
      'modal_title': '✨ Share Card',
      'card_title': 'Blessed Zikr',
      'companion': 'Your daily companion for Zikr & Quran 💎',
      'share_btn': 'Share card as image',
    },
    'fr': {
      'modal_title': '✨ Carte de partage',
      'card_title': 'Invocation bénie',
      'companion': 'Votre compagnon quotidien 💎',
      'share_btn': 'Partager la carte',
    },
    'hi': {
      'modal_title': '✨ शेयर कार्ड',
      'card_title': 'धन्य ज़िक्र',
      'companion': 'ज़िक्र और कुरान के लिए आपका दैनिक साथी 💎',
      'share_btn': 'छवि के रूप में कार्ड शेयर करें',
    },
  };
  final t = texts[lang] ?? texts['ar']!;
  final displayCardTitle = t['card_title']!;

  // بطاقة الصورة المُشارَكة: ثابتة بألوان فاتحة ليبقى شكلها موحّداً مهما كان ثيم التطبيق
  const AzkarPalette cardPalette = AzkarPalette(
    bg: Color(0xFFFDF5E6),
    overlay: Color(0xDBF6EEDF),
    pattern: Color(0x1F8D6E63),
    gold: Color(0xFFB88426),
    tileA: Color(0xFFFFFFFF),
    tileB: Color(0xFFF4EBDA),
    text: Color(0xFF2E1A16),
    muted: Color(0xFF7A6A5E),
  );

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) {
      return Container(
        padding: const EdgeInsets.only(top: 2.5),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: kAzkarGoldRing),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(t['modal_title']!, style: TextStyle(fontSize: 22, color: p.gold, fontFamily: 'Zakhrfa')),
                    azkarRoundButton(p, Icons.close_rounded, () => Navigator.pop(sheetContext), size: 36, iconSize: 18),
                  ],
                ),
                const SizedBox(height: 8),
                azkarOrnamentDivider(p),
                const SizedBox(height: 14),
                Flexible(
                  child: Screenshot(
                    controller: screenshotController,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: kAzkarGoldRing),
                      ),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(21),
                          gradient: const LinearGradient(colors: [Color(0xFFFFFDF8), Color(0xFFF1E6CC)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              Text(displayCardTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFB88426), fontFamily: kAzkarUiFont), textAlign: TextAlign.center),
                              const SizedBox(height: 8),
                              azkarOrnamentDivider(cardPalette),
                              const SizedBox(height: 12),
                              Text(content, style: const TextStyle(fontSize: 17, height: 1.9, color: Color(0xFF2E1A16), fontWeight: FontWeight.w600, fontFamily: 'HafsUthmanic'), textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              azkarOrnamentDivider(cardPalette),
                              const SizedBox(height: 8),
                              Text(t['companion']!, style: const TextStyle(fontSize: 11, color: Color(0xFF7A6A5E), fontStyle: FontStyle.italic), textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                azkarGoldButton(t['share_btn']!, () => _captureAndShareCard(sheetContext, screenshotController), expand: true),
              ],
            ),
          ),
        ),
      );
    },
  );
}
