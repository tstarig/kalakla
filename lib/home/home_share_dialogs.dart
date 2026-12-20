import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_localizations.dart';

// نوافذ "انشر الخير" (واتساب) و"تواصل معنا" (ماسنجر) في أسفل الشاشة الرئيسية

// ألوان واضحة بحسب سطوع خلفية النافذة: ذهبي وأبيض على الخلفيات الداكنة (الداكن والأخضر والملون)
class _DialogColors {
  final Color border;
  final Color title;
  final Color text;
  const _DialogColors(this.border, this.title, this.text);
}

_DialogColors _dialogColors(Color cardColor, Color shadowColor) {
  final bool darkBackground = cardColor.computeLuminance() < 0.5;
  if (darkBackground) {
    return const _DialogColors(Color(0xFFD4AF37), Color(0xFFD4AF37), Colors.white);
  }
  return _DialogColors(shadowColor, shadowColor, shadowColor);
}

void _launchMessenger() async {
  final Uri url = Uri.parse('https://m.me/100007130742104');
  try {
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(url, mode: LaunchMode.platformDefault);
    }
  } catch (e) {
    debugPrint("خطأ في فتح الماسنجر: $e");
  }
}

void _shareAppWithHeart(BuildContext context) async {
  // 🌍 جلب لغة التطبيق الحالية
  final String currentLocale = Localizations.localeOf(context).languageCode;

  String message = "";

  if (currentLocale == 'ar') {
    message = """
قال صلى الله عليه وسلم: "الدال على الخير كفاعله".
تطبيق (نور الهدى) رفيقك في طريق الله.. قرآن، سبحة، ومواقيت صلاة.
شاركه الآن ليكون صدقة جارية في ميزان حسناتي وحسناتك.

حمل التطبيق من هنا:
https://play.google.com/store/apps/details?id=com.nour.alhuda.app
""";
  } else if (currentLocale == 'fr') {
    message = """
Le Prophète (ﷺ) a dit : « Celui qui indique un bien a la même récompense que celui qui l'accomplit ».
L'application Nour Al-Huda est votre compagne sur le chemin d'Allah.. Coran, Sebha et horaires de prière.
Partagez-la maintenant pour qu'elle soit une aumône continue.

Téléchargez l'application ici :
https://play.google.com/store/apps/details?id=com.nour.alhuda.app
""";
  } else if (currentLocale == 'hi') {
    message = """
पैगंबर (ﷺ) ने फरमाया: "भलाई की तरफ रहनुमाई करने वाले को वैसा ही अज्र मिलता है।"
नूर अल-हुदा ऐप अल्लाह के रास्ते में आपका साथी है.. कुरान, तसबीह और नमाज़ के औक़ात।
इसे अभी शेयर करें ताकि यह सदक़ा-ए-ज़ारिया बने।

यहाँ से ऐप डाउनलोड करें:
https://play.google.com/store/apps/details?id=com.nour.alhuda.app
""";
  } else {
    // اللغة الإنجليزية (افتراضية للغات الأخرى)
    message = """
The Prophet (ﷺ) said: "The one who guides to something good has a reward similar to that of its doer."
Nour Al-Huda app is your companion on the path to Allah.. Quran, Sebha, and Prayer Times.
Share it now to be a continuous charity (Sadaqah Jariyah).

Download the app here:
https://play.google.com/store/apps/details?id=com.nour.alhuda.app
""";
  }

  final String encodedText = Uri.encodeComponent(message);
  final Uri whatsappUrl = Uri.parse("whatsapp://send?text=$encodedText");

  try {
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl);
    } else {
      final Uri webUrl = Uri.parse("https://api.whatsapp.com/send?text=$encodedText");
      await launchUrl(webUrl, mode: LaunchMode.externalApplication);
    }
  } catch (e) {
    debugPrint("خطأ في المشاركة: $e");
  }
}

void showHomeFastWhatsApp(BuildContext context, {required Color backgroundColor, required Color cardColor, required Color shadowColor}) {
  final BuildContext screenContext = context;
  final loc = AppLocalizations.of(context);
  final _DialogColors dialogColors = _dialogColors(cardColor, shadowColor);

  showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.1),
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: dialogColors.border, width: 2)
      ),
      backgroundColor: cardColor,
      title: Text(
          loc?.translate('share_app_title') ?? "انشر الخير",
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'KSA', fontWeight: FontWeight.bold, color: dialogColors.title)
      ),
      content: Text(
        // 🌟 مفتاح 'share_app_content' أُضيف الآن لقاموس app_localizations.dart
        // بالأربع لغات، بعد ما كان مفقودًا ويظهر حرفيًا كنص "share_app_content"
        // للمستخدم بدل الجملة العربية.
          loc?.translate('share_app_content') ?? "شارك التطبيق لتنال الأجر بإذن الله",
          textAlign: TextAlign.center,
          style: TextStyle(color: dialogColors.text)
      ),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              minimumSize: const Size(double.infinity, 45)
          ),
          onPressed: () {
            Navigator.pop(context);
            _shareAppWithHeart(screenContext);
          },
          child: Text(
              loc?.translate('confirm_share') ?? "تأكيد المشاركة",
              style: const TextStyle(color: Colors.white)
          ),
        )
      ],
    ),
  );
}

void showHomeFastMessenger(BuildContext context, {required Color backgroundColor, required Color cardColor, required Color shadowColor}) {
  final loc = AppLocalizations.of(context);
  final _DialogColors dialogColors = _dialogColors(cardColor, shadowColor);

  showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.1),
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: dialogColors.border, width: 2)
      ),
      backgroundColor: cardColor,
      title: Text(
          loc?.translate('contact_us_title') ?? "تواصل معنا",
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'KSA', fontWeight: FontWeight.bold, color: dialogColors.title)
      ),
      content: Text(
          loc?.translate('contact_us_content') ?? "يسعدنا سماع مقترحاتك لتطوير التطبيق",
          textAlign: TextAlign.center,
          style: TextStyle(color: dialogColors.text)
      ),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[800],
              minimumSize: const Size(double.infinity, 45)
          ),
          onPressed: () {
            Navigator.pop(context);
            _launchMessenger();
          },
          child: Text(
              loc?.translate('open_messenger') ?? "فتح الماسنجر",
              style: const TextStyle(color: Colors.white)
          ),
        )
      ],
    ),
  );
}