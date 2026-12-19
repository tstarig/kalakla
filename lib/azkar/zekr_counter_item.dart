import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_localizations.dart';
import '../core/translation_helper.dart';
import 'azkar_common.dart';
import 'zekr_share.dart';
import 'zekr_text.dart';

// بطاقة الذكر الواحد مع العدّاد

// ==========================================
// 4. عنصر العداد (ZekrCounterItem)
// ==========================================
class ZekrCounterItem extends StatefulWidget {
  final dynamic item;
  final double fontSize;
  final String fontFamily;
  final FontWeight textWeight;
  final String currentTheme;
  final bool inList;
  final int? index; // ترتيب الذكر داخل القسم (اختياري)
  final int? total;

  const ZekrCounterItem({
    super.key,
    required this.item,
    required this.fontSize,
    required this.fontFamily,
    required this.textWeight,
    required this.currentTheme,
    this.inList = false,
    this.index,
    this.total,
  });

  @override
  State<ZekrCounterItem> createState() => _ZekrCounterItemState();
}

class _ZekrCounterItemState extends State<ZekrCounterItem> with AutomaticKeepAliveClientMixin {
  late int count;
  late int _initialCount; // العدد الأصلي لحساب نسبة الإنجاز
  String _cachedProcessedText = ""; // 🌟 المتغير المخزن للنص المشكّل والجاهز لتجنب إعادة الحساب
  bool isLoading = true;
  String? _lastLoadedLang; // 🌟 تتبع اللغة الأخيرة لتجنب تكرار الترجمة بلا مبرر

