part of '../quran_screen.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _QuranPageDialogs on _QuranPageScreenState {
  void _showSearchDialog() {
    List<Map<String, dynamic>> searchResults = [];
    bool isSearching = false;
    final currentLocale = Localizations.localeOf(context).languageCode;
    const primaryGold = Color(0xFFC6A664);

    // 🌟 فحص الثيم الحالي

    final bool isThemeDarkOrGreen = _currentTheme != 'classic';

    const searchTexts = {
      'ar': {'title': 'البحث في آيات القرآن الكريم', 'hint': 'اكتب كلمة أو آية...', 'sub': 'سورة رقم', 'ayah': 'الآية', 'page': 'ص'},
      'en': {'title': 'Search Quran Verses', 'hint': 'Type a word or verse...', 'sub': 'Surah', 'ayah': 'Ayah', 'page': 'p.'},
      'fr': {'title': 'Rechercher dans le Coran', 'hint': 'Entrez un mot...', 'sub': 'Sourate', 'ayah': 'Verset', 'page': 'p.'},
      'hi': {'title': 'कुरान की आयतें खोजें', 'hint': 'शब्द या आयत लिखें...', 'sub': 'सूरा', 'ayah': 'आयत', 'page': 'पृष्ठ'},
    };
    final s = searchTexts[currentLocale] ?? searchTexts['ar']!;

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor, // يتكيف تلقائياً مع الثيم (داكن أو أخضر عميق)
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Directionality(
              textDirection: currentLocale == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(sheetContext).viewInsets.bottom + 20),
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.85),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(s['title']!, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor, fontFamily: _QuranPageScreenState._uiFont)),
                      const SizedBox(height: 12),
                      TextField(
                        autofocus: true,
                        style: TextStyle(color: isThemeDarkOrGreen ? Colors.white : Colors.black87),
                        decoration: InputDecoration(
                          hintText: s['hint'],
                          hintStyle: TextStyle(fontSize: 12, color: isThemeDarkOrGreen ? Colors.white54 : Colors.grey),
                          prefixIcon: Icon(Icons.search, color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor),
                          filled: true,
                          fillColor: isThemeDarkOrGreen ? const Color(0xFF252525) : Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor, width: 1)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor, width: 2)),
                        ),
                        onChanged: (query) async {
                          if (query.trim().isEmpty) {
                            setModalState(() { searchResults = []; isSearching = false; });
                            return;
                          }
                          setModalState(() => isSearching = true);
                          await Future.delayed(Duration.zero); // ليظهر مؤشر التحميل قبل بدء البحث
                          String cleanQuery = _normalizeForSearch(query);
                          if (cleanQuery.isEmpty) {
                            setModalState(() { searchResults = []; isSearching = false; });
                            return;
                          }

                          List<Map<String, dynamic>> matches = [];
                          _pagesMap.forEach((page, ayahs) {
                            for (var ayah in ayahs) {
                              if (_searchTextOf(ayah).contains(cleanQuery)) {
                                matches.add(ayah);
                              }
                            }
                          });

                          setModalState(() { searchResults = matches; isSearching = false; });
                        },
                      ),
                      const SizedBox(height: 10),
                      isSearching
                          ? const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: primaryGold))
                          : Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: searchResults.length,
                          itemBuilder: (context, index) {
                            var item = searchResults[index];
                            int pageNum = item['page'] ?? 1;
                            int surahNum = item['surah_num'] ?? 1;
                            int ayahNum = item['ayah_num'] ?? 1;
                            String text = item['text'] ?? '';

                            return InkWell(
                              onTap: () {
                                Navigator.pop(sheetContext);
                                _jumpToValidPage(pageNum);
                              },
                              child: Container(
                                width: double.infinity,
                                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isThemeDarkOrGreen ? const Color(0xFF222222) : Colors.white.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: isThemeDarkOrGreen ? Colors.white24 : shadowColor.withValues(alpha: 0.2)),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: _selectedFont, fontSize: 14, color: isThemeDarkOrGreen ? Colors.white : Colors.black87, height: 1.4)),
                                          const SizedBox(height: 4),
                                          Text("${s['sub']} $surahNum - ${s['ayah']} $ayahNum", style: TextStyle(color: isThemeDarkOrGreen ? Colors.white70 : shadowColor, fontSize: 11, fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(color: primaryGold.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                                      child: Text("${s['page']} $pageNum", style: TextStyle(fontWeight: FontWeight.bold, color: primaryGold, fontSize: 11)),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAyahCardDialog(String cleanText, int ayahNum, int surahNum) {
    final ScreenshotController screenshotController = ScreenshotController();
    final BuildContext currentContext = context;

    String resolvedSurahNameText;
    if (surahNum == 102) {
      resolvedSurahNameText = String.fromCharCode(0xE102);
    } else if (surahNum >= 1 && surahNum <= 114) {
      resolvedSurahNameText = String.fromCharCode(0xE000 + surahNum);
    } else {
      resolvedSurahNameText = "سورة رقم $surahNum";
    }

    showDialog(
      context: currentContext,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(dialogContext).size.width * 0.95, maxHeight: MediaQuery.of(dialogContext).size.height * 0.8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFBF9F1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: shadowColor, width: 2),
              boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 15, offset: Offset(0, 5))],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Screenshot(
                    controller: screenshotController,
                    child: Container(
                      width: 650,
                      constraints: const BoxConstraints(minHeight: 280, maxHeight: 420),
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: shadowColor.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.auto_awesome, color: Color(0xFFC5953B), size: 14),
                              const SizedBox(width: 6),
                              Text("المصحف الشريف", style: TextStyle(fontFamily: 'ScheherazadeBold', fontSize: 13, fontWeight: FontWeight.bold, color: shadowColor)),
                              const SizedBox(width: 6),
                              const Icon(Icons.auto_awesome, color: Color(0xFFC5953B), size: 14),
                            ],
                          ),
                          Flexible(
                            child: Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  "$cleanText ﴿$ayahNum﴾",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontFamily: _selectedFont, fontSize: cleanText.length > 200 ? 12.5 : (cleanText.length > 80 ? 15 : 18), height: 2.1, color: Colors.black87),
                                ),
                              ),
                            ),
                          ),
                          Directionality(
                            textDirection: ui.TextDirection.ltr,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text("$ayahNum آية", style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: shadowColor)),
                                const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text("•", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                                Text(resolvedSurahNameText, style: TextStyle(fontFamily: 'SurahNameV2', fontSize: 24, color: shadowColor, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(side: BorderSide(color: shadowColor), padding: const EdgeInsets.symmetric(vertical: 10)),
                          child: Text("إغلاق", style: TextStyle(color: shadowColor, fontSize: 13)),
                          onPressed: () => Navigator.pop(dialogContext),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: appBarColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4)),
                          icon: const Icon(Icons.share, size: 15),
                          label: const Text("مشاركة البطاقة", style: TextStyle(fontSize: 12)),
                          onPressed: () async {
                            try {
                              Uint8List? imageBytes = await screenshotController.capture();
                              if (!currentContext.mounted) return;
                              Navigator.pop(dialogContext);

                              if (imageBytes != null) {
                                final directory = await getTemporaryDirectory();
                                final imagePath = await File('${directory.path}/ayah_card.png').create();
                                await imagePath.writeAsBytes(imageBytes);

                                if (!currentContext.mounted) return;
                                await Share.shareXFiles([XFile(imagePath.path)], text: "(سورة رقم $surahNum):\n$cleanText ﴿$ayahNum﴾");
                              }
                            } catch (e) {
                              debugPrint("خطأ في مشاركة الصورة: $e");
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAyahOptionsBottomSheet(Map<String, dynamic> ayahData) async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    String defaultTafseer = prefs.getString('selected_tafseer') ?? 'muyassar';

    int surahNum = ayahData['surah_num'] ?? 1;
    int ayahNum = ayahData['ayah_num'] ?? 1;
    int pageNum = ayahData['page'] ?? _currentPage;
    String rawText = ayahData['text'] ?? "";
    String cleanText = rawText.replaceAll(RegExp(r'[\d۰-۹()\[\]{}﴿﴾۝ڬڭچگژپـ\s]+$'), '').trim();

    if (!mounted) return;
    final currentLocale = Localizations.localeOf(context).languageCode;
    bool isPageBookmarked = _savedBookmarks.contains(pageNum);

    // 🌟 استخدام cardColor تماماً مثل القائمة العلوية لتوسيع وتوحيد الألوان بدقة

    final bool isThemeDarkOrGreen = _currentTheme != 'classic';

    final Color dialogBg = cardColor; // 🌟 نفس لون الكروت والقائمة العلوية تماماً بناءً على الثيم النشط
    final Color dialogBorder = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;
    final Color dialogTextColor = isThemeDarkOrGreen ? Colors.white : shadowColor;

    // 🌟 خريطة الترجمة الشاملة للغات الأربع
    const ayahOptionsDict = {
      'ar': {
        'title': 'خيارات الآية',
        'tafseer': 'التفسير',
        'bookmark_add': 'علامة مرجعية',
        'bookmark_remove': 'إزالة العلامة',
        'listen': 'الإستماع للآيات',
        'stop_audio': 'إيقاف التلاوة',
        'copy_share': 'نسخ ومشاركة',
        'copy_text': 'نسخ الآية كنص',
        'share_card': 'مشاركة كبطاقة صورة',
        'loading': 'جاري تحميل التفسير...',
        'not_available': 'التفسير غير متوفر.',
        'audio_toast': 'جاري تشغيل التلاوة...',
        'copy_toast': 'تم نسخ الآية بنجاح',
        'muyassar': 'التفسير الميسر',
        'jalalayn': 'تفسير الجلالين',
        'download_offline': 'تنزيل أوفلاين',
      },
      'en': {
        'title': 'Ayah Options',
        'tafseer': 'Tafseer',
        'bookmark_add': 'Bookmark',
        'bookmark_remove': 'Remove Bookmark',
        'listen': 'Listen to Ayah',
        'stop_audio': 'Stop Recitation',
        'copy_share': 'Copy & Share',
        'copy_text': 'Copy Ayah as text',
        'share_card': 'Share as image card',
        'loading': 'Loading Tafsir...',
        'not_available': 'Tafseer not available.',
        'audio_toast': 'Playing recitation...',
        'copy_toast': 'Ayah copied successfully',
        'muyassar': 'Al-Muyassar',
        'jalalayn': 'Al-Jalalayn',
        'download_offline': 'Download Offline',
      },
      'fr': {
        'title': 'Options',
        'tafseer': 'Tafseer',
        'bookmark_add': 'Favori',
        'bookmark_remove': 'Retirer favori',
        'listen': 'Écouter',
        'stop_audio': 'Arrêter',
        'copy_share': 'Copier & Partager',
        'copy_text': 'Copier le texte',
        'share_card': 'Partager l\'image',
        'loading': 'Chargement...',
        'not_available': 'Non disponible.',
        'audio_toast': 'Lecture...',
        'copy_toast': 'Copié avec succès',
        'muyassar': 'Al-Muyassar',
        'jalalayn': 'Al-Jalalayn',
        'download_offline': 'Télécharger',
      },
      'hi': {
        'title': 'विकल्प',
        'tafseer': 'तफ़सीर',
        'bookmark_add': 'बुकमार्क',
        'bookmark_remove': 'बुकमार्क हटाएं',
        'listen': 'सुनें',
        'stop_audio': 'रोकें',
        'copy_share': 'कॉपी और शेयर',
        'copy_text': '텍스트 복사',
        'share_card': 'छवि साझा करें',
        'loading': 'लोड हो रहा है...',
        'not_available': 'उपलब्ध नहीं है।',
        'audio_toast': 'पाठ चल रहा है...',
        'copy_toast': 'कॉपी किया गया',
        'muyassar': 'अल-मुयस्सर',
        'jalalayn': 'अल-जलालैन',
        'download_offline': 'डाउनलोड करें',
      },
    };

    final opt = ayahOptionsDict[currentLocale] ?? ayahOptionsDict['ar']!;
    final AudioPlayer audioPlayer = AudioPlayer();
    bool isPlayingAudio = false;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) {
        final screenWidth = MediaQuery.of(context).size.width;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Directionality(
              textDirection: currentLocale == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
              child: Stack(
                children: [
                  Positioned(
                    top: MediaQuery.of(context).size.height * 0.20,
                    left: currentLocale == 'ar' ? null : 30,
                    right: currentLocale == 'ar' ? 30 : null,
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        width: screenWidth * 0.58,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        decoration: BoxDecoration(
                          color: dialogBg, // 🌟 تأخذ لون cardColor الموحد للثيم
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: dialogBorder, width: 2), // إطار ذهبي فاخر
                          boxShadow: const [
                            BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              currentLocale == 'ar' ? "آية ($ayahNum)" : "Ayah ($ayahNum)",
                              style: TextStyle(fontWeight: FontWeight.bold, color: dialogTextColor, fontSize: 12, fontFamily: _QuranPageScreenState._uiFont),
                            ),
                            Divider(height: 10, thickness: 1, color: isThemeDarkOrGreen ? Colors.white24 : Colors.black12),

                            // 1. زر التفسير
                            _buildCompactMenuOption(
                              icon: Icons.menu_book_rounded,
                              title: opt['tafseer']!,
                              color: isThemeDarkOrGreen ? const Color(0xFFFFD700) : const Color(0xFF8B6508),
                              onTap: () {
                                Navigator.pop(context);
                                _showTafseerDialog(surahNum, ayahNum, cleanText, defaultTafseer, opt);
                              },
                            ),

                            // 2. زر العلامة المرجعية
                            _buildCompactMenuOption(
                              icon: isPageBookmarked ? Icons.bookmark : Icons.bookmark_border_rounded,
                              title: isPageBookmarked ? opt['bookmark_remove']! : opt['bookmark_add']!,
                              color: const Color(0xFFD4AF37),
                              onTap: () {
                                _toggleBookmark(pageNum);
                                setModalState(() => isPageBookmarked = !isPageBookmarked);
                                Navigator.pop(context);
                              },
                            ),

                            // 3. زر الاستماع للتلاوة
                            _buildCompactMenuOption(
                              icon: isPlayingAudio ? Icons.pause_circle_filled_rounded : Icons.volume_up_rounded,
                              title: isPlayingAudio ? opt['stop_audio']! : opt['listen']!,
                              color: const Color(0xFFC5953B),
                              onTap: () async {
                                if (isPlayingAudio) {
                                  await audioPlayer.stop();
                                  setModalState(() => isPlayingAudio = false);
                                } else {
                                  Navigator.pop(context);
                                  _startAudioFrom(surahNum, ayahNum);
                                }
                              },
                            ),

                            // 4. زر النسخ والمشاركة
                            _buildCompactMenuOption(
                              icon: Icons.share_rounded,
                              title: opt['copy_share']!,
                              color: isThemeDarkOrGreen ? Colors.white : shadowColor,
                              onTap: () {
                                Navigator.pop(context);
                                _showCopyShareOptions(context, cleanText, ayahNum, surahNum, currentLocale, opt);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      audioPlayer.dispose();
    });
  }

  // نافذة مستقلة للتفسير مع زر التحميل أوفلاين
  // نافذة مستقلة للتفسير أوسع قليلاً وأكثر راحة للقراءة
  // نافذة مستقلة للتفسير (تأخذ عرض أوسع 94% من الشاشة ومحسنة الأداء)
  // ---------------------------------------------------------------------------
  // مساعدات عرض التفسير: اسم الكتاب + تنظيف النص وتقسيمه إلى فقرات موحّدة
  // ---------------------------------------------------------------------------
  String _tafseerBookLabel(TafseerBook b, Map<String, String> opt, String locale) {
    if (b.id == 'muyassar') return opt['muyassar']!;
    if (b.id == 'jalalayn') return opt['jalalayn']!;
    return (locale == 'ar' || b.en.isEmpty) ? b.name : b.en;
  }

  List<String> _tafseerParagraphs(String raw) {
    String t = raw
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll(RegExp(r'<\s*br\s*/?\s*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</\s*p\s*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&');
    t = t.replaceAll(RegExp(r'[ \t\u00A0]+'), ' ');
    return t
        .split('\n')
        .map((String l) => l.trim())
        .where((String l) => l.isNotEmpty)
        .toList();
  }

  void _showTafseerDialog(int surahNum, int ayahNum, String cleanText, String defaultTafseer, Map<String, String> opt) {
    final bool isDark = _currentTheme == 'dark';
    final bool isGreen = _currentTheme == 'green';
    final bool isThemeDarkOrGreen = _currentTheme != 'classic';
    final String currentLocale = Localizations.localeOf(context).languageCode;

    final Color dialogBg = isDark ? const Color(0xFF1E1E1E) : (isGreen ? const Color(0xFF16331A) : cardColor);
    final Color dialogBorder = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;
    final Color textColor = isThemeDarkOrGreen ? Colors.white : shadowColor;
    final Color tafseerTextColor = isThemeDarkOrGreen ? Colors.white : Colors.black87;
    final Color accent = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;

    String selectedType = QuranDbHelper.tafseerBooks.any((TafseerBook b) => b.id == defaultTafseer)
        ? defaultTafseer
        : 'muyassar';
    bool isDownloading = false;
    double downloadProgress = 0.0;

    // الـ Future يُنشأ مرة واحدة لكل كتاب (وليس عند كل إعادة بناء)
    Future<String> fetchTafseer(String type) async {
      try {
        final String? res = await QuranDbHelper.getTafseer(surahNum, ayahNum, type);
        return res ?? opt['not_available']!;
      } catch (e) {
        throw Exception('فشل التحميل: $e');
      }
    }

    Future<String> tafseerFuture = fetchTafseer(selectedType);

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: dialogBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: dialogBorder, width: 1.5)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            opt['tafseer']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: accent, fontFamily: _QuranPageScreenState._uiFont),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            isDownloading
                                ? SizedBox(
                              width: 35,
                              height: 35,
                              child: Center(child: Text("${(downloadProgress * 100).toStringAsFixed(0)}%", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textColor))),
                            )
                                : IconButton(
                              icon: Icon(Icons.download_rounded, size: 20, color: isThemeDarkOrGreen ? const Color(0xFFFFD700) : const Color(0xFF8B6508)),
                              tooltip: opt['download_offline'],
                              onPressed: () async {
                                setDialogState(() { isDownloading = true; downloadProgress = 0.0; });
                                try {
                                  await QuranDbHelper.downloadFullBook(
                                    bookId: selectedType,
                                    onProgress: (prog) {
                                      if (dialogContext.mounted) setDialogState(() => downloadProgress = prog);
                                    },
                                  );
                                  if (dialogContext.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ تم تنزيل التفسير أوفلاين بنجاح!"), backgroundColor: Colors.green));
                                  }
                                } catch (e) {
                                  if (dialogContext.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ خطأ: $e"), backgroundColor: Colors.red));
                                  }
                                } finally {
                                  if (dialogContext.mounted) setDialogState(() => isDownloading = false);
                                }
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.close, size: 18, color: isThemeDarkOrGreen ? Colors.white70 : shadowColor),
                              onPressed: () => Navigator.pop(dialogContext),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 10),

                    // اختيار الكتاب: قائمة منسدلة تضم كل الكتب
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: accent.withValues(alpha: 0.7), width: 1.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedType,
                          isExpanded: true,
                          dropdownColor: dialogBg,
                          iconEnabledColor: accent,
                          menuMaxHeight: 320,
                          borderRadius: BorderRadius.circular(12),
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: textColor, fontFamily: _QuranPageScreenState._uiFont),
                          items: [
                            for (final TafseerBook b in QuranDbHelper.tafseerBooks)
                              DropdownMenuItem<String>(
                                value: b.id,
                                child: Text(_tafseerBookLabel(b, opt, currentLocale)),
                              ),
                          ],
                          onChanged: isDownloading
                              ? null
                              : (String? v) {
                            if (v == null) return;
                            setDialogState(() {
                              selectedType = v;
                              tafseerFuture = fetchTafseer(v);
                            });
                            SharedPreferences.getInstance().then((SharedPreferences sp) => sp.setString('selected_tafseer', v));
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isThemeDarkOrGreen ? Colors.white10 : shadowColor.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isThemeDarkOrGreen ? Colors.white24 : Colors.transparent),
                      ),
                      child: Text(
                        "$cleanText ﴿$ayahNum﴾",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: _selectedFont,
                          fontSize: 15,
                          color: isThemeDarkOrGreen ? Colors.amber[200] : shadowColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // عرض التفسير: فقرات منظّفة وموحّدة التنسيق لكل الكتب
                    Flexible(
                      child: FutureBuilder<String>(
                        future: tafseerFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: CircularProgressIndicator(color: accent),
                              ),
                            );
                          }
                          if (snapshot.hasError) {
                            return Center(
                              child: Text(
                                "تعذر تحميل التفسير. تحقق من قاعدة البيانات.",
                                style: TextStyle(color: Colors.redAccent, fontSize: 13, fontFamily: _QuranPageScreenState._uiFont),
                              ),
                            );
                          }

                          final List<String> paragraphs = _tafseerParagraphs(snapshot.data ?? opt['not_available']!);

                          return SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (int i = 0; i < paragraphs.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 10),
                                  Text(
                                    paragraphs[i],
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.justify,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontFamily: 'ScheherazadeBold',
                                      height: 1.85,
                                      color: tafseerTextColor,
                                    ),
                                  ),
                                ],
                              ],
                            ),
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

  // نافذة خيارات النسخ والمشاركة
  void _showCopyShareOptions(BuildContext context, String cleanText, int ayahNum, int surahNum, String currentLocale, Map<String, String> opt) {
    // 🌟 فحص الثيم الحالي (داكن أو أخضر عميق) لتحديد الألوان بدقة
    final bool isDark = _currentTheme == 'dark';
    final bool isGreen = _currentTheme == 'green';
    final bool isThemeDarkOrGreen = _currentTheme != 'classic';

    final Color dialogBg = isDark ? const Color(0xFF1E1E1E) : (isGreen ? const Color(0xFF16331A) : cardColor);
    final Color dialogBorder = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;
    final Color titleColor = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;
    final Color textColor = isThemeDarkOrGreen ? Colors.white : shadowColor;
    final Color subtitleColor = isThemeDarkOrGreen ? Colors.white70 : Colors.grey;
    final Color iconColor = isThemeDarkOrGreen ? const Color(0xFFCFB53B) : shadowColor;

    const List<String> arabicSurahNames = [
      "الفاتحة", "البقرة", "آل عمران", "النساء", "المائدة", "الأنعام", "الأعراف", "الأنفال", "التوبة", "يونس",
      "هود", "يوسف", "الرعد", "إبراهيم", "الحجر", "النحل", "الإسراء", "الكهف", "مريم", "طه",
      "الأنبياء", "الحج", "المؤمنون", "النور", "الفرقان", "الشعراء", "النمل", "القصص", "العنكبوت", "الروم",
      "لقمان", "السجدة", "الأحزاب", "سبأ", "فاطر", "يس", "الصافات", "ص", "الزمر", "غافر",
      "فصلت", "الشورى", "الزخرف", "الدخان", "الجاثية", "الأحقاف", "محمد", "الفتح", "الحجرات", "ق",
      "الذاريات", "الطور", "النجم", "القمر", "الرحمن", "الواقعة", "الحديد", "المجادلة", "الحشر", "الممتحنة",
      "الصف", "الجمعة", "المنافقون", "التغابن", "الطلاق", "التحريم", "الملك", "القلم", "الحاقة", "المعارج",
      "نوح", "الجن", "المزمل", "الممدثر", "القيامة", "الإنسان", "المرسلات", "النبأ", "النازعات", "عبس",
      "التكوير", "الانفطار", "المطففين", "الانشقاق", "البروج", "الطارق", "الأعلى", "الغاشية", "الفجر", "البلد",
      "الشمس", "الليل", "الضحى", "الشرح", "التين", "العلق", "القدر", "البينة", "الزلزال", "العاديات",
      "القارعة", "التكاثر", "العصر", "الهمزة", "الفيل", "قريش", "الماعون", "الكوثر", "الكافرون", "النصر",
      "المسد", "الإخلاص", "الفلق", "الناس"
    ];

    String surahTitle = currentLocale == 'ar'
        ? (surahNum >= 1 && surahNum <= arabicSurahNames.length ? arabicSurahNames[surahNum - 1] : "سورة رقم $surahNum")
        : (surahNum >= 1 && surahNum <= _QuranPageScreenState.englishSurahNames.length ? _QuranPageScreenState.englishSurahNames[surahNum - 1] : "Surah $surahNum");

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: dialogBg, // 🌟 خلفية متكيفة مع الثيمين الداكن والأخضر العميق
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: dialogBorder, width: 1.5), // 🌟 إطار ذهبي فاخر
          ),
          title: Text(
            opt['copy_share']!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: titleColor,
              fontFamily: _QuranPageScreenState._uiFont,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.copy, color: iconColor),
                title: Text(
                  opt['copy_text']!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor, // 🌟 نص أبيض ناصع في الداكن والأخضر العميق
                  ),
                ),
                subtitle: Text(
                  "$surahTitle • آية $ayahNum",
                  style: TextStyle(fontSize: 11, color: subtitleColor),
                ),
                onTap: () {
                  Navigator.pop(dialogContext);
                  Clipboard.setData(ClipboardData(text: "$cleanText ﴿$ayahNum﴾\n《 $surahTitle • آية $ayahNum 》"));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(opt['copy_toast']!), duration: const Duration(seconds: 1)),
                  );
                },
              ),
              Divider(height: 1, color: isThemeDarkOrGreen ? Colors.white24 : Colors.black12),
              ListTile(
                leading: const Icon(Icons.image_outlined, color: Color(0xFFC5953B)),
                title: Text(
                  opt['share_card']!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor, // 🌟 نص أبيض ناصع في الداكن والأخضر العميق
                  ),
                ),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _showAyahCardDialog(cleanText, ayahNum, surahNum);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSurahIndex() {
    final currentLocale = Localizations.localeOf(context).languageCode;

    final bool isThemeDarkOrGreen = _currentTheme != 'classic';

    final Color contentColor = isThemeDarkOrGreen ? Colors.white : shadowColor;
    final Color accentColor = isThemeDarkOrGreen ? const Color(0xFFD4AF37) : const Color(0xFF8B6508);
    final Color avatarBgColor = isThemeDarkOrGreen ? Colors.white24 : shadowColor;

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor, // خلفية متكيفة
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (BuildContext sheetContext) => Directionality(
        textDirection: ui.TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(currentLocale == 'ar' ? "فهرس السور" : "Surah Index", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isThemeDarkOrGreen ? const Color(0xFFCFB53B) : contentColor)),
              Divider(color: contentColor.withValues(alpha: 0.3)),
              Expanded(
                child: ListView.builder(
                  itemCount: 114,
                  itemBuilder: (context, index) {
                    var surah = _allSurahs.isNotEmpty && index < _allSurahs.length ? _allSurahs[index] : {};
                    int sNum = index + 1;
                    int pageNum = surah['page'] ?? 1;

                    String displayName = currentLocale == 'ar'
                        ? (sNum == 102 ? String.fromCharCode(0xE102) : String.fromCharCode(0xE000 + sNum))
                        : (sNum >= 1 && sNum <= _QuranPageScreenState.englishSurahNames.length ? _QuranPageScreenState.englishSurahNames[sNum - 1] : "Surah $sNum");

                    return ListTile(
                      leading: CircleAvatar(backgroundColor: avatarBgColor, child: Text("$sNum", style: const TextStyle(color: Colors.white, fontSize: 12))),
                      title: Text(
                        displayName,
                        style: TextStyle(
                          fontFamily: currentLocale == 'ar' ? 'SurahNameV2' : 'ScheherazadeBold',
                          fontSize: currentLocale == 'ar' ? 25 : 18,
                          color: contentColor,
                          fontWeight: currentLocale == 'ar' ? FontWeight.normal : FontWeight.bold,
                        ),
                      ),
                      trailing: Text("$pageNum", style: TextStyle(fontWeight: FontWeight.bold, color: accentColor)),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _jumpToValidPage(pageNum);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
