part of '../quran_screen.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _QuranPageVerses on _QuranPageScreenState {
  Widget _buildQuranPage(int pageNum) {
    List<Map<String, dynamic>> verses = List<Map<String, dynamic>>.from(_pagesMap[pageNum] ?? []);
    List<Widget> pageElements = [];
    List<Map<String, dynamic>> currentSurahVerses = [];

    for (int i = 0; i < verses.length; i++) {
      var v = verses[i];
      if (v['ayah_num'].toString() == "1") {
        if (currentSurahVerses.isNotEmpty) {
          // الآية التالية هي أول آية في سورة جديدة، إذن هذه الكتلة تنتهي بنهاية سورة
          pageElements.add(_buildVersesBlock(currentSurahVerses, isSurahEnd: true));
          currentSurahVerses = [];
        }
        pageElements.add(_buildSurahHeaderCard(v['name_ar'] ?? "", int.tryParse(v['surah_num'].toString()) ?? 1));
      }
      currentSurahVerses.add(v);
    }
    if (currentSurahVerses.isNotEmpty) {
      final List<Map<String, dynamic>>? nextPageVerses = _pagesMap[pageNum + 1];
      final bool nextPageStartsSurah = nextPageVerses != null &&
          nextPageVerses.isNotEmpty &&
          nextPageVerses.first['ayah_num'].toString() == "1";
      final bool isLastPageOfMushaf = (pageNum >= 604);
      pageElements.add(_buildVersesBlock(currentSurahVerses, isSurahEnd: nextPageStartsSurah || isLastPageOfMushaf));
    }
    pageElements.add(const SizedBox(height: 50));
    final bool isSpecialPage = (pageNum == 1 || pageNum == 2);
    final String frameAsset = isSpecialPage ? 'assets/images/28.png' : 'assets/images/29.png';
    // 🌟 الصفحات العادية بإطار ذهبي مرسوم؛ صفحتا 1 و2 تبقيان بإطارهما المزخرف الأصلي
    final bool usePaintedFrame = _QuranPageScreenState._usePaintedPageFrame && !isSpecialPage;
    final EdgeInsets pagePadding = isSpecialPage
        ? const EdgeInsets.fromLTRB(25.0, 40.0, 25.0, 45.0)
        : (usePaintedFrame
        ? const EdgeInsets.fromLTRB(9.5, 13.0, 9.5, 14.0)
        : const EdgeInsets.fromLTRB(8.0, 15.0, 8.0, 35.0));

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(usePaintedFrame ? 3.0 : 5.0),
              child: usePaintedFrame
                  ? CustomPaint(painter: PageFramePainter(theme: _currentTheme, bookOnRight: pageNum.isOdd))
                  : Image.asset(frameAsset, fit: BoxFit.fill),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: pagePadding,
              child: QuranPageBody(
                pageController: _pageController,
                isHorizontal: _isHorizontalScroll,
                children: pageElements,
              ),
            ),
          ),
          // 🌟 رقم الصفحة داخل كتاب مفتوح: الصفحة الفردية يمين (اليمنى مظلَّلة)، والزوجية يسار (اليسرى مظلَّلة)
          Positioned(
            bottom: _QuranPageScreenState._pageBookBottom,
            right: pageNum.isOdd ? _QuranPageScreenState._pageBookSideGap : null,
            left: pageNum.isOdd ? null : _QuranPageScreenState._pageBookSideGap,
            child: _buildPageNumberBook(
              "$pageNum",
              shadeRight: pageNum.isOdd,
              // الثيمات الداكنة والأخضر والملوّن صفحاتها داكنة (نصها أبيض)، فتأخذ الكتاب الذهبي والرقم الأبيض
              accent: _currentTheme != 'classic' ? const Color(0xFFFFD700) : const Color(0xFF817522),
              numberColor: _currentTheme != 'classic' ? Colors.white : const Color(0xFF3E2723),
              backdrop: usePaintedFrame ? pagePanelColorsFor(_currentTheme).last : null, // يقطع خط الإطار خلف الكتاب
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageNumberBook(String text, {required bool shadeRight, required Color accent, required Color numberColor, Color? backdrop}) {
    return SizedBox(
      width: _QuranPageScreenState._pageBookWidth,
      height: _QuranPageScreenState._pageBookHeight,
      child: CustomPaint(
        painter: OpenBookPainter(color: accent, shadeRight: shadeRight, backdrop: backdrop),
        // الرقم في وسط الصفحة المظلَّلة لوضوح التباين
        child: Align(
          alignment: Alignment(shadeRight ? 0.5 : -0.5, 0.0),
          child: SizedBox(
            width: _QuranPageScreenState._pageBookWidth * 0.52,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: TextStyle(
                  fontFamily: 'DigitalKhat',
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                  color: numberColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  FontWeight _getTextWeight() {
    switch (selectedFontWeight) {
      case 'Bold': return FontWeight.bold;
      case 'blackBold': return FontWeight.w900;
      case 'Normal':
      default: return FontWeight.normal;
    }
  }

  // يفرد الـ spans المتداخلة إلى قائمة أوراق مع الحفاظ على الأنماط
  void _flattenSpans(InlineSpan span, TextStyle? inherited, List<InlineSpan> out) {
    if (span is TextSpan) {
      final TextStyle? style = inherited == null ? span.style : inherited.merge(span.style);
      if (span.text != null && span.text!.isNotEmpty) {
        out.add(TextSpan(text: span.text, style: style, recognizer: span.recognizer));
      }
      if (span.children != null) {
        for (final c in span.children!) {
          _flattenSpans(c, style, out);
        }
      }
    } else {
      out.add(span); // WidgetSpan يُحسب كحرف واحد
    }
  }

  // يعيد الجزء الذي يبدأ من موضع نصي معيّن
  List<InlineSpan> _spansFromOffset(List<InlineSpan> leaves, int offset) {
    final List<InlineSpan> result = [];
    int pos = 0;
    for (final leaf in leaves) {
      final int len = (leaf is TextSpan) ? (leaf.text?.length ?? 0) : 1;
      final int end = pos + len;
      if (end <= offset) {
        // قبل نقطة القسم: تجاهله
      } else if (pos >= offset) {
        result.add(leaf);
      } else if (leaf is TextSpan) {
        result.add(TextSpan(text: leaf.text!.substring(offset - pos), style: leaf.style, recognizer: leaf.recognizer));
      }
      pos = end;
    }
    return result;
  }

  // مستشعر الضغط المطوّل لعلامة الآية (يُنشأ مرة واحدة لكل آية ويُتلف في dispose)
  LongPressGestureRecognizer _ayahRecognizerFor(Map<String, dynamic> v) {
    final String key = "${v['surah_num']}:${v['ayah_num']}";
    final rec = _ayahRecognizers.putIfAbsent(key, () => LongPressGestureRecognizer());
    rec.onLongPress = () {
      HapticFeedback.heavyImpact();
      _showAyahOptionsBottomSheet(v);
    };
    return rec;
  }

  // نص الآيات: محاذاة كاملة لكل الأسطر، والسطر الأخير يُوسَّط:
  // - في نهاية كل سورة.
  // - وفي نهاية كل صفحة (حتى في منتصف السورة) إذا كان _QuranPageScreenState._centerLastLineOfEveryPage = true.
  Widget _buildVersesText({required TextSpan span, required bool isEndOfSurah}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxW = constraints.maxWidth;

        Widget plain([TextAlign align = TextAlign.justify]) => RichText(
          textAlign: align,
          textDirection: ui.TextDirection.rtl,
          text: span,
        );

        final TextPainter tp = TextPainter(
          text: span,
          textDirection: ui.TextDirection.rtl,
          textAlign: TextAlign.justify,
        )..layout(maxWidth: maxW);

        final lines = tp.computeLineMetrics();
        if (lines.isEmpty || !maxW.isFinite) {
          tp.dispose();
          return plain();
        }

        final last = lines.last;

        // لا حاجة لأي معالجة: يبقى العرض الأصلي
        if (!isEndOfSurah && !_QuranPageScreenState._centerLastLineOfEveryPage) {
          tp.dispose();
          return plain();
        }

        // سطر واحد فقط: يُوسَّط كاملاً
        if (lines.length == 1) {
          tp.dispose();
          return plain(_QuranPageScreenState._surahLastLineAlign);
        }

        final int totalLen = span.toPlainText(includePlaceholders: true).length;
        final double fullH = tp.height;
        final prev = lines[lines.length - 2];
        final double lastTop = last.baseline - last.ascent;
        final double prevBottom = prev.baseline + prev.descent;
        final double clipH = ((prevBottom + lastTop) / 2).clamp(0.0, fullH);
        final double gap = (lastTop - clipH).clamp(0.0, double.infinity);
        // بداية السطر الأخير: نسأل الـ TextPainter عن حدود السطر الذي يحوي آخر حرف
        final int splitOffset = tp.getLineBoundary(TextPosition(offset: totalLen - 1)).start;
        tp.dispose();

        if (splitOffset <= 0 || splitOffset >= totalLen) {
          debugPrint("آخر سطر: تعذّر التقسيم splitOffset=$splitOffset totalLen=$totalLen lines=${lines.length}");
          return plain();
        }

        final List<InlineSpan> leaves = [];
        _flattenSpans(span, null, leaves);
        final List<InlineSpan> lastLineSpans = _spansFromOffset(leaves, splitOffset);
        if (lastLineSpans.isEmpty) {
          debugPrint("آخر سطر: لا توجد spans للسطر الأخير splitOffset=$splitOffset");
          return plain();
        }

        final Widget lastLineWidget = RichText(
          textAlign: _QuranPageScreenState._surahLastLineAlign,
          textDirection: ui.TextDirection.rtl,
          text: TextSpan(children: lastLineSpans),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // كل الأسطر ما عدا الأخير: نفس النص المحاذى تماماً، مقصوص عند بداية السطر الأخير
            SizedBox(
              height: clipH,
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: fullH,
                  child: plain(),
                ),
              ),
            ),
            SizedBox(height: gap),
            lastLineWidget,
          ],
        );
      },
    );
  }

  Widget _buildVersesBlock(List<Map<String, dynamic>> versesList, {bool isSurahEnd = false}) {
    if (versesList.isEmpty) return const SizedBox.shrink();

    final bool isDark = (_currentTheme == 'dark');
    final bool isGreen = (_currentTheme == 'green');
    final bool isColorful = (_currentTheme == 'colorful');
    final bool isThemeDarkOrGreenOrColorful = isDark || isGreen || isColorful;




    // 🌟 اشتقاق الألوان لحظياً وديناميكياً حسب الثيم الحالي لضمان التحديث الفوري
    final Color dynamicCardColor = switch (_currentTheme) {
      'dark' => const Color(0xFF1F1F1F),
      'green' => const Color(0xFF16331A),
      'colorful' => const Color(0xFF1E293B),
      _ => Colors.white,
    };

    final Color dynamicShadowColor = switch (_currentTheme) {
      'dark' => const Color(0xFF333333),
      'green' => const Color(0xFF1B5E20),
      'colorful' => const Color(0xFF1E3A8A),
      _ => const Color(0xFF5D4037),
    };

    int surahNum = versesList.first['surah_num'] ?? 0;
    bool isStartOfSurah = versesList.any((v) => v['ayah_num'] == 1);
    bool showBasmalahHeader = (surahNum != 1 && surahNum != 9 && isStartOfSurah);
    // هل يحتوي هذا المقطع على آخر آية في السورة؟ (لتوسيط السطر الأخير)
    final int lastAyahOfSurah = (surahNum >= 1 && surahNum <= 114) ? _QuranPageScreenState._surahAyahCounts[surahNum - 1] : -1;
    final bool isEndOfSurah = isSurahEnd || versesList.any((v) => v['ayah_num'].toString() == lastAyahOfSurah.toString());

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4.0),
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(border: Border.all(color: dynamicShadowColor, width: 1.5), borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: dynamicCardColor, // 🌟 يتغير لحظياً مع اختيار الثيم
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: dynamicShadowColor.withValues(alpha: 0.08), blurRadius: 6, spreadRadius: 1)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showBasmalahHeader)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Center(
                  child: Text(
                    ":",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'BesmallahFont',
                      fontSize: 50.0,
                      color: isThemeDarkOrGreenOrColorful ? const Color(0xFFFFD700) : const Color(0xFF817E5E),
                      height: 0.5,
                    ),
                  ),
                ),
              ),
            _buildVersesText(
              isEndOfSurah: isEndOfSurah,
              span: TextSpan(
                children: versesList.map<InlineSpan>((v) { // 🌟 هنا نستخدم versesList القادمة كمعامل للدالة
                  String text = v['text'] ?? "";
                  int ayahNum = v['ayah_num'] ?? 0;
                  final bool playingNow = _audio.isCurrent(v['surah_num'], v['ayah_num']);
                  final int rubKind = _rubKindOf((v['surah_num'] as num?)?.toInt() ?? 0, ayahNum); // نوع بداية الربع أو -1

                  return TextSpan(
                    style: playingNow ? TextStyle(backgroundColor: quranHighlightFor(_currentTheme)) : null,
                    children: [
                      // 🌟 استدعاء دالة التلوين المتقدمة مع تمرير _currentTheme الحالي
                      ..._buildHighlightedTextSpans(
                        text,
                        isThemeDarkOrGreenOrColorful,
                        _currentFontSize,
                        _selectedFont,
                        _currentTheme,
                        rubKind: rubKind,
                      ),

                      // رقم الآية: TextSpan عادي (بدل WidgetSpan) ليبقى ترتيب الأرقام صحيحاً في النص RTL
                      ..._ayahMarkerSpans(ayahNum, isThemeDarkOrGreenOrColorful, _ayahRecognizerFor(v)),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🌟 فاصل الآية: القوسان ذهبيان أكبر، والرقم أصغر بلون مغاير (كلها TextSpan للحفاظ على ترتيب RTL)
  List<InlineSpan> _ayahMarkerSpans(int ayahNum, bool darkish, GestureRecognizer? recognizer) {
    final Color bracketColor = darkish ? const Color(0xFFFFD700) : const Color(0xFFC5953B);
    final Color numberColor = darkish ? const Color(0xFFFFF3C4) : const Color(0xFF5D4037);
    TextStyle style(double factor, Color color) => TextStyle(
      inherit: false,
      fontFamily: 'ScheherazadeBold',
      fontSize: _currentFontSize * factor,
      color: color,
      fontWeight: FontWeight.bold,
    );
    return [
      TextSpan(text: "\u200F﴿", style: style(0.9, bracketColor), recognizer: recognizer),
      TextSpan(text: "$ayahNum", style: style(0.62, numberColor), recognizer: recognizer),
      TextSpan(text: "﴾\u200F ", style: style(0.9, bracketColor), recognizer: recognizer),
    ];
  }

  // 🌟 ترويسة السورة المرسومة: حلقة ذهبية، لوحة بتدرج الثيم، واسم السورة بين زخرفتين
  Widget _buildPaintedSurahHeader(String displayName, bool isArabic) {
    final List<Color> panel = surahPlaqueColorsFor(_currentTheme);
    final bool darkish = _currentTheme != 'classic';
    final Color nameColor = darkish ? const Color(0xFFFFD700) : const Color(0xFF5D4037);

    Widget fadeLine(bool fromRight) => Expanded(
      child: Container(
        height: 1.3,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: fromRight ? Alignment.centerRight : Alignment.centerLeft,
            end: fromRight ? Alignment.centerLeft : Alignment.centerRight,
            colors: [const Color(0xFFD4AF37).withValues(alpha: 0.0), const Color(0xFFD4AF37)],
          ),
        ),
      ),
    );
    Widget diamond() => Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: const Color(0xFFD4AF37),
          border: Border.all(color: const Color(0xFF8B6508), width: 0.7),
        ),
      ),
    );

    return Container(
      margin: const EdgeInsets.only(top: 4.0, bottom: 2.0, left: 10.0, right: 10.0),
      padding: const EdgeInsets.all(2.2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: kGoldRing),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: panel),
        ),
        child: Row(
          children: [
            fadeLine(true),
            const SizedBox(width: 8),
            diamond(),
            const SizedBox(width: 10),
            Flexible(
              flex: 0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    displayName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: isArabic ? 'SurahNameV2' : 'ScheherazadeBold',
                      fontSize: isArabic ? 40 : 18,
                      height: 1.2,
                      color: nameColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            diamond(),
            const SizedBox(width: 8),
            fadeLine(false),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahHeaderCard(String surahName, int surahNumber) {
    final currentLocale = Localizations.localeOf(context).languageCode;
    final bool isDark = (_currentTheme == 'dark');
    final bool isGreen = (_currentTheme == 'green');

    String displayName;
    if (currentLocale == 'ar') {
      displayName = surahNumber == 102 ? String.fromCharCode(0xE102) : String.fromCharCode(0xE000 + surahNumber);
    } else {
      displayName = (surahNumber >= 1 && surahNumber <= _QuranPageScreenState.englishSurahNames.length) ? _QuranPageScreenState.englishSurahNames[surahNumber - 1] : "Surah $surahNumber";
    }

    if (_QuranPageScreenState._usePaintedPageFrame) return _buildPaintedSurahHeader(displayName, currentLocale == 'ar');

    return Container(
      margin: const EdgeInsets.only(top: 2.0, bottom: 0.5, left: 10.0, right: 10.0),
      height: 65,
      decoration: const BoxDecoration(
        image: DecorationImage(image: AssetImage('assets/images/30.png'), fit: BoxFit.fill),
      ),
      alignment: Alignment.center,
      child: SizedBox(
        width: 200,
        height: 50,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 0.0),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF252525).withValues(alpha: 0.95)
                : (isGreen ? const Color(0xFF16331A).withValues(alpha: 0.95) : Colors.white.withValues(alpha: 0.85)),
            borderRadius: BorderRadius.circular(6.0),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 1, offset: Offset(0, 1))],
          ),
          child: Text(
            displayName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: currentLocale == 'ar' ? 'SurahNameV2' : 'ScheherazadeBold',
              fontSize: currentLocale == 'ar' ? 45 : 18,
              color: (isDark || isGreen) ? const Color(0xFFFFD700) : shadowColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // تصميم عنصر القائمة المضغوط المطابق للنافذة الجانبية
  Widget _buildCompactMenuOption({required IconData icon, required String title, required Color color, required VoidCallback onTap}) {
    // 🌟 إذا لم يكن الثيم كلاسيكي (أي أنه أخضر عميق أو داكن)، فالنص أبيض ناصع 100%
    final bool isNotClassic = _currentTheme != 'classic';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.25)),
              color: color.withValues(alpha: 0.04),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 10),
                // 🌟 النص يظهر أبيض ناصعاً وواضحاً جداً في الثيمين الداكن والأخضر العميق
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isNotClassic ? Colors.white : shadowColor,
                      fontFamily: _QuranPageScreenState._uiFont,
                    ),
                  ),
                ),
                // 🌟 السهم الجانبي متكيف بوضوح تام
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: (isNotClassic ? Colors.white70 : shadowColor).withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<InlineSpan> _buildHighlightedTextSpans(String text, bool isThemeDarkOrGreenOrColorful, double fontSize, String selectedFont, String currentTheme, {int rubKind = -1}) {
    const List<String> divineNames = ['الله', 'اللَّه', 'للَّه', 'باللَّه', 'واللَّه', 'فاللَّه', 'لله', 'بالله', 'والله', 'فالله'];
    const List<String> husnaNames = ['الرحمن', 'الرحيم', 'السميع', 'البصير', 'العليم', 'الحكيم', 'الغفور', 'اللطيف', 'الخبير', 'العظيم'];
    const List<String> top5Frequent = ['من', 'في', 'على', 'أن', 'لا'];

    List<String> words = text.split(' ');
    List<InlineSpan> spans = [];

    // 🌟 آية سجدة؟ (تحتوي على العلامة ۩)
    final bool isSajdah = text.contains(_QuranPageScreenState._sajdahMark);
    final Color sajdahAyahColor = _QuranPageScreenState._sajdahAyahColors[currentTheme] ?? _QuranPageScreenState._sajdahAyahColors['classic']!;
    final Color sajdahMarkColor = _QuranPageScreenState._sajdahMarkColors[currentTheme] ?? _QuranPageScreenState._sajdahMarkColors['classic']!;

    // 🌟 بداية ربع: نضع علامة ۞ ملونة في أول الآية (نزيل أي علامة موجودة في النص لنوحّد مكانها
    // ونكمّل الأرباع التي تنقصها العلامة في القاعدة)، ثم نلوّن أول كلمات الآية بلون نوع الربع
    final bool isRubStart = rubKind >= 0;
    final Color rubColor = isRubStart
        ? (_QuranPageScreenState._rubKindColors[currentTheme] ?? _QuranPageScreenState._rubKindColors['classic']!)[rubKind]
        : Colors.transparent;
    if (isRubStart) {
      words = text.replaceAll(_QuranPageScreenState._hizbSignMark, ' ').split(' ').where((String w) => w.trim().isNotEmpty).toList();
      spans.add(TextSpan(
        text: '${_QuranPageScreenState._hizbSignMark} ',
        style: TextStyle(fontFamily: selectedFont, fontSize: fontSize, height: 2.2, color: rubColor, fontWeight: FontWeight.w900),
      ));
    }

    // 🌟 التصحيح هنا: استخدام String بدلاً من int
    for (int wi = 0; wi < words.length; wi++) {
      final String word = words[wi];
      String cleanWord = word.replaceAll(_QuranPageScreenState._harakatRegex, '');

      bool isAllah = divineNames.any((name) => word.contains(name) || cleanWord.contains('الله'));
      bool isHusna = husnaNames.any((name) => cleanWord.contains(name));
      bool isFrequent = top5Frequent.any((freq) => cleanWord == freq);

      Color textColor;
      FontWeight fontWeight;

      if (isAllah) {
        if (currentTheme == 'colorful') {
          textColor = const Color(0xFF00FFFF);
        } else if (currentTheme == 'classic') {
          textColor = const Color(0xFFD4AF37);
        } else {
          textColor = const Color(0xFFFFD700);
        }
        fontWeight = FontWeight.w900;
      } else if (isHusna) {
        if (currentTheme == 'colorful') {
          textColor = const Color(0xFFFF79C6);
        } else {
          textColor = isThemeDarkOrGreenOrColorful ? const Color(0xFFFFB86C) : const Color(0xFF8B4513);
        }
        fontWeight = FontWeight.bold;
      } else if (isFrequent) {
        if (currentTheme == 'colorful') {
          textColor = const Color(0xFF50FA7B);
        } else {
          textColor = isThemeDarkOrGreenOrColorful ? const Color(0xFF8BE9FD) : const Color(0xFF556B2F);
        }
        fontWeight = FontWeight.w600;
      } else {
        textColor = isSajdah
            ? sajdahAyahColor
            : (isThemeDarkOrGreenOrColorful ? Colors.white : const Color(0xFF1A1A1A));
        fontWeight = _getTextWeight();
      }

      // 🌟 كلمات بداية الربع: لون الربع يغلب اللون العادي والكلمات الشائعة، وتبقى ألوان الجلالة وأسماء الله الحسنى
      if (isRubStart && wi < _QuranPageScreenState._rubHighlightWords && !isAllah && !isHusna) {
        textColor = rubColor;
        fontWeight = FontWeight.w900;
      }

      // 🌟 الكلمة التي تحمل علامة السجدة: نفصل العلامة ونلوّنها بلون بارز
      if (isSajdah && word.contains(_QuranPageScreenState._sajdahMark)) {
        final int markIndex = word.indexOf(_QuranPageScreenState._sajdahMark);
        final String beforeMark = word.substring(0, markIndex);
        final String afterMark = word.substring(markIndex + 1);

        if (beforeMark.isNotEmpty) {
          spans.add(TextSpan(
            text: beforeMark,
            style: TextStyle(fontFamily: selectedFont, fontSize: fontSize, height: 2.2, color: textColor, fontWeight: fontWeight),
          ));
        }
        spans.add(TextSpan(
          text: _QuranPageScreenState._sajdahMark,
          style: TextStyle(
            fontFamily: selectedFont,
            fontSize: fontSize * 1.2,
            height: 2.2,
            color: sajdahMarkColor,
            fontWeight: FontWeight.w900,
          ),
        ));
        spans.add(TextSpan(
          text: "$afterMark ",
          style: TextStyle(fontFamily: selectedFont, fontSize: fontSize, height: 2.2, color: textColor, fontWeight: fontWeight),
        ));
        continue;
      }

      spans.add(
        TextSpan(
          text: "$word ",
          style: TextStyle(
            fontFamily: selectedFont,
            fontSize: fontSize,
            height: 2.2,
            color: textColor,
            fontWeight: fontWeight,
          ),
        ),
      );
    }

    return spans;
  }
}
