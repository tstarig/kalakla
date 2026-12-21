import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nour_al_huda/core/notification_service.dart';
import 'settings_common.dart';

// نافذة "إدارة الأذان والتنبيهات": مفتاح التفعيل + فحص الأذونات + تجربة الأذان.

const Map<String, Map<String, String>> _adhanStrings = {
  'ar': {
    'azan_title': 'إدارة الأذان والتنبيهات',
    'azan_desc': 'التحكم بتفعيل أوقات الصلاة والأذان عبر إشعارات النظام.',
    'enable_azan_notif': 'تفعيل إشعارات وأصوات الأذان',
    'perm_notif': 'إشعارات التطبيق',
    'perm_exact': 'المنبّهات والتذكيرات (لدقة وقت الأذان)',
    'perm_ok': 'مُفعَّل',
    'perm_missing': 'غير مُفعَّل',
    'perm_fix': 'تفعيل',
    'perm_refresh': 'تحديث الحالة',
    'azan_test': 'تجربة الأذان بعد دقيقة',
    'azan_test_set': 'تمت جدولة إشعار تجريبي بعد دقيقة',
    'modes_title': 'تنبيه كل صلاة',
    'modes_desc': 'اختر لكل صلاة: أذان كامل، أو تنبيه بنغمة قصيرة، أو إشعار صامت، أو إيقاف',
    'mode_adhan': 'أذان',
    'mode_alert': 'تنبيه',
    'mode_silent': 'صامت',
    'mode_off': 'متوقف',
    'p0': 'الفجر',
    'p1': 'الظهر',
    'p2': 'العصر',
    'p3': 'المغرب',
    'p4': 'العشاء',
    'battery_tip': 'إن تأخر الأذان أو لم يرنّ: فعّل «المنبّهات والتذكيرات»، واجعل بطارية التطبيق «بلا قيود»، وفعّل «التشغيل التلقائي» من إعدادات الهاتف.',
  },
  'en': {
    'azan_title': 'Adhan & Notifications Management',
    'azan_desc': 'Control prayer times and adhan system notifications.',
    'enable_azan_notif': 'Enable Adhan Sounds & Notifications',
    'perm_notif': 'App notifications',
    'perm_exact': 'Alarms & reminders (for exact Adhan time)',
    'perm_ok': 'Granted',
    'perm_missing': 'Not granted',
    'perm_fix': 'Enable',
    'perm_refresh': 'Refresh status',
    'azan_test': 'Test Adhan in one minute',
    'azan_test_set': 'Test alert scheduled in one minute',
    'modes_title': 'Alert for each prayer',
    'modes_desc': 'Choose per prayer: full Adhan, a short alert tone, a silent notification, or off',
    'mode_adhan': 'Adhan',
    'mode_alert': 'Alert',
    'mode_silent': 'Silent',
    'mode_off': 'Off',
    'p0': 'Fajr',
    'p1': 'Dhuhr',
    'p2': 'Asr',
    'p3': 'Maghrib',
    'p4': 'Isha',
    'battery_tip': 'If the Adhan is late or silent: enable “Alarms & reminders”, set the app battery to “Unrestricted”, and allow auto-start in your phone settings.',
  },
  'fr': {
    'azan_title': 'Gestion des Adhans & Notifications',
    'azan_desc': 'Contrôler les horaires de prière et les notifications.',
    'enable_azan_notif': 'Activer les sons et notifications de l\'Adhan',
    'perm_notif': 'Notifications de l\'application',
    'perm_exact': 'Alarmes et rappels (pour l\'heure exacte de l\'Adhan)',
    'perm_ok': 'Accordée',
    'perm_missing': 'Non accordée',
    'perm_fix': 'Activer',
    'perm_refresh': 'Actualiser',
    'azan_test': 'Tester l\'Adhan dans une minute',
    'azan_test_set': 'Alerte de test programmée dans une minute',
    'modes_title': 'Alerte pour chaque prière',
    'modes_desc': 'Choisissez pour chaque prière : Adhan complet, alerte courte, notification silencieuse ou désactivé',
    'mode_adhan': 'Adhan',
    'mode_alert': 'Alerte',
    'mode_silent': 'Silencieux',
    'mode_off': 'Désactivé',
    'p0': 'Fajr',
    'p1': 'Dhuhr',
    'p2': 'Asr',
    'p3': 'Maghrib',
    'p4': 'Icha',
    'battery_tip': 'Si l\'Adhan est en retard ou silencieux : activez « Alarmes et rappels », réglez la batterie de l\'application sur « Sans restriction » et autorisez le démarrage automatique dans les réglages du téléphone.',
  },
  'hi': {
    'azan_title': 'अज़ान और सूचना प्रबंधन',
    'azan_desc': 'सिस्टम सूचनाओं के माध्यम से प्रार्थना के समय को नियंत्रित करें।',
    'enable_azan_notif': 'अज़ान ध्वनि और सूचनाएं सक्षम करें',
    'perm_notif': 'ऐप सूचनाएं',
    'perm_exact': 'अलार्म और रिमाइंडर (सटीक अज़ान समय के लिए)',
    'perm_ok': 'अनुमति मिली',
    'perm_missing': 'अनुमति नहीं',
    'perm_fix': 'चालू करें',
    'perm_refresh': 'स्थिति ताज़ा करें',
    'azan_test': 'एक मिनट बाद अज़ान का परीक्षण',
    'azan_test_set': 'एक मिनट में परीक्षण अलर्ट निर्धारित',
    'modes_title': 'हर नमाज़ का अलर्ट',
    'modes_desc': 'हर नमाज़ के लिए चुनें: पूरी अज़ान, छोटी अलर्ट ध्वनि, मौन सूचना या बंद',
    'mode_adhan': 'अज़ान',
    'mode_alert': 'अलर्ट',
    'mode_silent': 'मौन',
    'mode_off': 'बंद',
    'p0': 'फ़ज्र',
    'p1': 'ज़ुहर',
    'p2': 'असर',
    'p3': 'मग़रिब',
    'p4': 'इशा',
    'battery_tip': 'अज़ान देर से या बिना आवाज़ आए तो: “अलार्म और रिमाइंडर” चालू करें, ऐप की बैटरी “बिना प्रतिबंध” रखें और फ़ोन सेटिंग्स में ऑटो-स्टार्ट की अनुमति दें।',
  },
};

