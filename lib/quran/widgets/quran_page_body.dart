import 'package:flutter/material.dart';

class QuranPageBody extends StatefulWidget {
  final List<Widget> children;
  final PageController pageController;
  final bool isHorizontal;

  const QuranPageBody({
    super.key,
    required this.children,
    required this.pageController,
    required this.isHorizontal,
  });

  @override
  State<QuranPageBody> createState() => _QuranPageBodyState();
}

class _QuranPageBodyState extends State<QuranPageBody> {
  final ScrollController _controller = ScrollController();
  bool _canScroll = true;
  bool _chained = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // هل محتوى الصفحة أطول من الشاشة؟ (يحدث مع الخطوط الكبيرة)
  void _measure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final can = _controller.position.maxScrollExtent > 0.5;
      if (can != _canScroll) setState(() => _canScroll = can);
    });
  }

  // عند الوصول لحافة النص نمرّر السحب إلى PageView ليتحرك للصفحة التالية/السابقة
  bool _onScroll(ScrollNotification n) {
    if (widget.isHorizontal) return false;
    final pc = widget.pageController;
    if (!pc.hasClients) return false;

    if (n is OverscrollNotification && n.dragDetails != null) {
      final pos = pc.position;
      pos.jumpTo((pos.pixels + n.overscroll).clamp(pos.minScrollExtent, pos.maxScrollExtent));
      _chained = true;
    } else if (n is ScrollEndNotification && _chained) {
      _chained = false;
      final page = pc.page ?? 0.0;
      final v = n.dragDetails?.primaryVelocity ?? 0.0;
      final int target = v < -300 ? page.ceil() : (v > 300 ? page.floor() : page.round());
      pc.animateToPage(
        target.clamp(0, 603),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    _measure();

    final ScrollPhysics physics = widget.isHorizontal
        ? const BouncingScrollPhysics()
        : (_canScroll ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics());

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: ListView(
        controller: _controller,
        physics: physics,
        children: widget.children,
      ),
    );
  }
}


// معلومات الحزب لصفحة من المصحف
class HizbPageInfo {
  final int hizb;       // رقم الحزب الذي تبدأ به الصفحة (1..60)
  final int segment;    // الربع الحالي داخل الحزب (0..3)
  final List<int> marks; // فهارس علامات الأرباع الواقعة داخل الصفحة (0..239)

  const HizbPageInfo({required this.hizb, required this.segment, required this.marks});
}

// رسم كتاب مفتوح: صفحتان بحافة علوية منحنية وانخفاض خفيف عند المنتصف، مع سماكة الأوراق أسفله.
// نصف الكتاب (الأيمن أو الأيسر) مظلَّل ليدل على جهة الصفحة الحالية.
