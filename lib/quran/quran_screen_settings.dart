part of 'quran_screen.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _QuranPageSettings on _QuranPageScreenState {
  // 🌟 دالة تحديث الألوان والبيانات حسب الثيم المختار في صفحة القرآن
  void _updateThemeColors(String theme) {
    setState(() {
      _currentTheme = theme;
      if (theme == 'dark') {
        backgroundColor = const Color(0xFF121212);
        primaryColor = const Color(0xFFCFB53B);
        shadowColor = const Color(0xFF333333);
        cardColor = const Color(0xFF1F1F1F);
        appBarColor = const Color(0xFF1F1F1F); // 🌟 داكن فخم
      } else if (theme == 'green') {
        backgroundColor = const Color(0xFFDCEFE2);
        primaryColor = const Color(0xFF2E7D32);
        shadowColor = const Color(0xFF1B5E20);
        cardColor = const Color(0xFFDDF7E9);
        appBarColor = const Color(0xFF2F5D3A); // 🌟 أخضر متناسق
      } else if (theme == 'colorful') {
        backgroundColor = const Color(0xFF0F172A);
        primaryColor = const Color(0xFF00E5FF);
        shadowColor = const Color(0xFF1E3A8A);
        cardColor = const Color(0xFF1E293B);
        appBarColor = const Color(0xFF1E3A8A); // 🌟 أزرق/ملون متناسق مع الثيم
      } else {
        backgroundColor = const Color(0xFFBBB7AE);
        primaryColor = const Color(0xFF8D6E63);
        shadowColor = const Color(0xFF5D4037);
        cardColor = Colors.white;
        appBarColor = const Color(0xFF433431); // 🌟 كلاسيكي
      }
    });
  }

// 🌟 دالة لتغيير وحفظ الثيم في شاشة القرآن الكريم وتحديث الألوان فوراً
  Future<void> _initAudio() async {
    await _audio.load();
    _audio.onAyahChanged = (Map<String, dynamic> a) {
      final int pg = (a['page'] as num?)?.toInt() ?? _currentPage;
      if (pg != _currentPage && _pageController.hasClients) {
        _pageController.animateToPage(
          pg - 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    };
    _audio.addListener(() {
      if (mounted) setState(() {});
    });
  }

  List<Map<String, dynamic>> _flatAyahs() {
    final List<int> pages = _pagesMap.keys.toList()..sort();
    return [for (final int pg in pages) ..._pagesMap[pg]!];
  }

  void _startAudioFrom(int surah, int ayah) {
    final List<Map<String, dynamic>> flat = _flatAyahs();
    final int i = flat.indexWhere((a) => '${a['surah_num']}' == '$surah' && '${a['ayah_num']}' == '$ayah');
    if (i < 0) return;
    _audio.start(flat, i);
  }

  Widget _buildAudioBar() {
    return QuranAudioBar(
      audio: _audio,
      theme: _currentTheme,
      cardColor: cardColor,
      shadowColor: shadowColor,
    );
  }

  Future<void> _changeQuranTheme(String newTheme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme', newTheme);

    if (!mounted) return;
    setState(() {
      _currentTheme = newTheme;
      _updateThemeColors(newTheme);
    });
  }

  Widget _buildQuickSettings() {

    final bool isThemeDarkOrGreen = _isDarkish;

    final Color contentColor = isThemeDarkOrGreen ? Colors.white : shadowColor;
    final Color containerBgColor = isThemeDarkOrGreen ? const Color(0xFF252525) : (_currentTheme == 'green' ? const Color(0xFFBFE9D1) : Colors.white);
    final Color borderColor = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;

    List<String> availableFonts = ['HafsUthmanic', 'MeQuran', 'ScheherazadeBold'];
    if (!availableFonts.contains(_selectedFont)) _selectedFont = 'MeQuran';

    List<String> availableWeights = ['Normal', 'Bold', 'blackBold'];
    if (!availableWeights.contains(selectedFontWeight)) selectedFontWeight = 'Normal';

    final loc = AppLocalizations.of(context);

    String getFontName(String font) {
      String key = switch (font) {
        'HafsUthmanic' => 'font_hafs',
        'MeQuran' => 'font_mequran',
        'ScheherazadeBold' => 'font_scheherazade',
        _ => font,
      };
      return loc?.translate(key) ?? font;
    }

    String getWeightName(String weight) {
      String key = switch (weight) {
        'Normal' => 'weight_normal',
        'Bold' => 'weight_bold',
        'blackBold' => 'weight_heavy',
        _ => weight,
      };
      return loc?.translate(key) ?? weight;
    }

    // 🌟 نستخدم Stack لتغطية الشاشة وطبقة شفافة تستشعر النقر خارج نافذة الإعدادات
    return Positioned.fill(
      child: Stack(
        children: [
          // 1. طبقة شفافة تغطي الشاشة للاستماع للنقرات الخارجية وإغلاق النافذة
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() {
                _showSettings = false;
              });
            },
            child: Container(color: Colors.transparent),
          ),

          // 2. نافذة الإعدادات نفسها في الأعلى
          Positioned(
            top: 45, // قمت برفعها قليلاً لكي تبتعد عن شريط التطبيق العلوي وتكون مريحة
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardColor.withValues(alpha: 0.98),
                border: Border.all(color: borderColor, width: 2),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 15, offset: Offset(0, 5))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 24),
                      Text(
                        loc?.translate('settings_title') ?? 'الإعدادات',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : contentColor,
                          fontFamily: 'HafsUthmanic',
                          fontSize: 14,
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(Icons.close, color: contentColor, size: 18),
                        onPressed: () {
                          setState(() {
                            _showSettings = false;
                          });
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 8, color: Colors.white24),
                  Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: containerBgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: borderColor, width: 1),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedFont,
                        isExpanded: true,
                        dropdownColor: containerBgColor,
                        style: TextStyle(color: contentColor, fontSize: 13),
                        items: availableFonts.map((font) {
                          return DropdownMenuItem(
                            value: font,
                            child: Text(getFontName(font), style: TextStyle(fontFamily: font, fontSize: 13, color: contentColor)),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() => _selectedFont = newValue);
                            _saveQuranSettings();
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: containerBgColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: borderColor, width: 1),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedFontWeight,
                              isExpanded: true,
                              dropdownColor: containerBgColor,
                              style: TextStyle(color: contentColor, fontSize: 12),
                              items: availableWeights.map((weight) {
                                return DropdownMenuItem(
                                  value: weight,
                                  child: Text(getWeightName(weight), style: TextStyle(fontSize: 12, color: contentColor)),
                                );
                              }).toList(),
                              onChanged: (String? newWeight) {
                                if (newWeight != null) {
                                  setState(() => selectedFontWeight = newWeight);
                                  _saveQuranSettings();
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 7,
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: containerBgColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: borderColor, width: 1),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(Icons.remove_circle_outline, color: contentColor, size: 18),
                                onPressed: () {
                                  setState(() => _currentFontSize = (_currentFontSize > 14) ? _currentFontSize - 1 : 14);
                                  _saveQuranSettings();
                                },
                              ),
                              Text("${_currentFontSize.toInt()}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: contentColor)),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(Icons.add_circle_outline, color: contentColor, size: 18),
                                onPressed: () {
                                  setState(() => _currentFontSize = (_currentFontSize < 40) ? _currentFontSize + 1 : 40);
                                  _saveQuranSettings();
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
