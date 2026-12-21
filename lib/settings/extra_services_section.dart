import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'adhan_settings_sheet.dart';
import 'backup_sheet.dart';
import 'package:nour_al_huda/prayer/qibla_screen.dart';
import 'reminders_sheet.dart';
import 'settings_common.dart';
import 'package:nour_al_huda/core/widget_service.dart';

// قسم "الخدمات الإضافية" في الإعدادات: القبلة، الأذان، التذكيرات، وإضافة الويدجت.

const Map<String, Map<String, String>> _extraStrings = {
  'ar': {
    'extra_services': '🕌 خدمات وتفضيلات إضافية',
    'qibla_dir': 'اتجاه القبلة',
    'azan_notif': 'إعدادات الأذان',
    'azan_on': 'مفعّل',
    'azan_off': 'متوقف',
  },
  'en': {
    'extra_services': '🕌 Additional Services & Preferences',
    'qibla_dir': 'Qibla Direction',
    'azan_notif': 'Adhan Permissions & Settings',
    'azan_on': 'On',
    'azan_off': 'Off',
  },
  'fr': {
    'extra_services': '🕌 Services & préférences supplémentaires',
    'qibla_dir': 'Direction Qibla',
    'azan_notif': 'Paramètres Adhan & permissions',
    'azan_on': 'Activé',
    'azan_off': 'Désactivé',
  },
  'hi': {
    'extra_services': '🕌 अतिरिक्त सेवाएं और प्राथमिकताएं',
    'qibla_dir': 'क़िबला दिशा',
    'azan_notif': 'अज़ान अनुमति और सेटिंग्स',
    'azan_on': 'चालू',
    'azan_off': 'बंद',
  },
};

// عنوان زر ويدجت السحور والإفطار بأربع لغات
const Map<String, String> _iftarWidgetTitle = {
  'ar': 'أضف ويدجت السحور والإفطار',
  'en': 'Add Suhoor & Iftar widget',
  'fr': 'Ajouter le widget Suhoor & Iftar',
  'hi': 'सहरी और इफ़्तार विजेट जोड़ें',
};

class ExtraServicesSection extends StatefulWidget {
  final SetPalette p;
  final String lang;
  final String city;
  final List<Map<String, dynamic>> cities;

  const ExtraServicesSection({
    super.key,
    required this.p,
    required this.lang,
    required this.city,
    required this.cities,
  });

  @override
  State<ExtraServicesSection> createState() => _ExtraServicesSectionState();
}

class _ExtraServicesSectionState extends State<ExtraServicesSection> {
  bool _adhanEnabled = true;

  Map<String, String> get _t => _extraStrings[widget.lang] ?? _extraStrings['ar']!;

  @override
  void initState() {
    super.initState();
    _loadAdhanState();
  }

  Future<void> _loadAdhanState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool v = prefs.getBool('azan_notifications_enabled') ?? true;
    if (mounted) setState(() => _adhanEnabled = v);
  }

  void _openQibla() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const QiblaScreen()));
  }

  Future<void> _openAdhan() async {
    final bool enabled = await showAdhanSettingsSheet(
      context,
      lang: widget.lang,
      p: widget.p,
      city: widget.city,
      cities: widget.cities,
    );
    if (mounted) setState(() => _adhanEnabled = enabled);
  }

  Future<void> _openReminders() async {
    await showRemindersSheet(context, lang: widget.lang, p: widget.p);
  }

  Future<void> _openBackup() async {
    await showBackupSheet(context, lang: widget.lang, p: widget.p);
  }

  @override
  Widget build(BuildContext context) {
    final SetPalette p = widget.p;
    final bool ar = widget.lang == 'ar';
    return setSection(
      p,
      Icons.mosque_rounded,
      setClean(_t['extra_services']!),
      Column(
        children: [
          setActionTile(p, icon: Icons.explore_rounded, title: _t['qibla_dir']!, onTap: _openQibla),
          const SizedBox(height: 8),
          setActionTile(
            p,
            icon: Icons.notifications_active_rounded,
            title: _t['azan_notif']!,
            status: _adhanEnabled ? _t['azan_on'] : _t['azan_off'],
            statusColor: _adhanEnabled ? const Color(0xFF2E9E57) : const Color(0xFFD64545),
            onTap: _openAdhan,
          ),
          const SizedBox(height: 8),
          setActionTile(p, icon: Icons.alarm_rounded, title: remindersTitle(widget.lang), onTap: _openReminders),
          const SizedBox(height: 8),
          setActionTile(p, icon: Icons.backup_rounded, title: backupTitle(widget.lang), onTap: _openBackup),
          const SizedBox(height: 8),
          setActionTile(p, icon: Icons.widgets_rounded, title: ar ? '\u0623\u0636\u0641 \u0648\u064A\u062F\u062C\u062A \u0627\u0644\u0635\u0644\u0627\u0629' : 'Add prayer widget', onTap: WidgetService.pinPrayerWidget),
          const SizedBox(height: 8),
          setActionTile(p, icon: Icons.add_to_home_screen_rounded, title: ar ? '\u0623\u0636\u0641 \u0648\u064A\u062F\u062C\u062A \u0627\u0644\u0623\u0630\u0643\u0627\u0631' : 'Add azkar widget', onTap: WidgetService.pinAzkarWidget),
          const SizedBox(height: 8),
          setActionTile(p, icon: Icons.nightlight_round, title: _iftarWidgetTitle[widget.lang] ?? _iftarWidgetTitle['ar']!, onTap: WidgetService.pinIftarWidget),
        ],
      ),
    );
  }
}