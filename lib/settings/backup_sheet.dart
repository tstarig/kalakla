import 'package:flutter/material.dart';
import 'package:nour_al_huda/core/backup_service.dart';
import 'package:nour_al_huda/core/notification_service.dart';
import 'settings_common.dart';
import 'package:nour_al_huda/core/widget_service.dart';

// نافذة "النسخ الاحتياطي والاستعادة": مشاركة نسخة، نسخها للحافظة، واستعادتها.

const Map<String, Map<String, String>> _bkDict = {
  'ar': {
    'title': 'النسخ الاحتياطي والاستعادة',
    'desc': 'احفظ مرجعياتك وإعداداتك وعدّاد السبحة وتقدّم الختمة والتحفيظ. لا تشمل النسخة التفاسير والتلاوات المحمّلة.',
    'share': 'مشاركة نسخة احتياطية (ملف)',
    'copy': 'نسخ النسخة إلى الحافظة',
    'restore': 'استعادة من الحافظة',
    'copied': 'تم نسخ النسخة الاحتياطية إلى الحافظة',
    'invalid': 'لا توجد نسخة احتياطية صالحة في الحافظة. افتح ملف النسخة وانسخ محتواه كاملاً ثم أعد المحاولة.',
    'confirm_t': 'استعادة النسخة؟',
    'confirm_b': 'سيتم استبدال {n} عنصراً من إعداداتك وبياناتك الحالية بما في النسخة، ولا يمكن التراجع.',
    'cancel': 'إلغاء',
    'restore_btn': 'استعادة',
    'done': 'تمت الاستعادة. أغلق التطبيق وأعد فتحه ليظهر كل شيء.',
    'ok': 'حسناً',
    'fail': 'تعذّرت العملية، حاول مرة أخرى',
  },
  'en': {
    'title': 'Backup & Restore',
    'desc': 'Save your bookmarks, settings, sebha counter, khatma and memorization progress. The backup does not include downloaded tafsir or recitations.',
    'share': 'Share a backup (file)',
    'copy': 'Copy backup to clipboard',
    'restore': 'Restore from clipboard',
    'copied': 'Backup copied to the clipboard',
    'invalid': 'No valid backup found in the clipboard. Open the backup file, copy its whole content, then try again.',
    'confirm_t': 'Restore backup?',
    'confirm_b': '{n} items of your current settings and data will be replaced by the backup. This cannot be undone.',
    'cancel': 'Cancel',
    'restore_btn': 'Restore',
    'done': 'Restored. Close the app and reopen it to see everything.',
    'ok': 'OK',
    'fail': 'The operation failed, please try again',
  },
  'fr': {
    'title': 'Sauvegarde et restauration',
    'desc': 'Enregistrez vos favoris, réglages, compteur de sebha, progression de la khatma et de la mémorisation. La sauvegarde n\'inclut pas les tafsirs et récitations téléchargés.',
    'share': 'Partager une sauvegarde (fichier)',
    'copy': 'Copier la sauvegarde dans le presse-papiers',
    'restore': 'Restaurer depuis le presse-papiers',
    'copied': 'Sauvegarde copiée dans le presse-papiers',
    'invalid': 'Aucune sauvegarde valide dans le presse-papiers. Ouvrez le fichier de sauvegarde, copiez tout son contenu puis réessayez.',
    'confirm_t': 'Restaurer la sauvegarde ?',
    'confirm_b': '{n} éléments de vos réglages et données actuels seront remplacés par la sauvegarde. Action irréversible.',
    'cancel': 'Annuler',
    'restore_btn': 'Restaurer',
    'done': 'Restauration terminée. Fermez l\'application et rouvrez-la pour tout voir.',
    'ok': 'OK',
    'fail': 'L\'opération a échoué, réessayez',
  },
  'hi': {
    'title': 'बैकअप और रिस्टोर',
    'desc': 'अपने बुकमार्क, सेटिंग्स, तस्बीह काउंटर, ख़त्मा और याद करने की प्रगति सहेजें। बैकअप में डाउनलोड की गई तफ़सीर और तिलावत शामिल नहीं हैं।',
    'share': 'बैकअप शेयर करें (फ़ाइल)',
    'copy': 'बैकअप क्लिपबोर्ड में कॉपी करें',
    'restore': 'क्लिपबोर्ड से रिस्टोर करें',
    'copied': 'बैकअप क्लिपबोर्ड में कॉपी हो गया',
    'invalid': 'क्लिपबोर्ड में कोई मान्य बैकअप नहीं मिला। बैकअप फ़ाइल खोलकर उसकी पूरी सामग्री कॉपी करें और फिर कोशिश करें।',
    'confirm_t': 'बैकअप रिस्टोर करें?',
    'confirm_b': 'आपकी मौजूदा सेटिंग्स और डेटा के {n} आइटम बैकअप से बदल दिए जाएँगे। इसे वापस नहीं किया जा सकता।',
    'cancel': 'रद्द करें',
    'restore_btn': 'रिस्टोर करें',
    'done': 'रिस्टोर हो गया। सब कुछ देखने के लिए ऐप बंद करके दोबारा खोलें।',
    'ok': 'ठीक है',
    'fail': 'प्रक्रिया विफल रही, फिर कोशिश करें',
  },
};

