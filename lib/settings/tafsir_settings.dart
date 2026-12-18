import 'package:flutter/material.dart';
import 'package:nour_al_huda/core/app_localizations.dart';
import 'package:nour_al_huda/core/db_helper.dart';
import 'settings_common.dart';

// قسم "التفسير الافتراضي والتحميل أوفلاين" في الإعدادات (اختيار الكتاب + تحميله).
// الكتاب المختار يبقى في شاشة الإعدادات لأنه يُحفظ مع باقي الإعدادات؛ أما حالة التحميل فهنا.

const Map<String, Map<String, String>> _tafsirStrings = {
  'ar': {
    'tafsir_download': 'تنزيل للقراءة بلا إنترنت',
    'tafsir_done': '✅ تم تنزيل التفسير أوفلاين!',
    'tafsir_error': '❌ خطأ',
  },
  'en': {
    'tafsir_download': 'Download for offline reading',
    'tafsir_done': '✅ Tafsir downloaded for offline use!',
    'tafsir_error': '❌ Error',
  },
  'fr': {
    'tafsir_download': 'Télécharger pour lire hors ligne',
    'tafsir_done': '✅ Tafsir téléchargé hors ligne !',
    'tafsir_error': '❌ Erreur',
  },
  'hi': {
    'tafsir_download': 'ऑफ़लाइन पढ़ने के लिए डाउनलोड करें',
    'tafsir_done': '✅ तफ़सीर ऑफ़लाइन डाउनलोड हो गई!',
    'tafsir_error': '❌ त्रुटि',
  },
};

class TafsirSettingsBody extends StatefulWidget {
  final SetPalette p;
  final String lang;
  final String selectedId;
  final ValueChanged<String> onSelect;

  const TafsirSettingsBody({
    super.key,
    required this.p,
    required this.lang,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  State<TafsirSettingsBody> createState() => _TafsirSettingsBodyState();
}

class _TafsirSettingsBodyState extends State<TafsirSettingsBody> {
  bool _isDownloadingTafseer = false;
  double _downloadProgress = 0.0;

  Map<String, String> get _t => _tafsirStrings[widget.lang] ?? _tafsirStrings['ar']!;
  SetPalette get p => widget.p;

  Future<void> _downloadTafsir() async {
    setState(() {
      _isDownloadingTafseer = true;
      _downloadProgress = 0.0;
    });
    final BuildContext currentContext = context;
    try {
      await QuranDbHelper.downloadFullBook(
        bookId: widget.selectedId,
        onProgress: (progress) {
          if (mounted) setState(() => _downloadProgress = progress);
        },
      );
      if (!currentContext.mounted) return;
      ScaffoldMessenger.of(currentContext).showSnackBar(
        SnackBar(content: Text(_t['tafsir_done']!), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!currentContext.mounted) return;
      ScaffoldMessenger.of(currentContext).showSnackBar(
        SnackBar(content: Text("${_t['tafsir_error']}: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isDownloadingTafseer = false);
    }
  }

  String _tafsirLabel(TafseerBook b, AppLocalizations? loc) {
    if (b.id == 'muyassar') return loc?.translate('tafsir_muyassar') ?? b.name;
    if (b.id == 'jalalayn') return loc?.translate('tafsir_jalalayn') ?? b.name;
    return (widget.lang == 'ar' || b.en.isEmpty) ? b.name : b.en;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        setChoiceGrid(
          p,
          [for (final TafseerBook b in QuranDbHelper.tafseerBooks) (b.id, _tafsirLabel(b, localization))],
          widget.selectedId,
              (String id) => widget.onSelect(id),
        ),
        const SizedBox(height: 14),
        if (_isDownloadingTafseer)
          Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _downloadProgress <= 0 ? null : _downloadProgress,
                  minHeight: 9,
                  backgroundColor: p.gold.withValues(alpha: 0.18),
                  valueColor: AlwaysStoppedAnimation<Color>(p.gold),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "${(_downloadProgress * 100).toStringAsFixed(0)}%",
                style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 12.5, fontWeight: FontWeight.bold, color: p.gold),
              ),
            ],
          )
        else
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _downloadTafsir,
              child: Ink(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                decoration: BoxDecoration(
                  color: p.gold.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.download_rounded, color: p.gold, size: 22),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _t['tafsir_download']!,
                        style: TextStyle(fontFamily: 'KSARegularBold', fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}