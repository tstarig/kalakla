import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nour_al_huda/core/notification_service.dart';
import 'settings_common.dart';
import 'package:nour_al_huda/core/widget_service.dart';

// نافذة "التذكيرات": منبّه السحور، أذكار الصباح والمساء، آية اليوم، وتصحيح التاريخ الهجري.

// نصوص نافذة التذكيرات (4 لغات)
const Map<String, Map<String, String>> _remDict = {
  'ar': {
    'title': 'التذكيرات',
    'desc': 'السحور والأذكار وآية اليوم والتاريخ الهجري',
    'suhoor': 'منبّه السحور',
    'suhoor_sub': 'تنبيه قبل أذان الفجر',
    'before': 'قبل الفجر بـ',
    'min': 'دقيقة',
    'suhoor_hint': 'نص التنبيه (اختياري)',
    'adhkar': 'تذكير أذكار الصباح والمساء',
    'adhkar_sub': 'بعد الفجر وبعد المغرب',
    'verse': 'آية اليوم',
    'verse_sub': 'إشعار يومي في الوقت الذي تختاره',
    'verse_time': 'وقت الإشعار',
    'mulk': 'سورة الملك كل ليلة',
    'mulk_sub': 'تذكير يومي قبل النوم',
    'kahf': 'سورة الكهف كل جمعة',
    'kahf_sub': 'تذكير أسبوعي يوم الجمعة',
    'wird_time': 'وقت التذكير',
    'eid': 'زكاة الفطر والعيد',
    'eid_sub': 'تذكير بزكاة الفطر وتهنئة العيد',
    'hijri': 'تصحيح التاريخ الهجري',
    'hijri_sub': 'إن خالفت رؤية بلدك ما يظهر في التطبيق',
    'day': 'يوم',
  },
  'en': {
    'title': 'Reminders',
    'desc': 'Suhoor, Adhkar, daily verse and Hijri date',
    'suhoor': 'Suhoor alarm',
    'suhoor_sub': 'Alert before Fajr',
    'before': 'Before Fajr by',
    'min': 'min',
    'suhoor_hint': 'Alert text (optional)',
    'adhkar': 'Morning & evening Adhkar reminder',
    'adhkar_sub': 'After Fajr and after Maghrib',
    'verse': 'Verse of the day',
    'verse_sub': 'Daily notification at your chosen time',
    'verse_time': 'Notification time',
    'mulk': 'Surah Al-Mulk every night',
    'mulk_sub': 'Daily reminder before sleep',
    'kahf': 'Surah Al-Kahf every Friday',
    'kahf_sub': 'Weekly reminder on Friday',
    'wird_time': 'Reminder time',
    'eid': 'Zakat al-Fitr & Eid',
    'eid_sub': 'Zakat al-Fitr reminder and Eid greeting',
    'hijri': 'Hijri date correction',
    'hijri_sub': 'If your country\'s moon sighting differs',
    'day': 'day',
  },
  'fr': {
    'title': 'Rappels',
    'desc': 'Souhour, Adhkar, verset du jour et date hégirienne',
    'suhoor': 'Alarme du Souhour',
    'suhoor_sub': 'Alerte avant le Fajr',
    'before': 'Avant le Fajr de',
    'min': 'min',
    'suhoor_hint': 'Texte de l\'alerte (facultatif)',
    'adhkar': 'Rappel des Adhkar matin et soir',
    'adhkar_sub': 'Après le Fajr et après le Maghrib',
    'verse': 'Verset du jour',
    'verse_sub': 'Notification quotidienne à l\'heure choisie',
    'verse_time': 'Heure de la notification',
    'mulk': 'Sourate Al-Mulk chaque nuit',
    'mulk_sub': 'Rappel quotidien avant le coucher',
    'kahf': 'Sourate Al-Kahf chaque vendredi',
    'kahf_sub': 'Rappel hebdomadaire le vendredi',
    'wird_time': 'Heure du rappel',
    'eid': 'Zakat al-Fitr et Aïd',
    'eid_sub': 'Rappel de la Zakat al-Fitr et vœux de l\'Aïd',
    'hijri': 'Correction de la date hégirienne',
    'hijri_sub': 'Si l\'observation de la lune diffère dans votre pays',
    'day': 'jour',
  },
  'hi': {
    'title': 'रिमाइंडर',
    'desc': 'सहरी, अज़कार, आज की आयत और हिजरी तारीख़',
    'suhoor': 'सहरी अलार्म',
    'suhoor_sub': 'फ़ज्र से पहले अलर्ट',
    'before': 'फ़ज्र से पहले',
    'min': 'मिनट',
    'suhoor_hint': 'अलर्ट का टेक्स्ट (वैकल्पिक)',
    'adhkar': 'सुबह-शाम के अज़कार की याद',
    'adhkar_sub': 'फ़ज्र और मग़रिब के बाद',
    'verse': 'आज की आयत',
    'verse_sub': 'आपके चुने समय पर रोज़ाना सूचना',
    'verse_time': 'सूचना का समय',
    'mulk': 'हर रात सूरह अल-मुल्क',
    'mulk_sub': 'सोने से पहले रोज़ाना याद-दिहानी',
    'kahf': 'हर जुमे सूरह अल-कह्फ़',
    'kahf_sub': 'जुमे के दिन साप्ताहिक याद-दिहानी',
    'wird_time': 'याद-दिहानी का समय',
    'eid': 'ज़कात-उल-फ़ित्र और ईद',
    'eid_sub': 'ज़कात-उल-फ़ित्र की याद और ईद की मुबारकबाद',
    'hijri': 'हिजरी तारीख़ सुधार',
    'hijri_sub': 'अगर आपके देश में चाँद की तारीख़ अलग हो',
    'day': 'दिन',
  },
};