/// يفتح نافذة الأذان ويعيد حالة تفعيل الأذان عند إغلاقها (لتحديث الشارة في الإعدادات).
Future<bool> showAdhanSettingsSheet(
    BuildContext context, {
      required String lang,
      required SetPalette p,
      required String city,
      required List<Map<String, dynamic>> cities,
    }) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final bool enabled = prefs.getBool('azan_notifications_enabled') ?? true;

  // نطلب إذن الإشعارات عند فتح هذه الشاشة بالذات (توقيت متوقع للمستخدم)
  if (enabled) {
    await NotificationService.instance.requestAzanPermissions();
  }

  if (!context.mounted) return enabled;
  final BuildContext screenContext = context;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) => _AdhanSheet(
      lang: lang,
      p: p,
      city: city,
      cities: cities,
      prefs: prefs,
      initialEnabled: enabled,
      screenContext: screenContext,
    ),
  );

  return prefs.getBool('azan_notifications_enabled') ?? true;
}

class _AdhanSheet extends StatefulWidget {
  final String lang;
  final SetPalette p;
  final String city;
  final List<Map<String, dynamic>> cities;
  final SharedPreferences prefs;
  final bool initialEnabled;
  final BuildContext screenContext;

  const _AdhanSheet({
    required this.lang,
    required this.p,
    required this.city,
    required this.cities,
    required this.prefs,
    required this.initialEnabled,
    required this.screenContext,
  });

  @override
  State<_AdhanSheet> createState() => _AdhanSheetState();
}

class _AdhanSheetState extends State<_AdhanSheet> with WidgetsBindingObserver {
  late bool _enabled = widget.initialEnabled;
  // وضع التنبيه لكل صلاة (الفجر..العشاء): adhan | alert | silent | off
  late final List<String> _modes = List<String>.generate(
    5,
    (int i) => widget.prefs.getString(NotificationService.prayerModeKey(i)) ?? 'adhan',
  );
  bool notifOk = true;
  bool exactOk = true;

