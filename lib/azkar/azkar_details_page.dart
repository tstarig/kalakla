import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_localizations.dart';
import '../core/translation_helper.dart';
import '../main.dart';
import 'azkar_common.dart';
import 'zekr_counter_item.dart';

// صفحة قراءة الأذكار (الخط، التقدّم، الوضع الأفقي والعمودي، الإعدادات السريعة)

// ==========================================
// 3. صفحة تفاصيل الأذكار (AzkarDetailsPage)
// ==========================================
class AzkarDetailsPage extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> azkarList;

  const AzkarDetailsPage({super.key, required this.title, required this.azkarList});

  @override
  State<AzkarDetailsPage> createState() => _AzkarDetailsPageState();
}

class _AzkarDetailsPageState extends State<AzkarDetailsPage> {
  double _fontSize = 22.0;
  String _fontFamily = 'ScheherazadeBold';
  String _selectedFontWeight = 'Normal';

  bool _showSettings = false;
  bool _isFullScreen = false;
  String _translatedTitle = "";

  bool _isHorizontalZekrList = false;
  late PageController _zekrPageController;
  late ScrollController _verticalListController;
  int _currentIndex = 0;
  double _verticalScrollProgress = 0.0;
  bool _hasTriggeredCompletion = false;

  String _currentTheme = 'classic';

  static const String _uiFont = kAzkarUiFont;

  Future<void> _changeAppTheme(String newTheme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme', newTheme);

    await _loadThemeSettings(); // تحديث الألوان في الشاشة الحالية فوراً

    if (mounted) {
      NourAlHudaApp.setTheme(context, newTheme);
    }
  }

  final List<String> availableFonts = [
    'ScheherazadeBold',
    'Zakhrfa',
    'MeQuran',
    'HafsUthmanic',
    'KSARegularBold',
  ];

  final List<String> availableWeights = [
    'Normal',
    'Bold',
    'blackBold',
  ];

  @override
  void initState() {
    super.initState();
    _zekrPageController = PageController();
    _verticalListController = ScrollController();
    _verticalListController.addListener(_handleVerticalScroll);

    _loadThemeSettings();
    _loadPermanentSettings();
    _loadTitleTranslation();
    _loadZekrListPreference();
  }