String _r(String lang, String key) =>
    (_remDict[lang] ?? _remDict['ar']!)[key] ?? _remDict['ar']![key]!;

/// عنوان "التذكيرات" بلغة التطبيق (يظهر على سطر الخدمة في الإعدادات).
String remindersTitle(String lang) => _r(lang, 'title');

Future<void> showRemindersSheet(BuildContext context, {required String lang, required SetPalette p}) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  bool suhoor = prefs.getBool(NotificationService.kSuhoorEnabled) ?? false;
  int minutes = prefs.getInt(NotificationService.kSuhoorMinutes) ?? 30;
  final TextEditingController textCtrl =
  TextEditingController(text: prefs.getString(NotificationService.kSuhoorText) ?? '');
  bool adhkar = prefs.getBool(NotificationService.kAdhkarEnabled) ?? false;
  bool verse = prefs.getBool(NotificationService.kVerseEnabled) ?? false;
  TimeOfDay verseTime = TimeOfDay(
    hour: prefs.getInt(NotificationService.kVerseHour) ?? 8,
    minute: prefs.getInt(NotificationService.kVerseMinute) ?? 0,
  );
  bool mulk = prefs.getBool(NotificationService.kMulkEnabled) ?? false;
  TimeOfDay mulkTime = TimeOfDay(
    hour: prefs.getInt(NotificationService.kMulkHour) ?? 22,
    minute: prefs.getInt(NotificationService.kMulkMinute) ?? 0,
  );
  bool kahf = prefs.getBool(NotificationService.kKahfEnabled) ?? false;
  TimeOfDay kahfTime = TimeOfDay(
    hour: prefs.getInt(NotificationService.kKahfHour) ?? 8,
    minute: prefs.getInt(NotificationService.kKahfMinute) ?? 0,
  );
  bool eid = prefs.getBool(NotificationService.kEidEnabled) ?? true;
  int hijri = prefs.getInt(NotificationService.kHijriAdjust) ?? 0;

  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheet) {
          Future<void> toggle(String key, bool value, VoidCallback apply) async {
            if (value) {
              await NotificationService.instance.requestAzanPermissions();
            }
            setSheet(apply);
            await prefs.setBool(key, value);
            await NotificationService.instance.rescheduleAllReminders();
          }

          Widget switchRow(String title, String sub, bool value, ValueChanged<bool> onChanged) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: p.gold.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.gold.withValues(alpha: 0.35), width: 1.0),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
                        Text(sub, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: p.muted)),
                      ],
                    ),
                  ),
                  Switch(value: value, activeThumbColor: p.gold, onChanged: onChanged),
                ],
              ),
            );
          }

          Widget chip(String label, bool selected, VoidCallback onTap) {
            return GestureDetector(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? p.gold.withValues(alpha: 0.22) : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: p.gold.withValues(alpha: selected ? 0.9 : 0.4), width: selected ? 1.6 : 1.0),
                ),
                child: Text(label, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, fontWeight: selected ? FontWeight.bold : FontWeight.normal, color: selected ? p.gold : p.text)),
              ),
            );
          }

          Widget stepButton(IconData icon, VoidCallback onTap) {
            return Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: Ink(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.gold.withValues(alpha: 0.12),
                    border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.2),
                  ),
                  child: Icon(icon, color: p.gold, size: 20),
                ),
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
            child: Container(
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
                          setMedallion(Icons.alarm_rounded, size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_r(lang, 'title'), style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.text)),
                                Text(_r(lang, 'desc'), style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted, height: 1.4)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ---- السحور ----
                      switchRow(_r(lang, 'suhoor'), _r(lang, 'suhoor_sub'), suhoor,
                              (v) => toggle(NotificationService.kSuhoorEnabled, v, () => suhoor = v)),
                      if (suhoor) ...[
                        const SizedBox(height: 10),
                        Text(_r(lang, 'before'), style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12, color: p.muted)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final int m in const [15, 30, 45, 60])
                              chip('$m ${_r(lang, 'min')}', minutes == m, () async {
                                setSheet(() => minutes = m);
                                await prefs.setInt(NotificationService.kSuhoorMinutes, m);
                                await NotificationService.instance.scheduleSuhoor();
                              }),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: textCtrl,
                          maxLength: 80,
                          style: TextStyle(color: p.text, fontSize: 13.5),
                          cursorColor: p.gold,
                          onChanged: (v) async {
                            if (v.trim().isEmpty) {
                              await prefs.remove(NotificationService.kSuhoorText);
                            } else {
                              await prefs.setString(NotificationService.kSuhoorText, v.trim());
                            }
                          },
                          decoration: InputDecoration(
                            hintText: _r(lang, 'suhoor_hint'),
                            hintStyle: TextStyle(color: p.muted),
                            filled: true,
                            fillColor: p.gold.withValues(alpha: 0.08),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.gold.withValues(alpha: 0.4))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.gold.withValues(alpha: 0.4))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.gold, width: 1.6)),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // ---- الأذكار ----
                      switchRow(_r(lang, 'adhkar'), _r(lang, 'adhkar_sub'), adhkar,
                              (v) => toggle(NotificationService.kAdhkarEnabled, v, () => adhkar = v)),
                      const SizedBox(height: 12),

                      // ---- آية اليوم ----
                      switchRow(_r(lang, 'verse'), _r(lang, 'verse_sub'), verse,
                              (v) => toggle(NotificationService.kVerseEnabled, v, () => verse = v)),
                      if (verse) ...[
                        const SizedBox(height: 10),
                        setPickerField(
                          p,
                          label: _r(lang, 'verse_time'),
                          value: verseTime.format(sheetContext),
                          icon: Icons.schedule_rounded,
                          onTap: () async {
                            final TimeOfDay? picked =
                            await showTimePicker(context: sheetContext, initialTime: verseTime);
                            if (picked == null) return;
                            setSheet(() => verseTime = picked);
                            await prefs.setInt(NotificationService.kVerseHour, picked.hour);
                            await prefs.setInt(NotificationService.kVerseMinute, picked.minute);
                            await NotificationService.instance.scheduleDailyVerse();
                          },
                        ),
                      ],
                      const SizedBox(height: 12),

                      // ---- سورة الملك ----
                      switchRow(_r(lang, 'mulk'), _r(lang, 'mulk_sub'), mulk,
                              (v) => toggle(NotificationService.kMulkEnabled, v, () => mulk = v)),
                      if (mulk) ...[
                        const SizedBox(height: 10),
                        setPickerField(
                          p,
                          label: _r(lang, 'wird_time'),
                          value: mulkTime.format(sheetContext),
                          icon: Icons.schedule_rounded,
                          onTap: () async {
                            final TimeOfDay? picked =
                            await showTimePicker(context: sheetContext, initialTime: mulkTime);
                            if (picked == null) return;
                            setSheet(() => mulkTime = picked);
                            await prefs.setInt(NotificationService.kMulkHour, picked.hour);
                            await prefs.setInt(NotificationService.kMulkMinute, picked.minute);
                            await NotificationService.instance.scheduleMulk();
                          },
                        ),
                      ],
                      const SizedBox(height: 12),

                      // ---- سورة الكهف ----
                      switchRow(_r(lang, 'kahf'), _r(lang, 'kahf_sub'), kahf,
                              (v) => toggle(NotificationService.kKahfEnabled, v, () => kahf = v)),
                      if (kahf) ...[
                        const SizedBox(height: 10),
                        setPickerField(
                          p,
                          label: _r(lang, 'wird_time'),
                          value: kahfTime.format(sheetContext),
                          icon: Icons.schedule_rounded,
                          onTap: () async {
                            final TimeOfDay? picked =
                            await showTimePicker(context: sheetContext, initialTime: kahfTime);
                            if (picked == null) return;
                            setSheet(() => kahfTime = picked);
                            await prefs.setInt(NotificationService.kKahfHour, picked.hour);
                            await prefs.setInt(NotificationService.kKahfMinute, picked.minute);
                            await NotificationService.instance.scheduleKahf();
                          },
                        ),
                      ],
                      const SizedBox(height: 12),

                      // ---- زكاة الفطر والعيد ----
                      switchRow(_r(lang, 'eid'), _r(lang, 'eid_sub'), eid,
                              (v) => toggle(NotificationService.kEidEnabled, v, () => eid = v)),
                      const SizedBox(height: 12),

                      // ---- تصحيح الهجري ----
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: p.gold.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.gold.withValues(alpha: 0.35), width: 1.0),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_r(lang, 'hijri'), style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
                                  Text(_r(lang, 'hijri_sub'), style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11, color: p.muted)),
                                ],
                              ),
                            ),
                            stepButton(Icons.remove_rounded, () async {
                              if (hijri <= -2) return;
                              setSheet(() => hijri--);
                              await NotificationService.instance.setHijriAdjustment(hijri);
                            }),
                            Container(
                              width: 64,
                              alignment: Alignment.center,
                              child: Text(
                                hijri == 0 ? '0' : (hijri > 0 ? '+$hijri' : '$hijri'),
                                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 15, fontWeight: FontWeight.bold, color: p.gold),
                              ),
                            ),
                            stepButton(Icons.add_rounded, () async {
                              if (hijri >= 2) return;
                              setSheet(() => hijri++);
                              await NotificationService.instance.setHijriAdjustment(hijri);
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );

  // تأخير الإتلاف حتى تنتهي حركة إغلاق النافذة (وإلا قد يظهر خطأ controller used after being disposed)
  Future<void>.delayed(const Duration(milliseconds: 600), textCtrl.dispose);
  // لضمان أخذ نص السحور الأخير، وتحديث ما يعرض التاريخ الهجري
  await NotificationService.instance.rescheduleAllReminders();
  await WidgetService.updateAll();
}