  Map<String, String> get _t => _adhanStrings[widget.lang] ?? _adhanStrings['ar']!;
  SetPalette get p => widget.p;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // عند العودة من إعدادات النظام نعيد فحص الأذونات
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refresh();
    }
  }

  Future<void> refresh() async {
    final bool n = await NotificationService.instance.areNotificationsEnabled();
    final bool e = await NotificationService.instance.canScheduleExactAlarms();
    if (!mounted) return;
    setState(() {
      notifOk = n;
      exactOk = e;
    });
  }

  Future<void> _rescheduleAll() async {
    final Map<String, dynamic> cityData = widget.cities.firstWhere(
          (c) => c['city'] == widget.city,
      orElse: () => <String, dynamic>{},
    );
    final double lat = cityData.isNotEmpty ? (double.tryParse(cityData['lat'].toString()) ?? 24.7136) : 24.7136;
    final double lng = cityData.isNotEmpty ? (double.tryParse(cityData['lng'].toString()) ?? 46.6753) : 46.6753;
    await NotificationService.instance.scheduleAllPrayers(city: widget.city, lat: lat, lng: lng);
  }

  Future<void> _setMode(int index, String mode) async {
    setState(() => _modes[index] = mode);
    await widget.prefs.setString(NotificationService.prayerModeKey(index), mode);
    await _rescheduleAll();
  }

  Widget _modeChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? p.gold.withValues(alpha: 0.22) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.gold.withValues(alpha: selected ? 0.9 : 0.4), width: selected ? 1.6 : 1.0),
        ),
        child: Text(
          label,
          style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, fontWeight: selected ? FontWeight.bold : FontWeight.normal, color: selected ? p.gold : p.text),
        ),
      ),
    );
  }

  // قسم "تنبيه كل صلاة"
  List<Widget> _buildModes() {
    const List<String> ids = ['adhan', 'alert', 'silent', 'off'];
    return [
      Text(_t['modes_title']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14.5, fontWeight: FontWeight.bold, color: p.text)),
      const SizedBox(height: 2),
      Text(_t['modes_desc']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted, height: 1.45)),
      const SizedBox(height: 8),
      for (int i = 0; i < 5; i++)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: p.gold.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.gold.withValues(alpha: 0.35), width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_t['p$i']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final String m in ids) _modeChip(_t['mode_$m']!, _modes[i] == m, () => _setMode(i, m)),
                ],
              ),
            ],
          ),
        ),
      const SizedBox(height: 6),
    ];
  }

  Widget _permRow(String label, bool ok, VoidCallback onFix) {
    final Color statusColor = ok ? const Color(0xFF2E9E57) : const Color(0xFFD64545);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withValues(alpha: 0.4), width: 1.0),
      ),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle_rounded : Icons.error_rounded, color: statusColor, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13, fontWeight: FontWeight.bold, color: p.text)),
                Text(
                  ok ? _t['perm_ok']! : _t['perm_missing']!,
                  style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: statusColor, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          if (!ok)
            TextButton(
              onPressed: onFix,
              style: TextButton.styleFrom(foregroundColor: p.gold),
              child: Text(_t['perm_fix']!, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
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
                  setMedallion(Icons.notifications_active_rounded, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_t['azan_title']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.text)),
                        Text(_t['azan_desc']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted, height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: p.gold.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.gold.withValues(alpha: 0.35), width: 1.0),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(_t['enable_azan_notif']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
                    ),
                    Switch(
                      value: _enabled,
                      activeThumbColor: p.gold,
                      onChanged: (val) async {
                        if (val) {
                          await NotificationService.instance.requestAzanPermissions();
                        }

                        if (mounted) setState(() => _enabled = val);
                        await widget.prefs.setBool('azan_notifications_enabled', val);

                        // الحفظ والتنفيذ التلقائي فور تغيير حالة المفتاح
                        if (val) {
                          final Map<String, dynamic> cityData = widget.cities.firstWhere(
                                (c) => c['city'] == widget.city,
                            orElse: () => <String, dynamic>{},
                          );

                          final double lat = cityData.isNotEmpty
                              ? (double.tryParse(cityData['lat'].toString()) ?? 24.7136)
                              : 24.7136;
                          final double lng = cityData.isNotEmpty
                              ? (double.tryParse(cityData['lng'].toString()) ?? 46.6753)
                              : 46.6753;

                          await NotificationService.instance.scheduleAllPrayers(
                            city: widget.city,
                            lat: lat,
                            lng: lng,
                          );
                        } else {
                          await NotificationService.instance.cancelAll();
                          await NotificationService.instance.rescheduleAllReminders();
                        }
                        refresh();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (_enabled) ..._buildModes(),
              _permRow(_t['perm_notif']!, notifOk, () async {
                await NotificationService.instance.requestAzanPermissions();
                refresh();
              }),
              _permRow(_t['perm_exact']!, exactOk, () async {
                await NotificationService.instance.openExactAlarmSettings();
                refresh();
              }),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: refresh,
                  style: TextButton.styleFrom(foregroundColor: p.gold),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(_t['perm_refresh']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                ),
              ),
              const SizedBox(height: 4),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () async {
                    await NotificationService.instance.testNotification();
                    if (!widget.screenContext.mounted) return;
                    ScaffoldMessenger.of(widget.screenContext).showSnackBar(
                      SnackBar(content: Text(_t['azan_test_set']!), backgroundColor: Colors.green),
                    );
                  },
                  child: Ink(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: p.gold.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_circle_outline_rounded, color: p.gold, size: 22),
                        const SizedBox(width: 8),
                        Text(_t['azan_test']!, style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.gold.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.battery_alert_rounded, color: p.gold, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _t['battery_tip']!,
                        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 11.5, color: p.muted, height: 1.55),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}