  @override
  void dispose() {
    _zekrPageController.dispose();
    _verticalListController.removeListener(_handleVerticalScroll);
    _verticalListController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _handleVerticalScroll() {
    if (!_verticalListController.hasClients) return;
    final position = _verticalListController.position;

    if (position.maxScrollExtent <= 0) {
      if (_verticalScrollProgress != 0.0) {
        setState(() { _verticalScrollProgress = 0.0; });
      }
      return;
    }

    final progress = (position.pixels / position.maxScrollExtent).clamp(0.0, 1.0);
    if (mounted) {
      setState(() { _verticalScrollProgress = progress; });
    }

    if (position.pixels >= position.maxScrollExtent - 20) {
      _showCompletionRewardDialog();
    }
  }

  int get _completedAzkar {
    if (widget.azkarList.isEmpty) return 0;
    final total = widget.azkarList.length;
    final completed = (_verticalScrollProgress * total).round();
    return completed.clamp(0, total);
  }

  int get _remainingAzkar {
    if (widget.azkarList.isEmpty) return 0;
    final total = widget.azkarList.length;
    return (total - _completedAzkar).clamp(0, total);
  }

  // شارة التقدّم في القائمة العمودية: المنجز | المتبقي
  Widget _buildVerticalProgressInfo(AzkarPalette p) {
    if (_isHorizontalZekrList || widget.azkarList.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentLocale = Localizations.localeOf(context).languageCode;
    const progressDict = {
      'ar': {'completed': 'المنجز', 'remaining': 'المتبقي'},
      'en': {'completed': 'Completed', 'remaining': 'Remaining'},
      'fr': {'completed': 'Terminé', 'remaining': 'Restant'},
      'hi': {'completed': 'पूरा हुआ', 'remaining': 'शेष'},
    };
    final t = progressDict[currentLocale] ?? progressDict['ar']!;

    return Positioned(
      left: 12,
      bottom: 40,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(colors: kAzkarGoldRing, begin: Alignment.topLeft, end: Alignment.bottomRight),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: p.tileA.withValues(alpha: 0.96),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_rounded, size: 16, color: p.gold),
                const SizedBox(width: 6),
                Text(
                  '${t['completed']}: ${azkarDigits(_completedAzkar, currentLocale)} | ${t['remaining']}: ${azkarDigits(_remainingAzkar, currentLocale)}',
                  style: TextStyle(color: p.text, fontSize: 11.5, fontWeight: FontWeight.bold, fontFamily: _uiFont),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCompletionRewardDialog() {
    if (_hasTriggeredCompletion) return;
    if (!mounted) return;
    _hasTriggeredCompletion = true;

    HapticFeedback.heavyImpact();
    final lang = Localizations.localeOf(context).languageCode;
    final AzkarPalette p = AzkarPalette.of(_currentTheme);
    const completionTexts = {
      'ar': {
        'title': 'مبارك إتمام الورد! 🌟',
        'content': 'تقبل الله طاعتك وأسعد قلبك بذكره. لقد أتممت قراءة الأذكار كاملة بخشوع وبصيرة.',
        'action': 'الحمد لله',
      },
      'en': {
        'title': 'Blessed Completion! 🌟',
        'content': 'May Allah accept your obedience and gladden your heart with His remembrance.',
        'action': 'Alhamdulillah',
      },
      'fr': {
        'title': 'Complétion bénie ! 🌟',
        'content': 'Qu\'Allah accepte votre obéissance et réjouisse votre cœur.',
        'action': 'Louange à Allah',
      },
      'hi': {
        'title': 'धन्य समाप्ति! 🌟',
        'content': 'अल्लाह आपकी इबादत कबूल करे।',
        'action': 'अल्हम्दुलिल्लाह',
      },
    };
    final t = completionTexts[lang] ?? completionTexts['ar']!;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: azkarGoldFramed(
            p: p,
            radius: 28,
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                azkarMedallion(p, icon: Icons.workspace_premium, size: 66),
                const SizedBox(height: 14),
                Text(
                  t['title']!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.gold, fontFamily: _uiFont, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 10),
                azkarOrnamentDivider(p),
                const SizedBox(height: 12),
                Text(
                  t['content']!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: p.text, fontFamily: _uiFont, height: 1.8),
                ),
                const SizedBox(height: 18),
                azkarGoldButton(t['action']!, () => Navigator.pop(dialogContext)),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _loadZekrListPreference() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _isHorizontalZekrList = prefs.getBool('zekr_list_horizontal_scroll') ?? false;
    });
  }

  Future<void> _toggleZekrListDirection() async {
    final prefs = await SharedPreferences.getInstance();
    final bool newDirection = !_isHorizontalZekrList;
    if (newDirection) {
      _zekrPageController.dispose();
      _zekrPageController = PageController();
    }
    if (!mounted) return;
    setState(() {
      _isHorizontalZekrList = newDirection;
      _currentIndex = 0;
      _verticalScrollProgress = 0.0;
      _hasTriggeredCompletion = false;
    });
    if (!newDirection && _verticalListController.hasClients) {
      _verticalListController.jumpTo(0);
    }
    await prefs.setBool('zekr_list_horizontal_scroll', _isHorizontalZekrList);
    HapticFeedback.selectionClick();
  }

  Future<void> _loadThemeSettings() async {
    final String theme = await azkarLoadTheme();
    if (!mounted) return;
    setState(() {
      _currentTheme = theme;
    });
  }

  Future<void> _loadTitleTranslation() async {
    final prefs = await SharedPreferences.getInstance();
    String lang = prefs.getString('selected_language') ?? 'ar';
    if (lang == 'ar') {
      if (!mounted) return;
      setState(() { _translatedTitle = widget.title; });
    } else {
      String translated = await TranslationHelper.translateText(widget.title, lang);
      if (!mounted) return;
      setState(() { _translatedTitle = translated; });
    }
  }

  Future<void> _loadPermanentSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _fontSize = prefs.getDouble('permanent_azkar_font_size') ?? 22.0;
      String? savedFont = prefs.getString('permanent_azkar_font');
      if (savedFont != null && availableFonts.contains(savedFont)) {
        _fontFamily = savedFont;
      }
      _selectedFontWeight = prefs.getString('permanent_azkar_weight') ?? 'Normal';
    });
  }

  Future<void> _savePermanentSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('permanent_azkar_font_size', _fontSize);
    await prefs.setString('permanent_azkar_font', _fontFamily);
    await prefs.setString('permanent_azkar_weight', _selectedFontWeight);
  }

  void _toggleFullScreen() {
    setState(() {
      _isFullScreen = !_isFullScreen;
      if (_isFullScreen) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    });
  }

  FontWeight _getTextWeight() {
    switch (_selectedFontWeight) {
      case 'Bold': return FontWeight.bold;
      case 'blackBold': return FontWeight.w900;
      default: return FontWeight.normal;
    }
  }

  // القائمة المتفرعة (الثلاث نقاط) بنفس العناصر السابقة
  Widget _buildMenuButton(AzkarPalette p) {
    final currentLang = Localizations.localeOf(context).languageCode;

    final menuTexts = switch (currentLang) {
      'en' => {
        'fs_enter': 'Fullscreen',
        'fs_exit': 'Exit Fullscreen',
        'dir_h': 'Horizontal (Pages)',
        'dir_v': 'Vertical (List)',
        'show_set': 'Font Settings',
        'hide_set': 'Hide Settings',
        'theme_menu': 'App Theme',
        'theme_classic': 'Classic',
        'theme_dark': 'Dark',
        'theme_green': 'Green',
        'theme_colorful': 'Colorful',
      },
      'fr' => {
        'fs_enter': 'Plein écran',
        'fs_exit': 'Quitter le plein écran',
        'dir_h': 'Horizontal (Pages)',
        'dir_v': 'Vertical (Liste)',
        'show_set': 'Paramètres de police',
        'hide_set': 'Masquer les paramètres',
        'theme_menu': 'Thème',
        'theme_classic': 'Classique',
        'theme_dark': 'Sombre',
        'theme_green': 'Vert',
        'theme_colorful': 'Coloré',
      },
      'hi' => {
        'fs_enter': 'पूर्ण स्क्रीन',
        'fs_exit': 'पूर्ण स्क्रीन से बाहर निकलें',
        'dir_h': 'क्षैतिज (पेज)',
        'dir_v': 'लंबवत (सूची)',
        'show_set': 'फ़ॉन्ट सेटिंग्स',
        'hide_set': 'सेटिंग्स छुपाएं',
        'theme_menu': 'ऐप थीम',
        'theme_classic': 'क्लासिक',
        'theme_dark': 'डार्क',
        'theme_green': 'हरा',
        'theme_colorful': 'रंगीन',
      },
      _ => {
        'fs_enter': 'ملء الشاشة',
        'fs_exit': 'خروج من ملء الشاشة',
        'dir_h': 'عرض أفقي',
        'dir_v': 'عرض عمودي',
        'show_set': 'إعدادات الخط',
        'hide_set': 'إخفاء إعدادات الخط',
        'theme_menu': 'المظهر',
        'theme_classic': 'كلاسيك',
        'theme_dark': 'داكن',
        'theme_green': 'أخضر',
        'theme_colorful': 'ملوّن',
      },
    };

    final TextStyle itemStyle = TextStyle(color: p.text, fontFamily: _uiFont, fontWeight: FontWeight.bold, fontSize: 13);
    final MenuStyle menuStyle = MenuStyle(
      backgroundColor: WidgetStatePropertyAll(p.tileA),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.gold.withValues(alpha: 0.7), width: 1.4),
        ),
      ),
    );

    return MenuAnchor(
      style: menuStyle,
      builder: (BuildContext context, MenuController controller, Widget? child) {
        return azkarRoundButton(p, Icons.more_vert_rounded, () {
          if (controller.isOpen) {
            controller.close();
          } else {
            controller.open();
          }
        });
      },
      menuChildren: <Widget>[
        MenuItemButton(
          leadingIcon: Icon(_isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen, size: 20, color: p.gold),
          onPressed: () => _toggleFullScreen(),
          child: Text(menuTexts[_isFullScreen ? 'fs_exit' : 'fs_enter']!, style: itemStyle),
        ),
        MenuItemButton(
          leadingIcon: Icon(_isHorizontalZekrList ? Icons.view_agenda_rounded : Icons.view_carousel_rounded, size: 20, color: p.gold),
          onPressed: () => _toggleZekrListDirection(),
          child: Text(menuTexts[_isHorizontalZekrList ? 'dir_v' : 'dir_h']!, style: itemStyle),
        ),
        MenuItemButton(
          leadingIcon: Icon(_showSettings ? Icons.close : Icons.format_size, size: 20, color: p.gold),
          onPressed: () => setState(() { _showSettings = !_showSettings; }),
          child: Text(menuTexts[_showSettings ? 'hide_set' : 'show_set']!, style: itemStyle),
        ),
        Divider(height: 1, color: p.gold.withValues(alpha: 0.3)),
        SubmenuButton(
          menuStyle: menuStyle,
          leadingIcon: Icon(Icons.palette_outlined, size: 20, color: p.gold),
          menuChildren: <Widget>[
            MenuItemButton(
              leadingIcon: Icon(Icons.circle, color: Colors.grey.shade400, size: 16),
              onPressed: () => _changeAppTheme('classic'),
              child: Text(menuTexts['theme_classic']!, style: itemStyle),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.circle, color: Colors.black, size: 16),
              onPressed: () => _changeAppTheme('dark'),
              child: Text(menuTexts['theme_dark']!, style: itemStyle),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.circle, color: Colors.green, size: 16),
              onPressed: () => _changeAppTheme('green'),
              child: Text(menuTexts['theme_green']!, style: itemStyle),
            ),
            MenuItemButton(
              leadingIcon: const Icon(Icons.circle, color: Colors.deepPurpleAccent, size: 16),
              onPressed: () => _changeAppTheme('colorful'),
              child: Text(menuTexts['theme_colorful']!, style: itemStyle),
            ),
          ],
          child: Text(menuTexts['theme_menu']!, style: itemStyle),
        ),
      ],
    );
  }

  // شريط التقدّم الأفقي (وضع الصفحات): تعبئة ذهبية + رقم الذكر الحالي
  Widget _buildHorizontalProgress(AzkarPalette p, String lang) {
    final int total = widget.azkarList.length;
    final double value = total == 0 ? 0 : (_currentIndex + 1) / total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                color: p.gold.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: value),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: v.clamp(0.0, 1.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${azkarDigits(total == 0 ? 0 : _currentIndex + 1, lang)} / ${azkarDigits(total, lang)}',
            style: TextStyle(fontFamily: _uiFont, fontSize: 12, fontWeight: FontWeight.bold, color: p.gold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    final AzkarPalette p = AzkarPalette.of(_currentTheme);
    final int total = widget.azkarList.length;

    return Directionality(
      textDirection: lang == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: p.bg,
        // الزر العائم يظهر فقط عند تفعيل ملء الشاشة للخروج السريع
        floatingActionButton: _isFullScreen
            ? azkarRoundButton(p, Icons.fullscreen_exit, _toggleFullScreen, size: 46, iconSize: 22)
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        body: Stack(
          children: [
            Positioned.fill(child: azkarBackground(p)),
            SafeArea(
              child: Column(
                children: [
                  if (!_isFullScreen)
                    azkarHeader(
                      context,
                      p,
                      title: _translatedTitle.isEmpty ? widget.title : _translatedTitle,
                      titleSize: 26,
                      trailing: _buildMenuButton(p),
                    ),
                  Expanded(
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            if (_isHorizontalZekrList) _buildHorizontalProgress(p, lang),
                            Expanded(
                              child: _isHorizontalZekrList
                                  ? PageView.builder(
                                controller: _zekrPageController,
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                itemCount: total,
                                onPageChanged: (index) {
                                  setState(() { _currentIndex = index; });
                                  if (index == total - 1) {
                                    _showCompletionRewardDialog();
                                  }
                                },
                                itemBuilder: (context, index) {
                                  return Center(
                                    child: SingleChildScrollView(
                                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 95),
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: MediaQuery.of(context).size.width * 0.94,
                                          maxHeight: MediaQuery.of(context).size.height * 0.78,
                                        ),
                                        child: Directionality(
                                          textDirection: ui.TextDirection.rtl,
                                          child: ZekrCounterItem(
                                            item: widget.azkarList[index],
                                            fontSize: _fontSize,
                                            fontFamily: _fontFamily,
                                            textWeight: _getTextWeight(),
                                            currentTheme: _currentTheme,
                                            index: index + 1,
                                            total: total,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              )
                                  : ListView.builder(
                                controller: _verticalListController,
                                padding: const EdgeInsets.only(top: 10, bottom: 120, left: 12, right: 12),
                                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                                cacheExtent: 1200,
                                itemCount: total,
                                addAutomaticKeepAlives: true,
                                addRepaintBoundaries: true,
                                itemBuilder: (context, index) {
                                  return Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: MediaQuery.of(context).size.width * 0.94,
                                        ),
                                        child: Directionality(
                                          textDirection: ui.TextDirection.rtl,
                                          child: ZekrCounterItem(
                                            item: widget.azkarList[index],
                                            fontSize: _fontSize,
                                            fontFamily: _fontFamily,
                                            textWeight: _getTextWeight(),
                                            currentTheme: _currentTheme,
                                            inList: true,
                                            index: index + 1,
                                            total: total,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        _buildVerticalProgressInfo(p),

                        if (_showSettings)
                          Positioned.fill(
                            child: GestureDetector(
                              onTap: () => setState(() => _showSettings = false),
                              child: Container(color: Colors.transparent),
                            ),
                          ),

                        if (_showSettings) _buildQuickSettings(p),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickSettings(AzkarPalette p) {
    final localizations = AppLocalizations.of(context);
    final String currentLang = localizations?.locale.languageCode ?? 'ar';

    String currentFontVal = availableFonts.contains(_fontFamily) ? _fontFamily : availableFonts.first;
    String currentWeightVal = availableWeights.contains(_selectedFontWeight) ? _selectedFontWeight : 'Normal';

    Map<String, String> fontsMap = switch (currentLang) {
      'en' => {'ScheherazadeBold': 'Scheherazade Bold', 'Zakhrfa': 'Zakhrfa', 'MeQuran': 'Madinah Quran', 'HafsUthmanic': 'Hafs Uthmanic', 'KSARegularBold': 'KSA Regular Bold'},
      'fr' => {'ScheherazadeBold': 'Scheherazade Gras', 'Zakhrfa': 'Zakhrfa', 'MeQuran': 'Coran de Médine', 'HafsUthmanic': 'Hafs Uthmanic', 'KSARegularBold': 'KSA Gras'},
      'hi' => {'ScheherazadeBold': 'शेहरजाद बोल्ड', 'Zakhrfa': 'ज़ख़्रफ़', 'MeQuran': 'मदीना कुरान', 'HafsUthmanic': 'हाफ्स उस्मानी', 'KSARegularBold': 'केएसए बोल्ड'},
      _ => {'ScheherazadeBold': 'شهرزاد', 'Zakhrfa': 'زخرف', 'MeQuran': 'المدينة', 'HafsUthmanic': 'حفص', 'KSARegularBold': 'خط KSA'},
    };

    Map<String, String> weightsMap = switch (currentLang) {
      'en' => {'Normal': 'Normal', 'Bold': 'Bold', 'blackBold': 'Heavy'},
      'fr' => {'Normal': 'Normal', 'Bold': 'Gras', 'blackBold': 'Lourd'},
      'hi' => {'Normal': 'सामान्य', 'Bold': 'बोल्ड', 'blackBold': 'गाढ़ा'},
      _ => {'Normal': 'عادي', 'Bold': 'عريض', 'blackBold': 'غامق'},
    };

    Widget field(Widget child) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: p.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.gold.withValues(alpha: 0.4), width: 1.1),
      ),
      child: child,
    );

    return Positioned(
      top: 5,
      left: 10,
      right: 10,
      child: azkarGoldFramed(
        p: p,
        radius: 24,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.format_size_rounded, color: p.gold, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      localizations?.translate('settings_title') ?? 'إعدادات الخط',
                      style: TextStyle(fontWeight: FontWeight.bold, color: p.gold, fontFamily: _uiFont, fontSize: 15),
                    ),
                  ],
                ),
                azkarRoundButton(p, Icons.close_rounded, () => setState(() => _showSettings = false), size: 34, iconSize: 18),
              ],
            ),
            const SizedBox(height: 8),
            azkarOrnamentDivider(p),
            const SizedBox(height: 10),
            field(
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: currentFontVal,
                  isExpanded: true,
                  dropdownColor: p.tileA,
                  iconEnabledColor: p.gold,
                  style: TextStyle(color: p.text, fontFamily: currentFontVal, fontSize: 15),
                  items: availableFonts.map((font) {
                    return DropdownMenuItem(
                      value: font,
                      child: Text(fontsMap[font] ?? font, style: TextStyle(fontFamily: font, color: p.text)),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() { _fontFamily = v; });
                      _savePermanentSettings();
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: field(
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: currentWeightVal,
                        isExpanded: true,
                        dropdownColor: p.tileA,
                        iconEnabledColor: p.gold,
                        style: TextStyle(color: p.text, fontFamily: _uiFont, fontSize: 14),
                        items: availableWeights.map((w) {
                          return DropdownMenuItem(
                            value: w,
                            child: Text(weightsMap[w] ?? w, style: TextStyle(color: p.text, fontFamily: _uiFont)),
                          );
                        }).toList(),
                        onChanged: (w) {
                          if (w != null) {
                            setState(() { _selectedFontWeight = w; });
                            _savePermanentSettings();
                          }
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                azkarRoundButton(p, Icons.remove_rounded, () {
                  setState(() { _fontSize = (_fontSize > 14) ? _fontSize - 1 : 14; });
                  _savePermanentSettings();
                }, size: 38, iconSize: 20),
                SizedBox(
                  width: 40,
                  child: Text(
                    azkarDigits(_fontSize.toInt(), currentLang),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold, color: p.text, fontSize: 17, fontFamily: _uiFont),
                  ),
                ),
                azkarRoundButton(p, Icons.add_rounded, () {
                  setState(() { _fontSize = (_fontSize < 40) ? _fontSize + 1 : 40; });
                  _savePermanentSettings();
                }, size: 38, iconSize: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
