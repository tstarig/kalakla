import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nour_al_huda/core/db_helper.dart';
import 'package:nour_al_huda/main.dart';
import 'package:nour_al_huda/settings/sources_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nour_al_huda/core/app_localizations.dart';
import 'package:nour_al_huda/core/widget_service.dart';
import 'extra_services_section.dart';
import 'help_sheet.dart';
import 'settings_common.dart';
import 'tafsir_settings.dart';

import 'package:nour_al_huda/home/home_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<Map<String, dynamic>> _allCities = [];
  List<String> _countries = [];
  List<String> _citiesInSelectedCountry = [];

  String selectedCountry = "Saudi Arabia";
  String selectedCity = "Riyadh";
  String _selectedLanguage = 'ar';
  String _selectedTheme = 'classic';
  String _selectedTafseer = 'muyassar';


  Color primaryColor = const Color(0xFF8D6E63);
  Color backgroundColor = const Color(0xFFFDF5E6);
  Color shadowColor = const Color(0xFF5D4037);

  SetPalette get _pal => SetPalette.of(_selectedTheme);

  static const Map<String, Map<String, String>> _settingsDict = {
    'ar': {
      'azan_sub': 'تفعيل وصلاحيات الأذان',
      'save_close': 'حفظ وإغلاق',
      'sources_title': 'المصادر والشكر',
      'pick_search': 'ابحث...',
      'country': 'الدولة',
      'city': 'المدينة',
      'dedication_title': 'إهداء',
      'dedication_body': 'هذا التطبيق صدقة جارية عن روح أمي الغالية،\nرحمها الله وأسكنها فسيح جناته.\nولا تنسوها من صالح دعائكم.',
      'dedication_dua': 'اللَّهُمَّ اغْفِرْ لَهَا وَارْحَمْهَا وَعَافِهَا وَاعْفُ عَنْهَا',
    },
    'en': {
      'azan_sub': 'Adhan Permissions & Activation',
      'save_close': 'Save & Close',
      'sources_title': 'Sources & Credits',
      'pick_search': 'Search...',
      'country': 'Country',
      'city': 'City',
      'dedication_title': 'Dedication',
      'dedication_body': 'This app is an ongoing charity (Sadaqah Jariyah) for the soul of my beloved mother.\nMay Allah have mercy on her and grant her the vastness of Paradise.\nPlease remember her in your prayers.',
      'dedication_dua': 'اللَّهُمَّ اغْفِرْ لَهَا وَارْحَمْهَا وَعَافِهَا وَاعْفُ عَنْهَا',
    },
    'fr': {
      'azan_sub': 'Permissions & Activation',
      'save_close': 'Enregistrer & fermer',
      'sources_title': 'Sources et remerciements',
      'pick_search': 'Rechercher...',
      'country': 'Pays',
      'city': 'Ville',
      'dedication_title': 'Dédicace',
      'dedication_body': 'Cette application est une aumône continue (Sadaqa Jariya) pour l’âme de ma mère bien-aimée.\nQu’Allah lui accorde Sa miséricorde et l’accueille dans Son vaste Paradis.\nN’oubliez pas de l’inclure dans vos invocations.',
      'dedication_dua': 'اللَّهُمَّ اغْفِرْ لَهَا وَارْحَمْهَا وَعَافِهَا وَاعْفُ عَنْهَا',
    },
    'hi': {
      'azan_sub': 'अज़ान अनुमति और सक्रियण',
      'save_close': 'सहेजें और बंद करें',
      'sources_title': 'स्रोत और आभार',
      'pick_search': 'खोजें...',
      'country': 'देश',
      'city': 'शहर',
      'dedication_title': 'समर्पण',
      'dedication_body': 'यह ऐप मेरी प्यारी माँ की रूह के लिए सदक़ा-ए-जारिया है।\nअल्लाह उन पर रहम फ़रमाए और उन्हें जन्नत में आला मक़ाम दे।\nउन्हें अपनी दुआओं में याद रखिएगा।',
      'dedication_dua': 'اللَّهُمَّ اغْفِرْ لَهَا وَارْحَمْهَا وَعَافِهَا وَاعْفُ عَنْهَا',
    },
  };

  Map<String, String> get _t => _settingsDict[_selectedLanguage] ?? _settingsDict['ar']!;


  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadCities();
  }


  // ===========================================================================
  // 🌟 التصميم الجديد
  // ===========================================================================


  // ظهور متدرج لعناصر الشاشة
  Widget _entry(int index, Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (context, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: c),
      ),
      child: child,
    );
  }


  Widget _ornamentDivider(SetPalette p) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1.3,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.0), p.gold.withValues(alpha: 0.8)]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 20, color: p.gold, height: 1.0)),
        ),
        Expanded(
          child: Container(
            height: 1.3,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.8), p.gold.withValues(alpha: 0.0)]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(SetPalette p, AppLocalizations? localization) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pop(context),
                  child: Ink(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [p.tileA, p.tileB]),
                      border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.3),
                    ),
                    child: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: p.gold),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ).createShader(bounds),
                    child: Text(
                      localization?.translate('settings') ?? "الإعدادات",
                      style: const TextStyle(
                        fontFamily: 'Zakhrfa',
                        fontSize: 30,
                        color: Colors.white,
                        shadows: [Shadow(color: Color(0x55000000), offset: Offset(0, 2), blurRadius: 3)],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 44),
            ],
          ),
          const SizedBox(height: 4),
          _ornamentDivider(p),
        ],
      ),
    );
  }


  // نافذة اختيار مع بحث (للدول والمدن)
  Future<void> _showPicker({
    required String title,
    required List<String> items,
    required String current,
    required ValueChanged<String> onSelected,
  }) async {
    final SetPalette p = _pal;
    String query = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            final String q = query.trim().toLowerCase();
            final List<String> filtered =
            q.isEmpty ? items : items.where((e) => e.toLowerCase().contains(q)).toList();

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(sheetContext).size.height * 0.72,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border(top: BorderSide(color: p.gold.withValues(alpha: 0.7), width: 1.6)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(color: p.gold.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(4)),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: p.text),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close_rounded, color: p.muted),
                            onPressed: () => Navigator.pop(sheetContext),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        onChanged: (v) => setSheet(() => query = v),
                        style: TextStyle(color: p.text, fontSize: 14),
                        cursorColor: p.gold,
                        decoration: InputDecoration(
                          hintText: _t['pick_search'],
                          hintStyle: TextStyle(color: p.muted),
                          prefixIcon: Icon(Icons.search_rounded, color: p.gold),
                          filled: true,
                          fillColor: p.gold.withValues(alpha: 0.08),
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.gold.withValues(alpha: 0.4))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.gold.withValues(alpha: 0.4))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.gold, width: 1.6)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final String item = filtered[index];
                          final bool selected = item == current;
                          return ListTile(
                            dense: true,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            tileColor: selected ? p.gold.withValues(alpha: 0.14) : null,
                            title: Text(
                              item,
                              style: TextStyle(
                                fontFamily: 'KSARegularBold',
                                fontSize: 14.5,
                                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                                color: selected ? p.gold : p.text,
                              ),
                            ),
                            trailing: selected ? Icon(Icons.check_circle_rounded, color: p.gold, size: 20) : null,
                            onTap: () {
                              Navigator.pop(sheetContext);
                              onSelected(item);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }


  // بطاقة الإهداء
  Widget _buildDedicationCard(SetPalette p) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.3),
      ),
      child: Column(
        children: [
          Icon(Icons.auto_awesome_rounded, color: p.gold, size: 22),
          const SizedBox(height: 6),
          Text(
            _t['dedication_title']!,
            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 16, fontWeight: FontWeight.bold, color: p.gold),
          ),
          const SizedBox(height: 8),
          Container(height: 1, width: 80, color: p.gold.withValues(alpha: 0.4)),
          const SizedBox(height: 10),
          Text(
            _t['dedication_body']!,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, height: 1.9, color: p.text),
          ),
          const SizedBox(height: 10),
          Text(
            _t['dedication_dua']!,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 19, height: 1.9, color: p.gold),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationBody(SetPalette p) {
    return Column(
      children: [
        setPickerField(
          p,
          label: _t['country']!,
          value: selectedCountry,
          icon: Icons.public_rounded,
          onTap: () => _showPicker(
            title: _t['country']!,
            items: _countries,
            current: selectedCountry,
            onSelected: (val) => _updateCitiesForCountry(val),
          ),
        ),
        const SizedBox(height: 10),
        setPickerField(
          p,
          label: _t['city']!,
          value: selectedCity,
          icon: Icons.location_city_rounded,
          onTap: () => _showPicker(
            title: _t['city']!,
            items: _citiesInSelectedCountry,
            current: selectedCity,
            onSelected: (val) => setState(() => selectedCity = val),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageBody(SetPalette p) {
    const List<(String, String)> langs = [
      ('ar', 'العربية'),
      ('en', 'English'),
      ('fr', 'Français'),
      ('hi', 'हिन्दी'),
    ];
    return setChoiceGrid(p, langs, _selectedLanguage, (String id) {
      setState(() => _selectedLanguage = id);
      NourAlHudaApp.setLocale(context, Locale(id));
    });
  }

  Widget _buildThemeBody(SetPalette p, AppLocalizations? localization) {
    final List<(String, String, List<Color>)> themes = [
      ('classic', localization?.translate('theme_classic') ?? "الخشبي الكلاسيكي", const [Color(0xFF4E3B33), Color(0xFFB88426)]),
      ('dark', localization?.translate('theme_dark') ?? "الليلي الداكن", const [Color(0xFF1A1A1A), Color(0xFFD4B24C)]),
      ('green', localization?.translate('theme_green') ?? "الأخضر الهادئ", const [Color(0xFF1F6B27), Color(0xFFA8E6C4)]),
      ('colorful', localization?.translate('theme_colorful') ?? "الملون الحيوي", const [Color(0xFF1E3A8A), Color(0xFFFFD166)]),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (String, String, List<Color>) t in themes)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _themeTile(p, t.$1, t.$2, t.$3),
            ),
          ),
      ],
    );
  }

  Widget _themeTile(SetPalette p, String id, String name, List<Color> colors) {
    final bool selected = _selectedTheme == id;
    return GestureDetector(
      onTap: () => _updateThemeColors(id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
        decoration: BoxDecoration(
          color: selected ? p.gold.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.gold.withValues(alpha: selected ? 0.9 : 0.25), width: selected ? 1.6 : 1.0),
        ),
        child: Column(
          children: [
            SizedBox(
              width: 50,
              height: 50,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                      border: Border.all(color: p.gold.withValues(alpha: 0.8), width: 1.4),
                    ),
                  ),
                  if (selected)
                    const Icon(Icons.check_circle_rounded, color: Colors.white, size: 24, shadows: [Shadow(color: Colors.black54, blurRadius: 4)]),
                ],
              ),
            ),
            const SizedBox(height: 7),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'KSARegularBold',
                fontSize: 11,
                height: 1.25,
                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                color: selected ? p.gold : p.text,
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildSaveButton(SetPalette p, String text) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _saveAllSettings,
        child: Ink(
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B), Color(0xFF8B6508)]),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: p.gold.withValues(alpha: 0.35), offset: const Offset(0, 5), blurRadius: 12)],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded, color: kSetOnGold, size: 24),
                const SizedBox(width: 8),
                Text(
                  text,
                  style: const TextStyle(fontFamily: 'KSARegularBold', fontSize: 17, fontWeight: FontWeight.bold, color: kSetOnGold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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

  void _shareAppWithHeart() async {
    final Map<String, String> shareMessages = {
      'ar': "✨ تطبيق (نور الهدى) رفيقك اليومي للذكر والقرآن ومواقيت الصلاة.\nحمل التطبيق الآن:\nhttps://play.google.com/store/apps/details?id=com.nour.alhuda.app",
      'en': "✨ Nour Al-Huda app is your daily companion for Zikr, Quran, and prayer times.\nDownload the app now:\nhttps://play.google.com/store/apps/details?id=com.nour.alhuda.app",
      'fr': "✨ L'application Nour Al-Huda est votre compagnon quotidien pour le Zikr, le Coran et les heures de prière.\nTéléchargez l'application :\nhttps://play.google.com/store/apps/details?id=com.nour.alhuda.app",
      'hi': "✨ नूर अल-हुदा ऐप ज़िक्र, कुरान और नमाज़ के समय के लिए आपका दैनिक साथी है।\nअब ऐप डाउनलोड करें:\nhttps://play.google.com/store/apps/details?id=com.nour.alhuda.app",
    };
    final String message = shareMessages[_selectedLanguage] ?? shareMessages['ar']!;
    final String encodedText = Uri.encodeComponent(message);
    final Uri whatsappUrl = Uri.parse("whatsapp://send?text=$encodedText");
    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl);
      } else {
        await launchUrl(Uri.parse("https://api.whatsapp.com/send?text=$encodedText"), mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint("خطأ في المشاركة: $e");
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedLanguage = prefs.getString('selected_language') ?? 'ar';
      selectedCountry = prefs.getString('country') ?? 'Saudi Arabia';
      selectedCity = prefs.getString('city') ?? 'Riyadh';
      _selectedTheme = prefs.getString('app_theme') ?? 'classic';
      String loadedTafseer = prefs.getString('selected_tafseer') ?? 'muyassar';
      _selectedTafseer = QuranDbHelper.tafseerBooks.any((TafseerBook b) => b.id == loadedTafseer) ? loadedTafseer : 'muyassar';
      _updateThemeColors(_selectedTheme);
    });
  }

  void _updateThemeColors(String theme) {
    setState(() {
      _selectedTheme = theme;
      if (theme == 'dark') {
        backgroundColor = const Color(0xFF121212);
        primaryColor = const Color(0xFFCFB53B);
        shadowColor = const Color(0xFF333333);
      } else if (theme == 'green') {
        backgroundColor = const Color(0xFFDCEFE2);
        primaryColor = const Color(0xFF2E7D32);
        shadowColor = const Color(0xFF1B5E20);
      } else if (theme == 'colorful') {
        backgroundColor = const Color(0xFF0F172A); // خلفية كحلية جذابة للثيم الملون
        primaryColor = const Color(0xFF00E5FF);     // سماوي مضيء
        shadowColor = const Color(0xFF1E3A8A);
      } else {
        backgroundColor = const Color(0xFFFDF5E6);
        primaryColor = const Color(0xFF8D6E63);
        shadowColor = const Color(0xFF5D4037);
      }
    });
  }

  Future<void> _loadCities() async {
    final List<Map<String, dynamic>> dbCities = await QuranDbHelper.getAllCities();
    if (mounted) {
      setState(() {
        if (dbCities.isNotEmpty) {
          _allCities = dbCities;
          _countries = _allCities.map((e) => e['country'].toString()).toSet().toList();
          _updateCitiesForCountry(selectedCountry, initialize: true);
        } else {
          _allCities = [{"city": "Riyadh", "country": "Saudi Arabia", "lat": 24.7136, "lng": 46.6753}];
          _countries = ["Saudi Arabia"];
          _citiesInSelectedCountry = ["Riyadh"];
        }
      });
    }
  }

  void _updateCitiesForCountry(String country, {bool initialize = false}) {
    setState(() {
      selectedCountry = country;
      _citiesInSelectedCountry = _allCities
          .where((e) => e['country'] == country)
          .map((e) => e['city'].toString())
          .toList();

      if (_citiesInSelectedCountry.isNotEmpty) {
        if (initialize) {
          SharedPreferences.getInstance().then((prefs) {
            String savedCity = prefs.getString('city') ?? 'Riyadh';

            if (_citiesInSelectedCountry.contains(savedCity)) {
              setState(() => selectedCity = savedCity);
            } else if (_citiesInSelectedCountry.contains('Riyadh')) {
              setState(() => selectedCity = 'Riyadh');
            } else {
              setState(() => selectedCity = _citiesInSelectedCountry.first);
            }
          });
        } else {
          selectedCity = (_citiesInSelectedCountry.contains('Riyadh') && country == 'Saudi Arabia')
              ? 'Riyadh'
              : _citiesInSelectedCountry.first;
        }
      } else {
        selectedCity = '';
      }
    });
  }

  Future<void> _saveAllSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', _selectedLanguage);
    await prefs.setString('app_theme', _selectedTheme);
    await prefs.setString('country', selectedCountry);
    await prefs.setString('city', selectedCity);
    await prefs.setString('selectedCity', selectedCity);
    await prefs.setString('selected_tafseer', _selectedTafseer);

    final Map<String, dynamic> cityData = _allCities.firstWhere(
          (c) => c['city'] == selectedCity,
      orElse: () => <String, dynamic>{},
    );

    if (cityData.isNotEmpty) {
      double lat = double.tryParse(cityData['lat'].toString()) ?? 24.7136;
      double lng = double.tryParse(cityData['lng'].toString()) ?? 46.6753;
      await prefs.setDouble('latitude', lat);
      await prefs.setDouble('longitude', lng);
    }

    await WidgetService.updateAll();

    if (!mounted) return;
    NourAlHudaApp.setLocale(context, Locale(_selectedLanguage));
    NourAlHudaApp.setTheme(context, _selectedTheme);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(localizationMessage(context)), backgroundColor: Colors.green),
    );

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
    );
  }

  String localizationMessage(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return localization?.translate('settings_saved_success') ?? "✅ تم حفظ الإعدادات وتحديث التطبيق بنجاح";
  }


  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final SetPalette p = _pal;

    final List<Widget> sections = [
      setSection(p, Icons.public_rounded, setClean(localization?.translate('location_section') ?? "الدولة والموقع"), _buildLocationBody(p)),
      setSection(p, Icons.translate_rounded, setClean(localization?.translate('app_language') ?? "لغة التطبيق"), _buildLanguageBody(p)),
      setSection(p, Icons.palette_rounded, setClean(localization?.translate('theme_section') ?? "مظهر وثيم التطبيق"), _buildThemeBody(p, localization)),
      setSection(p, Icons.auto_stories_rounded, setClean(localization?.translate('tafsir_section') ?? "التفسير الافتراضي والتحميل أوفلاين"), TafsirSettingsBody(
        p: p,
        lang: _selectedLanguage,
        selectedId: _selectedTafseer,
        onSelect: (String id) => setState(() => _selectedTafseer = id),
      )),
      ExtraServicesSection(
        p: p,
        lang: _selectedLanguage,
        city: selectedCity,
        cities: _allCities,
      ),
      setSection(
        p,
        Icons.support_agent_rounded,
        setClean(localization?.translate('support_section') ?? "التواصل والدعم"),
        Column(
          children: [
            setActionTile(p, icon: Icons.help_outline_rounded, title: localization?.translate('help_guide_title') ?? "دليل الاستخدام", onTap: () => showHelpSheet(context, lang: _selectedLanguage, p: p)),
            const SizedBox(height: 8),
            setActionTile(p, icon: Icons.share_rounded, title: localization?.translate('share_app_title') ?? "مشاركة التطبيق", onTap: _shareAppWithHeart),
            const SizedBox(height: 8),
            setActionTile(p, icon: Icons.chat_bubble_outline_rounded, title: localization?.translate('messenger_title') ?? "تواصل معنا", onTap: _launchMessenger),
            const SizedBox(height: 8),
            setActionTile(
              p,
              icon: Icons.verified_rounded,
              title: _t['sources_title']!,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SourcesScreen())),
            ),
          ],
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover)),
          Positioned.fill(child: Container(color: p.overlay)),
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _SetStarPainter(p.pattern)),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(p, localization),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    children: [
                      for (int i = 0; i < sections.length; i++)
                        _entry(i, Padding(padding: const EdgeInsets.only(bottom: 14), child: sections[i])),
                      _entry(sections.length, _buildSaveButton(p, localization?.translate('save_settings') ?? "حفظ الإعدادات")),
                      const SizedBox(height: 18),
                      _entry(sections.length + 1, _buildDedicationCard(p)),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// زخرفة هندسية (نجوم ثمانية) باهتة خلف المحتوى
class _SetStarPainter extends CustomPainter {
  final Color color;
  const _SetStarPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    const double cell = 64;
    const double r = 15;
    int row = 0;
    for (double y = 0; y < size.height + cell; y += cell) {
      final double shift = (row % 2 == 0) ? 0 : cell / 2;
      for (double x = -cell; x < size.width + cell; x += cell) {
        _drawStar(canvas, Offset(x + shift, y), r, paint);
      }
      row++;
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    for (final double rot in const [0.0, math.pi / 4]) {
      final Path path = Path();
      for (int i = 0; i < 4; i++) {
        final double a = rot + math.pi / 4 + i * math.pi / 2;
        final double vx = c.dx + r * math.sqrt2 * math.cos(a);
        final double vy = c.dy + r * math.sqrt2 * math.sin(a);
        if (i == 0) {
          path.moveTo(vx, vy);
        } else {
          path.lineTo(vx, vy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SetStarPainter oldDelegate) => oldDelegate.color != color;
}