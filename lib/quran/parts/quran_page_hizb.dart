part of '../quran_screen.dart';

// ignore_for_file: invalid_use_of_protected_member

extension _QuranPageHizb on _QuranPageScreenState {
  int _getJuzNumber(int page) {
    final List<int> juzPages = [
      1, 22, 42, 62, 82, 102, 122, 142, 162, 182,
      202, 222, 242, 262, 282, 302, 322, 342, 362, 382,
      402, 422, 442, 462, 482, 502, 522, 542, 562, 582
    ];

    for (int i = juzPages.length - 1; i >= 0; i--) {
      if (page >= juzPages[i]) {
        return i + 1;
      }
    }
    return 1;
  }

  // نوع الربع الذي تبدأ به الآية: 0 بداية حزب، 1 ربع، 2 نصف، 3 ثلاثة أرباع، أو -1 إن لم تكن بداية ربع
  int _rubKindOf(int surah, int ayah) {
    if (surah < 1 || surah > 114 || ayah < 1) return -1;
    final int? idx = _QuranPageScreenState._rubIndexByAyahId[_QuranPageScreenState._surahOffsets[surah - 1] + ayah];
    return idx == null ? -1 : idx % 4;
  }

  void _triggerHizbBar() {
    _hizbBarTimer?.cancel();
    if (!mounted) return;
    final HizbPageInfo? info = _hizbInfoForPage(_currentPage);
    if (info == null || info.marks.isEmpty) {
      if (_hizbBarVisible) setState(() => _hizbBarVisible = false);
      return;
    }
    setState(() {
      _hizbBarMarks = info.marks;
      _hizbBarVisible = true;
    });
    _hizbBarTimer = Timer(_QuranPageScreenState._hizbBarShowFor, () {
      if (mounted) setState(() => _hizbBarVisible = false);
    });
  }

  HizbPageInfo? _hizbInfoForPage(int page) {
    final HizbPageInfo? cached = _hizbPageCache[page];
    if (cached != null) return cached;

    final List<Map<String, dynamic>>? verses = _pagesMap[page];
    if (verses == null || verses.isEmpty) return null;

    int firstId = 1 << 30;
    int lastId = 0;
    for (final Map<String, dynamic> v in verses) {
      final int s = (v['surah_num'] as num?)?.toInt() ?? 0;
      final int a = (v['ayah_num'] as num?)?.toInt() ?? 0;
      if (s < 1 || s > 114 || a < 1) continue;
      final int id = _QuranPageScreenState._surahOffsets[s - 1] + a;
      if (id < firstId) firstId = id;
      if (id > lastId) lastId = id;
    }
    if (lastId == 0) return null;

    // الربع الذي تبدأ به الصفحة: آخر ربع يبدأ عند آية <= أول آية في الصفحة
    int k = 0;
    for (int i = 0; i < _QuranPageScreenState._rubStartAyahIds.length; i++) {
      if (_QuranPageScreenState._rubStartAyahIds[i] <= firstId) {
        k = i;
      } else {
        break;
      }
    }

    // علامات الأرباع الواقعة داخل هذه الصفحة
    final List<int> marks = [
      for (int i = 0; i < _QuranPageScreenState._rubStartAyahIds.length; i++)
        if (_QuranPageScreenState._rubStartAyahIds[i] >= firstId && _QuranPageScreenState._rubStartAyahIds[i] <= lastId) i,
    ];

    final HizbPageInfo info = HizbPageInfo(hizb: k ~/ 4 + 1, segment: k % 4, marks: marks);
    _hizbPageCache[page] = info;
    return info;
  }

  String _hizbDigits(int n, String lang) {
    final String s = n.toString();
    if (lang != 'ar') return s;
    const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s.split('').map((String ch) => ar[int.parse(ch)]).join();
  }

  Widget _buildHizbBar() {
    if (_hizbBarMarks.isEmpty) return const SizedBox.shrink();

    final String lang = Localizations.localeOf(context).languageCode;
    final List<String> kinds = _QuranPageScreenState._hizbKindTemplates[lang] ?? _QuranPageScreenState._hizbKindTemplates['ar']!;

    final bool isDarkTheme = _currentTheme != 'classic';
    final Color pillColor = switch (_currentTheme) {
      'dark' => const Color(0xFF1F1F1F),
      'green' => const Color(0xFF16331A),
      'colorful' => const Color(0xFF1E293B),
      _ => Colors.white,
    };
    final Color borderColor = switch (_currentTheme) {
      'dark' => const Color(0xFF555555),
      'green' => const Color(0xFF2E7D32),
      'colorful' => const Color(0xFF3B5BDB),
      _ => const Color(0xFF8D6E63),
    };
    final Color textColor = isDarkTheme ? Colors.white : const Color(0xFF3E2723);
    final Color accentColor = isDarkTheme ? const Color(0xFFFFD700) : const Color(0xFFB8860B);

    final List<InlineSpan> spans = [];
    for (int i = 0; i < _hizbBarMarks.length; i++) {
      final int k = _hizbBarMarks[i];
      final int hizb = k ~/ 4 + 1;
      final int kind = k % 4;
      if (i > 0) {
        spans.add(TextSpan(
          text: '   •   ',
          style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, color: textColor.withValues(alpha: 0.5)),
        ));
      }
      spans.add(TextSpan(text: '۞ ', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 17, color: accentColor)));
      spans.add(TextSpan(
        text: kinds[kind].replaceAll('{n}', _hizbDigits(hizb, lang)),
        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 14, height: 1.3, color: textColor, fontWeight: FontWeight.w800),
      ));
    }

    final Widget appIcon = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        color: _QuranPageScreenState._appIconBackground,
        child: Transform.scale(
          scale: _QuranPageScreenState._appIconZoom,
          child: Image.asset(
            _QuranPageScreenState._appIconAsset,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stack) {
              debugPrint('تعذّر تحميل أيقونة الشريط (${_QuranPageScreenState._appIconAsset}): $error');
              return Icon(Icons.menu_book_rounded, size: 18, color: accentColor);
            },
          ),
        ),
      ),
    );

    return Positioned(
      bottom: 40,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: AnimatedSlide(
          offset: _hizbBarVisible ? Offset.zero : const Offset(0, 1.8),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: _hizbBarVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 350),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: pillColor.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: borderColor, width: 1.2),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: ui.TextDirection.rtl,
                  children: [
                    appIcon,
                    const SizedBox(width: 10),
                    Text.rich(
                      TextSpan(children: spans),
                      textDirection: ui.TextDirection.rtl,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
