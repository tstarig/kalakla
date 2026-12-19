// مصحف المدينة الشائع يتكون من 604 صفحات.
const int quranTotalPages = 604;

List<int> parseValidBookmarkPages(List<String> values) {
  final pages = <int>{};
  for (final value in values) {
    final page = int.tryParse(value.trim());
    if (page != null && page >= 1 && page <= quranTotalPages) {
      pages.add(page);
    }
  }
  final result = pages.toList()..sort();
  return result;
}

// ==========================================
// 🌟 أدوات التصميم المشتركة لشاشات الفهرس والمرجعيات
// ==========================================


// ==========================================
// 1. شاشة فهرس السور والمرجعيات (SurahIndexScreen)