String backupTitle(String lang) => (_bkDict[lang] ?? _bkDict['ar']!)['title']!;

/// يفتح نافذة النسخ الاحتياطي والاستعادة.
Future<void> showBackupSheet(BuildContext context, {required String lang, required SetPalette p}) {
  return _BackupActions(context, lang, p).openSheet();
}

class _BackupActions {
  final BuildContext context;
  final String lang;
  final SetPalette p;

  const _BackupActions(this.context, this.lang, this.p);

  String _b(String key) =>
      (_bkDict[lang] ?? _bkDict['ar']!)[key] ?? _bkDict['ar']![key]!;

  Future<void> _bkMessage(String text) async {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.tileA,
        content: Text(text, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, color: p.text, height: 1.6)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_b('ok'), style: TextStyle(fontFamily: 'KSARegularBold', color: p.gold)),
          ),
        ],
      ),
    );
  }

  Future<void> _backupShare() async {
    try {
      await BackupService.shareFile();
    } catch (e) {
      debugPrint('تعذّرت مشاركة النسخة الاحتياطية: $e');
      await _bkMessage(_b('fail'));
    }
  }

  Future<void> _backupCopy() async {
    try {
      await BackupService.copyToClipboard();
      await _bkMessage(_b('copied'));
    } catch (e) {
      debugPrint('تعذّر نسخ النسخة الاحتياطية: $e');
      await _bkMessage(_b('fail'));
    }
  }

  Future<void> _backupRestore() async {
    Map<String, Object>? parsed;
    try {
      parsed = BackupService.parse(await BackupService.readClipboard());
    } on FormatException {
      parsed = null;
    }
    if (parsed == null) {
      await _bkMessage(_b('invalid'));
      return;
    }
    if (!context.mounted) return;
    final int count = parsed.length;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.tileA,
        title: Text(_b('confirm_t'), style: TextStyle(fontFamily: 'KSARegularBold', fontWeight: FontWeight.bold, color: p.text)),
        content: Text(_b('confirm_b').replaceAll('{n}', '$count'),
            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, color: p.text, height: 1.6)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_b('cancel'), style: TextStyle(fontFamily: 'KSARegularBold', color: p.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_b('restore_btn'), style: TextStyle(fontFamily: 'KSARegularBold', fontWeight: FontWeight.bold, color: p.gold)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await BackupService.apply(parsed);
      await NotificationService.instance.scheduleAllPrayersFromSavedLocation();
      await NotificationService.instance.rescheduleAllReminders();
      await WidgetService.updateAll();
    } catch (e) {
      debugPrint('تعذّرت الاستعادة: $e');
      await _bkMessage(_b('fail'));
      return;
    }
    await _bkMessage(_b('done'));
  }

  Future<void> openSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.9),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(top: BorderSide(color: p.gold.withValues(alpha: 0.7), width: 1.6)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(color: p.gold.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      setMedallion(Icons.backup_rounded, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(_b('title'), style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.text)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(_b('desc'), style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12, color: p.muted, height: 1.5)),
                  const SizedBox(height: 16),
                  setActionTile(p, icon: Icons.ios_share_rounded, title: _b('share'), onTap: () {
                    Navigator.pop(sheetContext);
                    _backupShare();
                  }),
                  const SizedBox(height: 8),
                  setActionTile(p, icon: Icons.copy_rounded, title: _b('copy'), onTap: () {
                    Navigator.pop(sheetContext);
                    _backupCopy();
                  }),
                  const SizedBox(height: 8),
                  setActionTile(p, icon: Icons.restore_rounded, title: _b('restore'), onTap: () {
                    Navigator.pop(sheetContext);
                    _backupRestore();
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}