  final ScrollController _textScrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    var rawCount = widget.item['count'] ?? "1";
    count = int.tryParse(rawCount.toString()) ?? 1;
    _initialCount = count;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadTranslationAndProcess();
  }

  @override
  void dispose() {
    _textScrollController.dispose();
    super.dispose();
  }


  // 🌟 تحديث دالة التحميل والترجمة مع شرط عدم إعادة الترجمة إلا عند تغير اللغة
  Future<void> _loadTranslationAndProcess() async {
    final String rawText = widget.item['text'] ?? "";
    final prefs = await SharedPreferences.getInstance();
    String currentLang = prefs.getString('selected_language') ?? 'ar';

    // إذا لم تتغير اللغة والنص مُجهّز مسبقاً، فلا داعي لإعادة تكرار العمليات
    if (_lastLoadedLang == currentLang && _cachedProcessedText.isNotEmpty) {
      return;
    }

    _lastLoadedLang = currentLang;
    String finalTranslatedText = rawText;

    if (!hasQuranicVerse(rawText) && currentLang != 'ar') {
      try {
        String translated = await TranslationHelper.translateText(rawText, currentLang);
        if (translated.isNotEmpty) {
          finalTranslatedText = translated;
        }
      } catch (e) {
        debugPrint("خطأ في ترجمة الذكر: $e");
      }
    }

    // تجهيز ومعالجة النص (التشكيل) مرة واحدة فقط وحفظه في الـ Cache
    final processed = processZekrText(finalTranslatedText);

    if (mounted) {
      setState(() {
        _cachedProcessedText = processed;
        isLoading = false;
      });
    }
  }


  Widget _textWrapper({required Widget child}) {
    if (widget.inList) return child;
    return Expanded(
      child: Center(
        child: Scrollbar(
          controller: _textScrollController,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _textScrollController,
            physics: const BouncingScrollPhysics(),
            child: child,
          ),
        ),
      ),
    );
  }

  // زر نسخ/مشاركة صغير بحلقة ذهبية
  Widget _smallIcon(AzkarPalette p, IconData icon, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: azkarRoundButton(p, icon, onTap, size: 42, iconSize: 20),
    );
  }

  // زر العدّ: كبسولة تمتلئ ذهبياً بنسبة الإنجاز
  Widget _buildCounterPill(AzkarPalette p, String label, double doneFraction) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        if (count > 0) {
          HapticFeedback.mediumImpact();
          setState(() => count--);
        }
      },
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: p.gold.withValues(alpha: count == 0 ? 0.35 : 0.8), width: 1.5),
          color: p.gold.withValues(alpha: 0.10),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22.5),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: doneFraction),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: v.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          const Color(0xFFFFE082).withValues(alpha: 0.55),
                          const Color(0xFFC5953B).withValues(alpha: 0.55),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: kAzkarUiFont,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: count == 0 ? p.muted : p.text,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final String theme = widget.currentTheme;
    final AzkarPalette p = AzkarPalette.of(theme);
    final String lang = Localizations.localeOf(context).languageCode;

    final Color textColor = p.text;
    final Color highlightColor = p.gold;

    final String rawText = widget.item['text'] ?? "";
    bool isQuranic = hasQuranicVerse(rawText);

    // 🌟 اعتماد النص المشكّل المخزّن مؤقتاً مباشرة دون إعادة حساب متكررة
    String currentZekrText = isLoading || _cachedProcessedText.isEmpty ? rawText : _cachedProcessedText;

    final double doneFraction = _initialCount <= 0 ? 1.0 : ((_initialCount - count) / _initialCount).clamp(0.0, 1.0);
    final AppLocalizations? loc = AppLocalizations.of(context);
    final String pillLabel = count == 0
        ? (loc?.translate('done_msg') ?? "تم بحمد الله")
        : "${loc?.translate('remaining_label') ?? "المتبقي: "}${azkarDigits(count, lang)}";

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: kAzkarGoldRing),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.14), offset: const Offset(0, 6), blurRadius: 10),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(23.5),
          gradient: LinearGradient(colors: [p.tileA, p.tileB], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                mainAxisSize: widget.inList ? MainAxisSize.min : MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.index != null && widget.total != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1.2,
                            decoration: BoxDecoration(gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.0), p.gold.withValues(alpha: 0.7)])),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFC5953B)]),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '۞ ${azkarDigits(widget.index!, lang)} / ${azkarDigits(widget.total!, lang)}',
                            style: const TextStyle(fontFamily: kAzkarUiFont, fontSize: 12, fontWeight: FontWeight.bold, color: kAzkarOnGold),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1.2,
                            decoration: BoxDecoration(gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.7), p.gold.withValues(alpha: 0.0)])),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  _textWrapper(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6.0),
                      child: Builder(
                        builder: (context) {
                          String processingText = currentZekrText;
                          List<String> virtueList = [];

                          final RegExp asteriskRegex = RegExp(r'\*(.*?)\*');
                          final Iterable<RegExpMatch> asteriskMatches = asteriskRegex.allMatches(processingText);

                          for (final match in asteriskMatches) {
                            final text = match.group(1)?.trim();
                            if (text != null && text.isNotEmpty) {
                              virtueList.add(text);
                            }
                          }
                          processingText = processingText.replaceAll(asteriskRegex, '').trim();
                          final String fullVirtueText = virtueList.join('\n');

                          final RegExp quoteRegex = RegExp(r'"(.*?)"');
                          List<Widget> contentWidgets = [];

                          List<String> parts = processingText.split(quoteRegex);
                          Iterable<RegExpMatch> quoteMatches = quoteRegex.allMatches(processingText);
                          List<String> titles = quoteMatches.map((m) => m.group(1)?.trim() ?? '').toList();

                          for (int i = 0; i < parts.length; i++) {
                            if (i > 0 && (i - 1) < titles.length && titles[i - 1].isNotEmpty) {
                              contentWidgets.add(
                                Padding(
                                  padding: const EdgeInsets.only(top: 14.0, bottom: 6.0),
                                  child: Text(
                                    titles[i - 1],
                                    textAlign: TextAlign.right,
                                    textDirection: ui.TextDirection.rtl,
                                    style: TextStyle(
                                      fontFamily: widget.fontFamily,
                                      fontSize: widget.fontSize * 1.1,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                      decorationColor: p.muted,
                                      color: count == 0 ? Colors.grey : textColor,
                                    ),
                                  ),
                                ),
                              );
                            }

                            String partText = parts[i].trim();
                            if (partText.isNotEmpty) {
                              contentWidgets.add(
                                isQuranic
                                    ? RichText(
                                  textAlign: TextAlign.center,
                                  textDirection: ui.TextDirection.rtl,
                                  text: TextSpan(
                                    children: partText.split(RegExp(r'(?=﴿)|(?<=﴾)')).map((part) {
                                      bool isVerse = part.startsWith('﴿') && part.endsWith('﴾');
                                      return TextSpan(
                                        text: isVerse ? " $part " : part,
                                        style: TextStyle(
                                          fontFamily: isVerse ? 'HafsUthmanic' : widget.fontFamily,
                                          fontSize: isVerse ? widget.fontSize * 1.35 : widget.fontSize,
                                          fontWeight: isVerse ? FontWeight.w900 : widget.textWeight,
                                          color: count == 0
                                              ? Colors.grey
                                              : (isVerse ? highlightColor : textColor),
                                          height: 2.7,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                )
                                    : RichText(
                                  textAlign: TextAlign.center,
                                  textDirection: ui.TextDirection.rtl,
                                  text: TextSpan(
                                      children: buildFormattedTextSpans(
                                        partText,
                                        TextStyle(
                                          fontFamily: widget.fontFamily,
                                          fontSize: widget.fontSize * 1.2,
                                          fontWeight: widget.textWeight,
                                          color: count == 0 ? Colors.grey : textColor,
                                          height: 2.7,
                                        ),
                                        highlightColor,
                                        theme,
                                      )
                                  ),
                                ),
                              );
                            }
                          }

                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ...contentWidgets,
                              if (fullVirtueText.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                Center(
                                  child: Container(
                                      width: 70,
                                      height: 1.5,
                                      color: highlightColor.withValues(alpha: 0.4)
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  fullVirtueText,
                                  textAlign: TextAlign.center,
                                  textDirection: ui.TextDirection.rtl,
                                  style: TextStyle(
                                    fontFamily: 'ScheherazadeBold',
                                    fontSize: (widget.fontSize * 0.85).clamp(14.0, 20.0),
                                    fontWeight: FontWeight.bold,
                                    color: p.muted,
                                    height: 1.8,
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _smallIcon(p, Icons.copy_rounded, "نسخ أو مشاركة", () => showZekrCopyOptions(context, theme: widget.currentTheme, content: currentZekrText)),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: _buildCounterPill(p, pillLabel, doneFraction),
                        ),
                      ),
                      _smallIcon(p, Icons.share_rounded, "مشاركة كبطاقة", () => showZekrShareCard(context, theme: widget.currentTheme, title: "ذكر مبارك", content: currentZekrText)),
                    ],
                  ),
                ],
              ),
            ),
            // عند اكتمال العدّ: تغشية خفيفة وعلامة إنجاز ذهبية (لا تمنع أزرار النسخ والمشاركة)
            if (count == 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      color: p.tileA.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(23.5),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 40),
                        child: azkarMedallion(p, icon: Icons.check_rounded, size: 78, filled: true),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
