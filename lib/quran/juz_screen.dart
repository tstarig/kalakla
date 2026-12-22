import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_localizations.dart';
import 'quran_screen.dart';

// ===========================================================================
// شاشة الأجزاء والأحزاب: لكل حزب بطاقة بكلمته الافتتاحية، وتحتها بداية ربعه ونصفه وثلاثة أرباعه.
// البيانات (240 ربعاً) مستخرجة من قاعدة المصحف: أول آية في كل ربع، وصفحتها الفعلية.
// ===========================================================================

class _Rub {
  final int surah;
  final int ayah;
  final int page;
  final String words; // أول كلمات الآية التي يبدأ بها الربع

  const _Rub(this.surah, this.ayah, this.page, this.words);
}

// الأرباع بالترتيب: لكل حزب أربعة (بداية الحزب، ربع، نصف، ثلاثة أرباع)
const List<_Rub> _rubs = [
  _Rub(1, 1, 1, 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ'),
  _Rub(2, 26, 5, 'إِنَّ ٱللَّهَ لَا يَسۡتَحۡيِۦٓ'),
  _Rub(2, 44, 7, 'أَتَأۡمُرُونَ ٱلنَّاسَ بِٱلۡبِرِّ وَتَنسَوۡنَ'),
  _Rub(2, 60, 9, 'وَإِذِ ٱسۡتَسۡقَىٰ مُوسَىٰ لِقَوۡمِهِۦ'),
  _Rub(2, 75, 11, 'أَفَتَطۡمَعُونَ أَن يُؤۡمِنُواْ لَكُمۡ'),
  _Rub(2, 92, 14, 'وَلَقَدۡ جَآءَكُم مُّوسَىٰ بِٱلۡبَيِّنَٰتِ'),
  _Rub(2, 106, 17, 'مَا نَنسَخۡ مِنۡ ءَايَةٍ'),
  _Rub(2, 124, 19, 'وَإِذِ ٱبۡتَلَىٰٓ إِبۡرَٰهِـۧمَ رَبُّهُۥ'),
  _Rub(2, 142, 22, 'سَيَقُولُ ٱلسُّفَهَآءُ مِنَ ٱلنَّاسِ'),
  _Rub(2, 158, 24, 'إِنَّ ٱلصَّفَا وَٱلۡمَرۡوَةَ مِن'),
  _Rub(2, 177, 27, 'لَّيۡسَ ٱلۡبِرَّ أَن تُوَلُّواْ'),
  _Rub(2, 189, 29, 'يَسۡـَٔلُونَكَ عَنِ ٱلۡأَهِلَّةِ قُلۡ'),
  _Rub(2, 203, 32, 'وَٱذۡكُرُواْ ٱللَّهَ فِيٓ أَيَّامٖ'),
  _Rub(2, 219, 34, 'يَسۡـَٔلُونَكَ عَنِ ٱلۡخَمۡرِ وَٱلۡمَيۡسِرِ'),
  _Rub(2, 233, 37, 'وَٱلۡوَٰلِدَٰتُ يُرۡضِعۡنَ أَوۡلَٰدَهُنَّ حَوۡلَيۡنِ'),
  _Rub(2, 243, 39, 'أَلَمۡ تَرَ إِلَى ٱلَّذِينَ'),
  _Rub(2, 253, 42, 'تِلۡكَ ٱلرُّسُلُ فَضَّلۡنَا بَعۡضَهُمۡ'),
  _Rub(2, 263, 44, 'قَوۡلٞ مَّعۡرُوفٞ وَمَغۡفِرَةٌ خَيۡرٞ'),
  _Rub(2, 272, 46, 'لَّيۡسَ عَلَيۡكَ هُدَىٰهُمۡ وَلَٰكِنَّ'),
  _Rub(2, 283, 49, 'وَإِن كُنتُمۡ عَلَىٰ سَفَرٖ'),
  _Rub(3, 15, 51, 'قُلۡ أَؤُنَبِّئُكُم بِخَيۡرٖ مِّن'),
  _Rub(3, 33, 54, 'إِنَّ ٱللَّهَ ٱصۡطَفَىٰٓ ءَادَمَ'),
  _Rub(3, 52, 56, 'فَلَمَّآ أَحَسَّ عِيسَىٰ مِنۡهُمُ'),
  _Rub(3, 75, 59, 'وَمِنۡ أَهۡلِ ٱلۡكِتَٰبِ مَنۡ'),
  _Rub(3, 93, 62, 'كُلُّ ٱلطَّعَامِ كَانَ حِلّٗا'),
  _Rub(3, 113, 64, 'لَيۡسُواْ سَوَآءٗ مِّنۡ أَهۡلِ'),
  _Rub(3, 133, 67, 'وَسَارِعُوٓاْ إِلَىٰ مَغۡفِرَةٖ مِّن'),
  _Rub(3, 153, 69, 'إِذۡ تُصۡعِدُونَ وَلَا تَلۡوُۥنَ'),
  _Rub(3, 171, 72, 'يَسۡتَبۡشِرُونَ بِنِعۡمَةٖ مِّنَ ٱللَّهِ'),
  _Rub(3, 186, 74, 'لَتُبۡلَوُنَّ فِيٓ أَمۡوَٰلِكُمۡ وَأَنفُسِكُمۡ'),
  _Rub(4, 1, 77, 'يَٰٓأَيُّهَا ٱلنَّاسُ ٱتَّقُواْ رَبَّكُمُ'),
  _Rub(4, 12, 79, 'وَلَكُمۡ نِصۡفُ مَا تَرَكَ'),
  _Rub(4, 24, 82, 'وَٱلۡمُحۡصَنَٰتُ مِنَ ٱلنِّسَآءِ إِلَّا'),
  _Rub(4, 36, 84, 'وَٱعۡبُدُواْ ٱللَّهَ وَلَا تُشۡرِكُواْ'),
  _Rub(4, 58, 87, 'إِنَّ ٱللَّهَ يَأۡمُرُكُمۡ أَن'),
  _Rub(4, 74, 89, 'فَلۡيُقَٰتِلۡ فِي سَبِيلِ ٱللَّهِ'),
  _Rub(4, 88, 92, 'فَمَا لَكُمۡ فِي ٱلۡمُنَٰفِقِينَ'),
  _Rub(4, 100, 94, 'وَمَن يُهَاجِرۡ فِي سَبِيلِ'),
  _Rub(4, 114, 97, 'لَّا خَيۡرَ فِي كَثِيرٖ'),
  _Rub(4, 135, 100, 'يَٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُواْ كُونُواْ'),
  _Rub(4, 148, 102, 'لَّا يُحِبُّ ٱللَّهُ ٱلۡجَهۡرَ'),
  _Rub(4, 163, 104, 'إِنَّآ أَوۡحَيۡنَآ إِلَيۡكَ كَمَآ'),
  _Rub(5, 1, 106, 'يَٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوٓاْ أَوۡفُواْ'),
  _Rub(5, 12, 109, 'وَلَقَدۡ أَخَذَ ٱللَّهُ مِيثَٰقَ'),
  _Rub(5, 27, 112, 'وَٱتۡلُ عَلَيۡهِمۡ نَبَأَ ٱبۡنَيۡ'),
  _Rub(5, 41, 114, 'يَٰٓأَيُّهَا ٱلرَّسُولُ لَا يَحۡزُنكَ'),
  _Rub(5, 51, 117, 'يَٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُواْ لَا'),
  _Rub(5, 67, 119, 'يَٰٓأَيُّهَا ٱلرَّسُولُ بَلِّغۡ مَآ'),
  _Rub(5, 82, 121, 'لَتَجِدَنَّ أَشَدَّ ٱلنَّاسِ عَدَٰوَةٗ'),
  _Rub(5, 97, 124, 'جَعَلَ ٱللَّهُ ٱلۡكَعۡبَةَ ٱلۡبَيۡتَ'),
  _Rub(5, 109, 126, 'يَوۡمَ يَجۡمَعُ ٱللَّهُ ٱلرُّسُلَ'),
  _Rub(6, 13, 129, 'وَلَهُۥ مَا سَكَنَ فِي'),
  _Rub(6, 36, 132, 'إِنَّمَا يَسۡتَجِيبُ ٱلَّذِينَ يَسۡمَعُونَ'),
  _Rub(6, 59, 134, 'وَعِندَهُۥ مَفَاتِحُ ٱلۡغَيۡبِ لَا'),
  _Rub(6, 74, 137, 'وَإِذۡ قَالَ إِبۡرَٰهِيمُ لِأَبِيهِ'),
  _Rub(6, 95, 140, 'إِنَّ ٱللَّهَ فَالِقُ ٱلۡحَبِّ'),
  _Rub(6, 111, 142, 'وَلَوۡ أَنَّنَا نَزَّلۡنَآ إِلَيۡهِمُ'),
  _Rub(6, 127, 144, 'لَهُمۡ دَارُ ٱلسَّلَٰمِ عِندَ'),
  _Rub(6, 141, 146, 'وَهُوَ ٱلَّذِيٓ أَنشَأَ جَنَّٰتٖ'),
  _Rub(6, 151, 148, 'قُلۡ تَعَالَوۡاْ أَتۡلُ مَا'),
  _Rub(7, 1, 151, 'الٓمٓصٓ'),
  _Rub(7, 31, 154, 'يَٰبَنِيٓ ءَادَمَ خُذُواْ زِينَتَكُمۡ'),
  _Rub(7, 47, 156, 'وَإِذَا صُرِفَتۡ أَبۡصَٰرُهُمۡ تِلۡقَآءَ'),
  _Rub(7, 65, 158, 'وَإِلَىٰ عَادٍ أَخَاهُمۡ هُودٗا'),
  _Rub(7, 88, 162, 'قَالَ ٱلۡمَلَأُ ٱلَّذِينَ ٱسۡتَكۡبَرُواْ'),
  _Rub(7, 117, 164, 'وَأَوۡحَيۡنَآ إِلَىٰ مُوسَىٰٓ أَنۡ'),
  _Rub(7, 142, 167, 'وَوَٰعَدۡنَا مُوسَىٰ ثَلَٰثِينَ لَيۡلَةٗ'),
  _Rub(7, 156, 170, 'وَٱكۡتُبۡ لَنَا فِي هَٰذِهِ'),
  _Rub(7, 171, 173, 'وَإِذۡ نَتَقۡنَا ٱلۡجَبَلَ فَوۡقَهُمۡ'),
  _Rub(7, 189, 175, 'هُوَ ٱلَّذِي خَلَقَكُم مِّن'),
  _Rub(8, 1, 177, 'يَسۡـَٔلُونَكَ عَنِ ٱلۡأَنفَالِ قُلِ'),
  _Rub(8, 22, 179, 'إِنَّ شَرَّ ٱلدَّوَآبِّ عِندَ'),
  _Rub(8, 41, 182, 'وَٱعۡلَمُوٓاْ أَنَّمَا غَنِمۡتُم مِّن'),
  _Rub(8, 61, 184, 'وَإِن جَنَحُواْ لِلسَّلۡمِ فَٱجۡنَحۡ'),
  _Rub(9, 1, 187, 'بَرَآءَةٞ مِّنَ ٱللَّهِ وَرَسُولِهِۦٓ'),
  _Rub(9, 19, 189, 'أَجَعَلۡتُمۡ سِقَايَةَ ٱلۡحَآجِّ وَعِمَارَةَ'),
  _Rub(9, 34, 192, 'يَٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوٓاْ إِنَّ'),
  _Rub(9, 46, 194, 'وَلَوۡ أَرَادُواْ ٱلۡخُرُوجَ لَأَعَدُّواْ'),
  _Rub(9, 60, 196, 'إِنَّمَا ٱلصَّدَقَٰتُ لِلۡفُقَرَآءِ وَٱلۡمَسَٰكِينِ'),
  _Rub(9, 75, 199, 'وَمِنۡهُم مَّنۡ عَٰهَدَ ٱللَّهَ'),
  _Rub(9, 93, 201, 'إِنَّمَا ٱلسَّبِيلُ عَلَى ٱلَّذِينَ'),
  _Rub(9, 111, 204, 'إِنَّ ٱللَّهَ ٱشۡتَرَىٰ مِنَ'),
  _Rub(9, 122, 206, 'وَمَا كَانَ ٱلۡمُؤۡمِنُونَ لِيَنفِرُواْ'),
  _Rub(10, 11, 209, 'وَلَوۡ يُعَجِّلُ ٱللَّهُ لِلنَّاسِ'),
  _Rub(10, 26, 212, 'لِّلَّذِينَ أَحۡسَنُواْ ٱلۡحُسۡنَىٰ وَزِيَادَةٞ'),
  _Rub(10, 53, 214, 'وَيَسۡتَنۢبِـُٔونَكَ أَحَقٌّ هُوَ قُلۡ'),
  _Rub(10, 71, 217, 'وَٱتۡلُ عَلَيۡهِمۡ نَبَأَ نُوحٍ'),
  _Rub(10, 90, 219, 'وَجَٰوَزۡنَا بِبَنِيٓ إِسۡرَٰٓءِيلَ ٱلۡبَحۡرَ'),
  _Rub(11, 6, 222, 'وَمَا مِن دَآبَّةٖ فِي'),
  _Rub(11, 24, 224, 'مَثَلُ ٱلۡفَرِيقَيۡنِ كَٱلۡأَعۡمَىٰ وَٱلۡأَصَمِّ'),
  _Rub(11, 41, 226, 'وَقَالَ ٱرۡكَبُواْ فِيهَا بِسۡمِ'),
  _Rub(11, 61, 228, 'وَإِلَىٰ ثَمُودَ أَخَاهُمۡ صَٰلِحٗا'),
  _Rub(11, 84, 231, 'وَإِلَىٰ مَدۡيَنَ أَخَاهُمۡ شُعَيۡبٗا'),
  _Rub(11, 108, 233, 'وَأَمَّا ٱلَّذِينَ سُعِدُواْ فَفِي'),
  _Rub(12, 7, 236, 'لَّقَدۡ كَانَ فِي يُوسُفَ'),
  _Rub(12, 30, 238, 'وَقَالَ نِسۡوَةٞ فِي ٱلۡمَدِينَةِ'),
  _Rub(12, 53, 242, 'وَمَآ أُبَرِّئُ نَفۡسِيٓ إِنَّ'),
  _Rub(12, 77, 244, 'قَالُوٓاْ إِن يَسۡرِقۡ فَقَدۡ'),
  _Rub(12, 101, 247, 'رَبِّ قَدۡ ءَاتَيۡتَنِي مِنَ'),
  _Rub(13, 5, 249, 'وَإِن تَعۡجَبۡ فَعَجَبٞ قَوۡلُهُمۡ'),
  _Rub(13, 19, 252, 'أَفَمَن يَعۡلَمُ أَنَّمَآ أُنزِلَ'),
  _Rub(13, 35, 254, 'مَّثَلُ ٱلۡجَنَّةِ ٱلَّتِي وُعِدَ'),
  _Rub(14, 10, 256, 'قَالَتۡ رُسُلُهُمۡ أَفِي ٱللَّهِ'),
  _Rub(14, 28, 259, 'أَلَمۡ تَرَ إِلَى ٱلَّذِينَ'),
  _Rub(15, 1, 262, 'الٓر تِلۡكَ ءَايَٰتُ ٱلۡكِتَٰبِ'),
  _Rub(15, 50, 264, 'وَأَنَّ عَذَابِي هُوَ ٱلۡعَذَابُ'),
  _Rub(16, 1, 267, 'أَتَىٰٓ أَمۡرُ ٱللَّهِ فَلَا'),
  _Rub(16, 30, 270, 'وَقِيلَ لِلَّذِينَ ٱتَّقَوۡاْ مَاذَآ'),
  _Rub(16, 51, 272, 'وَقَالَ ٱللَّهُ لَا تَتَّخِذُوٓاْ'),
  _Rub(16, 75, 275, 'ضَرَبَ ٱللَّهُ مَثَلًا عَبۡدٗا'),
  _Rub(16, 90, 277, 'إِنَّ ٱللَّهَ يَأۡمُرُ بِٱلۡعَدۡلِ'),
  _Rub(16, 111, 280, 'يَوۡمَ تَأۡتِي كُلُّ نَفۡسٖ'),
  _Rub(17, 1, 282, 'سُبۡحَٰنَ ٱلَّذِيٓ أَسۡرَىٰ بِعَبۡدِهِۦ'),
  _Rub(17, 23, 284, 'وَقَضَىٰ رَبُّكَ أَلَّا تَعۡبُدُوٓاْ'),
  _Rub(17, 50, 287, 'قُلۡ كُونُواْ حِجَارَةً أَوۡ'),
  _Rub(17, 70, 289, 'وَلَقَدۡ كَرَّمۡنَا بَنِيٓ ءَادَمَ'),
  _Rub(17, 99, 292, 'أَوَلَمۡ يَرَوۡاْ أَنَّ ٱللَّهَ'),
  _Rub(18, 17, 295, 'وَتَرَى ٱلشَّمۡسَ إِذَا طَلَعَت'),
  _Rub(18, 32, 297, 'وَٱضۡرِبۡ لَهُم مَّثَلٗا رَّجُلَيۡنِ'),
  _Rub(18, 51, 299, 'مَّآ أَشۡهَدتُّهُمۡ خَلۡقَ ٱلسَّمَٰوَٰتِ'),
  _Rub(18, 75, 302, 'قَالَ أَلَمۡ أَقُل لَّكَ'),
  _Rub(18, 99, 304, 'وَتَرَكۡنَا بَعۡضَهُمۡ يَوۡمَئِذٖ يَمُوجُ'),
  _Rub(19, 22, 306, 'فَحَمَلَتۡهُ فَٱنتَبَذَتۡ بِهِۦ مَكَانٗا'),
  _Rub(19, 59, 309, 'فَخَلَفَ مِنۢ بَعۡدِهِمۡ خَلۡفٌ'),
  _Rub(20, 1, 312, 'طه'),
  _Rub(20, 55, 315, 'مِنۡهَا خَلَقۡنَٰكُمۡ وَفِيهَا نُعِيدُكُمۡ'),
  _Rub(20, 83, 317, 'وَمَآ أَعۡجَلَكَ عَن قَوۡمِكَ'),
  _Rub(20, 111, 319, 'وَعَنَتِ ٱلۡوُجُوهُ لِلۡحَيِّ ٱلۡقَيُّومِ'),
  _Rub(21, 1, 322, 'ٱقۡتَرَبَ لِلنَّاسِ حِسَابُهُمۡ وَهُمۡ'),
  _Rub(21, 29, 324, 'وَمَن يَقُلۡ مِنۡهُمۡ إِنِّيٓ'),
  _Rub(21, 51, 326, 'وَلَقَدۡ ءَاتَيۡنَآ إِبۡرَٰهِيمَ رُشۡدَهُۥ'),
  _Rub(21, 83, 329, 'وَأَيُّوبَ إِذۡ نَادَىٰ رَبَّهُۥٓ'),
  _Rub(22, 1, 332, 'يَٰٓأَيُّهَا ٱلنَّاسُ ٱتَّقُواْ رَبَّكُمۡ'),
  _Rub(22, 19, 334, 'هَٰذَانِ خَصۡمَانِ ٱخۡتَصَمُواْ فِي'),
  _Rub(22, 38, 336, 'إِنَّ ٱللَّهَ يُدَٰفِعُ عَنِ'),
  _Rub(22, 60, 339, 'ذَٰلِكَ وَمَنۡ عَاقَبَ بِمِثۡلِ'),
  _Rub(23, 1, 342, 'قَدۡ أَفۡلَحَ ٱلۡمُؤۡمِنُونَ'),
  _Rub(23, 36, 344, 'هَيۡهَاتَ هَيۡهَاتَ لِمَا تُوعَدُونَ'),
  _Rub(23, 75, 347, 'وَلَوۡ رَحِمۡنَٰهُمۡ وَكَشَفۡنَا مَا'),
  _Rub(24, 1, 350, 'سُورَةٌ أَنزَلۡنَٰهَا وَفَرَضۡنَٰهَا وَأَنزَلۡنَا'),
  _Rub(24, 21, 352, 'يَٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُواْ لَا'),
  _Rub(24, 35, 354, 'ٱللَّهُ نُورُ ٱلسَّمَٰوَٰتِ وَٱلۡأَرۡضِ'),
  _Rub(24, 53, 356, 'وَأَقۡسَمُواْ بِٱللَّهِ جَهۡدَ أَيۡمَٰنِهِمۡ'),
  _Rub(25, 1, 359, 'تَبَارَكَ ٱلَّذِي نَزَّلَ ٱلۡفُرۡقَانَ'),
  _Rub(25, 21, 362, 'وَقَالَ ٱلَّذِينَ لَا يَرۡجُونَ'),
  _Rub(25, 53, 364, 'وَهُوَ ٱلَّذِي مَرَجَ ٱلۡبَحۡرَيۡنِ'),
  _Rub(26, 1, 367, 'طسٓمٓ'),
  _Rub(26, 52, 369, 'وَأَوۡحَيۡنَآ إِلَىٰ مُوسَىٰٓ أَنۡ'),
  _Rub(26, 111, 371, 'قَالُوٓاْ أَنُؤۡمِنُ لَكَ وَٱتَّبَعَكَ'),
  _Rub(26, 181, 374, 'أَوۡفُواْ ٱلۡكَيۡلَ وَلَا تَكُونُواْ'),
  _Rub(27, 1, 377, 'طسٓ تِلۡكَ ءَايَٰتُ ٱلۡقُرۡءَانِ'),
  _Rub(27, 27, 379, 'قَالَ سَنَنظُرُ أَصَدَقۡتَ أَمۡ'),
  _Rub(27, 56, 382, 'فَمَا كَانَ جَوَابَ قَوۡمِهِۦٓ'),
  _Rub(27, 82, 384, 'وَإِذَا وَقَعَ ٱلۡقَوۡلُ عَلَيۡهِمۡ'),
  _Rub(28, 12, 386, 'وَحَرَّمۡنَا عَلَيۡهِ ٱلۡمَرَاضِعَ مِن'),
  _Rub(28, 29, 389, 'فَلَمَّا قَضَىٰ مُوسَى ٱلۡأَجَلَ'),
  _Rub(28, 51, 392, 'وَلَقَدۡ وَصَّلۡنَا لَهُمُ ٱلۡقَوۡلَ'),
  _Rub(28, 76, 394, 'إِنَّ قَٰرُونَ كَانَ مِن'),
  _Rub(29, 1, 396, 'الٓمٓ'),
  _Rub(29, 26, 399, 'فَـَٔامَنَ لَهُۥ لُوطٞ وَقَالَ'),
  _Rub(29, 46, 402, 'وَلَا تُجَٰدِلُوٓاْ أَهۡلَ ٱلۡكِتَٰبِ'),
  _Rub(30, 1, 404, 'الٓمٓ'),
  _Rub(30, 31, 407, 'مُنِيبِينَ إِلَيۡهِ وَٱتَّقُوهُ وَأَقِيمُواْ'),
  _Rub(30, 54, 410, 'ٱللَّهُ ٱلَّذِي خَلَقَكُم مِّن'),
  _Rub(31, 22, 413, 'وَمَن يُسۡلِمۡ وَجۡهَهُۥٓ إِلَى'),
  _Rub(32, 11, 415, 'قُلۡ يَتَوَفَّىٰكُم مَّلَكُ ٱلۡمَوۡتِ'),
  _Rub(33, 1, 418, 'يَٰٓأَيُّهَا ٱلنَّبِيُّ ٱتَّقِ ٱللَّهَ'),
  _Rub(33, 18, 420, 'قَدۡ يَعۡلَمُ ٱللَّهُ ٱلۡمُعَوِّقِينَ'),
  _Rub(33, 31, 422, 'وَمَن يَقۡنُتۡ مِنكُنَّ لِلَّهِ'),
  _Rub(33, 51, 425, 'تُرۡجِي مَن تَشَآءُ مِنۡهُنَّ'),
  _Rub(33, 60, 426, 'لَّئِن لَّمۡ يَنتَهِ ٱلۡمُنَٰفِقُونَ'),
  _Rub(34, 10, 429, 'وَلَقَدۡ ءَاتَيۡنَا دَاوُۥدَ مِنَّا'),
  _Rub(34, 24, 431, 'قُلۡ مَن يَرۡزُقُكُم مِّنَ'),
  _Rub(34, 46, 433, 'قُلۡ إِنَّمَآ أَعِظُكُم بِوَٰحِدَةٍ'),
  _Rub(35, 15, 436, 'يَٰٓأَيُّهَا ٱلنَّاسُ أَنتُمُ ٱلۡفُقَرَآءُ'),
  _Rub(35, 41, 439, 'إِنَّ ٱللَّهَ يُمۡسِكُ ٱلسَّمَٰوَٰتِ'),
  _Rub(36, 28, 442, 'وَمَآ أَنزَلۡنَا عَلَىٰ قَوۡمِهِۦ'),
  _Rub(36, 60, 444, 'أَلَمۡ أَعۡهَدۡ إِلَيۡكُمۡ يَٰبَنِيٓ'),
  _Rub(37, 22, 446, 'ٱحۡشُرُواْ ٱلَّذِينَ ظَلَمُواْ وَأَزۡوَٰجَهُمۡ'),
  _Rub(37, 83, 449, 'وَإِنَّ مِن شِيعَتِهِۦ لَإِبۡرَٰهِيمَ'),
  _Rub(37, 145, 451, 'فَنَبَذۡنَٰهُ بِٱلۡعَرَآءِ وَهُوَ سَقِيمٞ'),
  _Rub(38, 21, 454, 'وَهَلۡ أَتَىٰكَ نَبَؤُاْ ٱلۡخَصۡمِ'),
  _Rub(38, 52, 456, 'وَعِندَهُمۡ قَٰصِرَٰتُ ٱلطَّرۡفِ أَتۡرَابٌ'),
  _Rub(39, 8, 459, 'وَإِذَا مَسَّ ٱلۡإِنسَٰنَ ضُرّٞ'),
  _Rub(39, 32, 462, 'فَمَنۡ أَظۡلَمُ مِمَّن كَذَبَ'),
  _Rub(39, 53, 464, 'قُلۡ يَٰعِبَادِيَ ٱلَّذِينَ أَسۡرَفُواْ'),
  _Rub(40, 1, 467, 'حمٓ'),
  _Rub(40, 21, 469, 'أَوَلَمۡ يَسِيرُواْ فِي ٱلۡأَرۡضِ'),
  _Rub(40, 41, 472, 'وَيَٰقَوۡمِ مَا لِيٓ أَدۡعُوكُمۡ'),
  _Rub(40, 66, 474, 'قُلۡ إِنِّي نُهِيتُ أَنۡ'),
  _Rub(41, 9, 477, 'قُلۡ أَئِنَّكُمۡ لَتَكۡفُرُونَ بِٱلَّذِي'),
  _Rub(41, 25, 479, 'وَقَيَّضۡنَا لَهُمۡ قُرَنَآءَ فَزَيَّنُواْ'),
  _Rub(41, 47, 482, 'إِلَيۡهِ يُرَدُّ عِلۡمُ ٱلسَّاعَةِ'),
  _Rub(42, 13, 484, 'شَرَعَ لَكُم مِّنَ ٱلدِّينِ'),
  _Rub(42, 27, 486, 'وَلَوۡ بَسَطَ ٱللَّهُ ٱلرِّزۡقَ'),
  _Rub(42, 51, 488, 'وَمَا كَانَ لِبَشَرٍ أَن'),
  _Rub(43, 24, 491, 'قَٰلَ أَوَلَوۡ جِئۡتُكُم بِأَهۡدَىٰ'),
  _Rub(43, 57, 493, 'وَلَمَّا ضُرِبَ ٱبۡنُ مَرۡيَمَ'),
  _Rub(44, 17, 496, 'وَلَقَدۡ فَتَنَّا قَبۡلَهُمۡ قَوۡمَ'),
  _Rub(45, 12, 499, 'ٱللَّهُ ٱلَّذِي سَخَّرَ لَكُمُ'),
  _Rub(46, 1, 502, 'حمٓ'),
  _Rub(46, 21, 505, 'وَٱذۡكُرۡ أَخَا عَادٍ إِذۡ'),
  _Rub(47, 10, 507, 'أَفَلَمۡ يَسِيرُواْ فِي ٱلۡأَرۡضِ'),
  _Rub(47, 33, 510, 'يَٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوٓاْ أَطِيعُواْ'),
  _Rub(48, 18, 513, 'لَّقَدۡ رَضِيَ ٱللَّهُ عَنِ'),
  _Rub(49, 1, 515, 'يَٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُواْ لَا'),
  _Rub(49, 14, 517, 'قَالَتِ ٱلۡأَعۡرَابُ ءَامَنَّا قُل'),
  _Rub(50, 27, 519, 'قَالَ قَرِينُهُۥ رَبَّنَا مَآ'),
  _Rub(51, 31, 522, 'قَالَ فَمَا خَطۡبُكُمۡ أَيُّهَا'),
  _Rub(52, 24, 524, 'وَيَطُوفُ عَلَيۡهِمۡ غِلۡمَانٞ لَّهُمۡ'),
  _Rub(53, 26, 526, 'وَكَم مِّن مَّلَكٖ فِي'),
  _Rub(54, 9, 529, 'كَذَّبَتۡ قَبۡلَهُمۡ قَوۡمُ نُوحٖ'),
  _Rub(55, 1, 531, 'ٱلرَّحۡمَٰنُ'),
  _Rub(56, 1, 534, 'إِذَا وَقَعَتِ ٱلۡوَاقِعَةُ'),
  _Rub(56, 75, 536, 'فَلَآ أُقۡسِمُ بِمَوَٰقِعِ ٱلنُّجُومِ'),
  _Rub(57, 16, 539, 'أَلَمۡ يَأۡنِ لِلَّذِينَ ءَامَنُوٓاْ'),
  _Rub(58, 1, 542, 'قَدۡ سَمِعَ ٱللَّهُ قَوۡلَ'),
  _Rub(58, 14, 544, 'أَلَمۡ تَرَ إِلَى ٱلَّذِينَ'),
  _Rub(59, 11, 547, 'أَلَمۡ تَرَ إِلَى ٱلَّذِينَ'),
  _Rub(60, 7, 550, 'عَسَى ٱللَّهُ أَن يَجۡعَلَ'),
  _Rub(62, 1, 553, 'يُسَبِّحُ لِلَّهِ مَا فِي'),
  _Rub(63, 4, 554, 'وَإِذَا رَأَيۡتَهُمۡ تُعۡجِبُكَ أَجۡسَامُهُمۡ'),
  _Rub(65, 1, 558, 'يَٰٓأَيُّهَا ٱلنَّبِيُّ إِذَا طَلَّقۡتُمُ'),
  _Rub(66, 1, 560, 'يَٰٓأَيُّهَا ٱلنَّبِيُّ لِمَ تُحَرِّمُ'),
  _Rub(67, 1, 562, 'تَبَٰرَكَ ٱلَّذِي بِيَدِهِ ٱلۡمُلۡكُ'),
  _Rub(68, 1, 564, 'نٓ وَٱلۡقَلَمِ وَمَا يَسۡطُرُونَ'),
  _Rub(69, 1, 566, 'ٱلۡحَآقَّةُ'),
  _Rub(70, 19, 569, 'إِنَّ ٱلۡإِنسَٰنَ خُلِقَ هَلُوعًا'),
  _Rub(72, 1, 572, 'قُلۡ أُوحِيَ إِلَيَّ أَنَّهُ'),
  _Rub(73, 20, 575, 'إِنَّ رَبَّكَ يَعۡلَمُ أَنَّكَ'),
  _Rub(75, 1, 577, 'لَآ أُقۡسِمُ بِيَوۡمِ ٱلۡقِيَٰمَةِ'),
  _Rub(76, 19, 579, 'وَيَطُوفُ عَلَيۡهِمۡ وِلۡدَٰنٞ مُّخَلَّدُونَ'),
  _Rub(78, 1, 582, 'عَمَّ يَتَسَآءَلُونَ'),
  _Rub(80, 1, 585, 'عَبَسَ وَتَوَلَّىٰٓ'),
  _Rub(82, 1, 587, 'إِذَا ٱلسَّمَآءُ ٱنفَطَرَتۡ'),
  _Rub(84, 1, 589, 'إِذَا ٱلسَّمَآءُ ٱنشَقَّتۡ'),
  _Rub(87, 1, 591, 'سَبِّحِ ٱسۡمَ رَبِّكَ ٱلۡأَعۡلَى'),
  _Rub(90, 1, 594, 'لَآ أُقۡسِمُ بِهَٰذَا ٱلۡبَلَدِ'),
  _Rub(94, 1, 596, 'أَلَمۡ نَشۡرَحۡ لَكَ صَدۡرَكَ'),
  _Rub(100, 9, 600, 'أَفَلَا يَعۡلَمُ إِذَا بُعۡثِرَ'),
];

const List<String> _surahNames = [
  'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام',
  'الأعراف', 'الأنفال', 'التوبة', 'يونس', 'هود', 'يوسف',
  'الرعد', 'إبراهيم', 'الحجر', 'النحل', 'الإسراء', 'الكهف',
  'مريم', 'طه', 'الأنبياء', 'الحج', 'المؤمنون', 'النور',
  'الفرقان', 'الشعراء', 'النمل', 'القصص', 'العنكبوت', 'الروم',
  'لقمان', 'السجدة', 'الأحزاب', 'سبأ', 'فاطر', 'يس',
  'الصافات', 'ص', 'الزمر', 'غافر', 'فصلت', 'الشورى',
  'الزخرف', 'الدخان', 'الجاثية', 'الأحقاف', 'محمد', 'الفتح',
  'الحجرات', 'ق', 'الذاريات', 'الطور', 'النجم', 'القمر',
  'الرحمن', 'الواقعة', 'الحديد', 'المجادلة', 'الحشر', 'الممتحنة',
  'الصف', 'الجمعة', 'المنافقون', 'التغابن', 'الطلاق', 'التحريم',
  'الملك', 'القلم', 'الحاقة', 'المعارج', 'نوح', 'الجن',
  'المزمل', 'المدثر', 'القيامة', 'الإنسان', 'المرسلات', 'النبأ',
  'النازعات', 'عبس', 'التكوير', 'الإنفطار', 'المطففين', 'الإنشقاق',
  'البروج', 'الطارق', 'الأعلى', 'الغاشية', 'الفجر', 'البلد',
  'الشمس', 'الليل', 'الضحى', 'الشرح', 'التين', 'العلق',
  'القدر', 'البينة', 'الزلزلة', 'العاديات', 'القارعة', 'التكاثر',
  'العصر', 'الهمزة', 'الفيل', 'قريش', 'الماعون', 'الكوثر',
  'الكافرون', 'النصر', 'المسد', 'الإخلاص', 'الفلق', 'الناس',
];

class JuzScreen extends StatefulWidget {
  const JuzScreen({super.key});

  @override
  State<JuzScreen> createState() => _JuzScreenState();
}

class _JuzPalette {
  final Color card;
  final Color gold;
  final Color text;
  final Color muted;
  final Color shadow;

  const _JuzPalette({
    required this.card,
    required this.gold,
    required this.text,
    required this.muted,
    required this.shadow,
  });
}

class _JuzScreenState extends State<JuzScreen> with WidgetsBindingObserver {
  String _currentTheme = 'classic';
  Color backgroundColor = const Color(0xFFFDF5E6);

  static const List<String> _juzNamesAr = [
    "الجزء الأول", "الجزء الثاني", "الجزء الثالث", "الجزء الرابع", "الجزء الخامس",
    "الجزء السادس", "الجزء السابع", "الجزء الثامن", "الجزء التاسع", "الجزء العاشر",
    "الجزء الحادي عشر", "الجزء الثاني عشر", "الجزء الثالث عشر", "الجزء الرابع عشر", "الجزء الخامس عشر",
    "الجزء السادس عشر", "الجزء السابع عشر", "الجزء الثامن عشر", "الجزء التاسع عشر", "الجزء العشرون",
    "الجزء الحادي والعشرون", "الجزء الثاني والعشرون", "الجزء الثالث والعشرون", "الجزء الرابع والعشرون", "الجزء الخامس والعشرون",
    "الجزء السادس والعشرون", "الجزء السابع والعشرون", "الجزء الثامن والعشرون", "الجزء التاسع والعشرون", "الجزء الثلاثون",
  ];

  static const Map<String, Map<String, String>> _texts = {
    'ar': {
      'hizb': 'الحزب',
      'juz': 'الجزء {n}',
      'loc': 'سورة {s} · الآية {a} · صفحة {p}',
      'page': 'صفحة {p}',
      'q1': 'ربع',
      'q2': 'نصف',
      'q3': 'ثلاثة أرباع',
    },
    'en': {
      'hizb': 'Hizb',
      'juz': 'Juz {n}',
      'loc': 'Surah {s} · Ayah {a} · Page {p}',
      'page': 'Page {p}',
      'q1': 'Quarter',
      'q2': 'Half',
      'q3': '3 quarters',
    },
    'fr': {
      'hizb': 'Hizb',
      'juz': 'Juz {n}',
      'loc': 'Sourate {s} · Verset {a} · Page {p}',
      'page': 'Page {p}',
      'q1': 'Quart',
      'q2': 'Moitié',
      'q3': '3 quarts',
    },
    'hi': {
      'hizb': 'हिज़्ब',
      'juz': 'पारा {n}',
      'loc': 'सूरह {s} · आयत {a} · पृष्ठ {p}',
      'page': 'पृष्ठ {p}',
      'q1': 'चौथाई',
      'q2': 'आधा',
      'q3': 'तीन चौथाई',
    },
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadThemeSettings();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadThemeSettings();
  }

  Future<void> _loadThemeSettings() async {
    final prefs = await SharedPreferences.getInstance();
    String theme = prefs.getString('app_theme') ?? 'classic';
    if (mounted) {
      setState(() {
        _currentTheme = theme;
        if (theme == 'dark') {
          backgroundColor = const Color(0xFF121212);
        } else if (theme == 'green') {
          backgroundColor = const Color(0xFFDCEFE2);
        } else if (theme == 'colorful') {
          backgroundColor = const Color(0xFF0F172A);
        } else {
          backgroundColor = const Color(0xFFFDF5E6);
        }
      });
    }
  }

  _JuzPalette get _palette {
    switch (_currentTheme) {
      case 'dark':
        return const _JuzPalette(
          card: Color(0xFF1F1F1F),
          gold: Color(0xFFE0B94F),
          text: Color(0xFFF5EEDC),
          muted: Color(0xFFB7AE98),
          shadow: Color(0xFF000000),
        );
      case 'colorful':
        return const _JuzPalette(
          card: Color(0xFF1E293B),
          gold: Color(0xFFFFD166),
          text: Color(0xFFF1F5F9),
          muted: Color(0xFF94A3B8),
          shadow: Color(0xFF000000),
        );
      case 'green':
        return const _JuzPalette(
          card: Color(0xFFDDF7E9),
          gold: Color(0xFF8A6D1B),
          text: Color(0xFF0B3B26),
          muted: Color(0xFF3F6B55),
          shadow: Color(0xFF1B5E20),
        );
      default:
        return const _JuzPalette(
          card: Colors.white,
          gold: Color(0xFFA7861A),
          text: Color(0xFF2E1A16),
          muted: Color(0xFF7A6A5E),
          shadow: Color(0xFF5D4037),
        );
    }
  }

  // ---------------------------------------------------------------------------
  // أدوات مساعدة
  // ---------------------------------------------------------------------------

  Map<String, String> _tr(String lang) => _texts[lang] ?? _texts['ar']!;

  String _digits(int n, String lang) {
    final String s = n.toString();
    if (lang != 'ar') return s;
    const List<String> ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s.split('').map((String ch) => ar[int.parse(ch)]).join();
  }

  String _juzTitle(int index, String lang) {
    if (lang == 'ar') return _juzNamesAr[index];
    return _tr(lang)['juz']!.replaceAll('{n}', (index + 1).toString());
  }

  String _locationLine(_Rub r, String lang) {
    return _tr(lang)['loc']!
        .replaceAll('{s}', _surahNames[r.surah - 1])
        .replaceAll('{a}', _digits(r.ayah, lang))
        .replaceAll('{p}', _digits(r.page, lang));
  }

  String _shortWords(String words, int count) {
    final List<String> parts = words.split(' ');
    if (parts.length <= count) return words;
    return parts.take(count).join(' ');
  }

  void _openPage(BuildContext context, int page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => QuranPageScreen(startPage: page)),
    );
  }

  // ---------------------------------------------------------------------------
  // الواجهة
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final _JuzPalette p = _palette;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.18,
              child: Image.asset(
                "assets/images/face.jpg",
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: ColoredBox(
                color: switch (_currentTheme) {
                  'dark' => const Color(0xA6121212),
                  'green' => const Color(0x99DCEFE2),
                  'colorful' => const Color(0xA60F172A),
                  _ => const Color(0x99FDF5E6),
                },
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildTopHeader(context, p, loc?.translate('juz_title') ?? "الأجزاء الثلاثون"),
                Expanded(
                  child: Directionality(
                    textDirection: ui.TextDirection.rtl,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                      itemCount: 30,
                      itemBuilder: (context, index) => _buildJuzSection(context, index, p, lang),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // الشريط العلوي بتصميم التطبيق الجديد: زر رجوع دائري بحلقة ذهبية، وعنوان ذهبي بخط الزخرفة، وفاصل مزخرف
  Widget _buildTopHeader(BuildContext context, _JuzPalette p, String title) {
    final bool rtl = Directionality.of(context) == ui.TextDirection.rtl;
    final Color tileB = Color.alphaBlend(p.gold.withValues(alpha: 0.08), p.card);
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
                  onTap: () => Navigator.maybePop(context),
                  child: Ink(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [p.card, tileB]),
                      border: Border.all(color: p.gold.withValues(alpha: 0.6), width: 1.3),
                    ),
                    child: Icon(
                      rtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: p.gold,
                    ),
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
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        maxLines: 1,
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
              ),
              const SizedBox(width: 44),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 1.3,
                  decoration: BoxDecoration(gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.0), p.gold.withValues(alpha: 0.8)])),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('۞', style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 20, color: p.gold, height: 1.0)),
              ),
              Expanded(
                child: Container(
                  height: 1.3,
                  decoration: BoxDecoration(gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.8), p.gold.withValues(alpha: 0.0)])),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJuzSection(BuildContext context, int index, _JuzPalette p, String lang) {
    final int firstHizb = index * 2 + 1;
    return Column(
      children: [
        _buildJuzHeader(_juzTitle(index, lang), p),
        _buildHizbCard(context, firstHizb, p, lang),
        _buildHizbCard(context, firstHizb + 1, p, lang),
      ],
    );
  }

  // عنوان الجزء: خطان متدرجان على الجانبين وعنوان ذهبي في الوسط
  Widget _buildJuzHeader(String title, _JuzPalette p) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1.4,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.75), p.gold.withValues(alpha: 0.0)]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFC5953B), Color(0xFF8B6508)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(bounds),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Zakhrfa',
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1.4,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [p.gold.withValues(alpha: 0.0), p.gold.withValues(alpha: 0.75)]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // بطاقة الحزب: ميدالية الرقم + الكلمة الافتتاحية + موضعها، وتحتها الأرباع الثلاثة
  Widget _buildHizbCard(BuildContext context, int hizb, _JuzPalette p, String lang) {
    final _Rub start = _rubs[(hizb - 1) * 4];
    final Map<String, String> t = _tr(lang);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _currentTheme == 'green' ? null : p.card,
        gradient: _currentTheme == 'green'
            ? const LinearGradient(
          colors: [Color(0xFFDDF7E9), Color(0xFFA8E6C4)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        )
            : null,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.gold.withValues(alpha: 0.55), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: p.shadow.withValues(alpha: 0.18),
            offset: const Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Material(
          color: Colors.transparent,
          child: Column(
            children: [
              InkWell(
                onTap: () => _openPage(context, start.page),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
                  child: Row(
                    children: [
                      _buildMedallion(hizb, p, lang),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${t['hizb']} ${_digits(hizb, lang)}',
                              style: TextStyle(
                                fontFamily: 'KSARegularBold',
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: p.gold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              start.words,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'HafsUthmanic',
                                fontSize: 22,
                                height: 1.9,
                                color: p.text,
                              ),
                            ),
                            Text(
                              _locationLine(start, lang),
                              style: TextStyle(
                                fontFamily: 'KSARegularBold',
                                fontSize: 11,
                                color: p.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_left_rounded, color: p.gold.withValues(alpha: 0.8), size: 26),
                    ],
                  ),
                ),
              ),
              Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: p.gold.withValues(alpha: 0.25),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(9, 10, 9, 12),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (int q = 1; q <= 3; q++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: _buildQuarterChip(context, hizb, q, p, lang),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ميدالية رقم الحزب: حلقة ذهبية متدرجة ونجمة باهتة خلف الرقم
  Widget _buildMedallion(int hizb, _JuzPalette p, String lang) {
    return SizedBox(
      width: 58,
      height: 58,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFFFFF3C4), Color(0xFFD4AF37), Color(0xFF8B6508)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(3.5),
            decoration: BoxDecoration(shape: BoxShape.circle, color: p.card),
          ),
          Text(
            '۞',
            style: TextStyle(fontFamily: 'HafsUthmanic', fontSize: 46, height: 1.0, color: p.gold.withValues(alpha: 0.16)),
          ),
          Text(
            _digits(hizb, lang),
            style: TextStyle(
              fontFamily: 'KSARegularBold',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              height: 1.0,
              color: p.gold,
            ),
          ),
        ],
      ),
    );
  }

  // شريحة الربع/النصف/ثلاثة الأرباع: مؤشر دائري + الكلمة الافتتاحية + الصفحة
  Widget _buildQuarterChip(BuildContext context, int hizb, int q, _JuzPalette p, String lang) {
    final _Rub r = _rubs[(hizb - 1) * 4 + q];
    final Map<String, String> t = _tr(lang);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _openPage(context, r.page),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: p.gold.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.gold.withValues(alpha: 0.28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                QuarterIndicator(index: q, color: p.gold),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    t['q$q']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'KSARegularBold',
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: p.gold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              _shortWords(r.words, 3),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'HafsUthmanic',
                fontSize: 14.5,
                height: 1.8,
                color: p.text,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              t['page']!.replaceAll('{p}', _digits(r.page, lang)),
              style: TextStyle(
                fontFamily: 'KSARegularBold',
                fontSize: 10.5,
                color: p.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuarterIndicator extends StatelessWidget {
  final int index;
  final Color color;

  const QuarterIndicator({super.key, required this.index, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(16, 16),
      painter: _QuarterPainter(index: index, color: color),
    );
  }
}

class _QuarterPainter extends CustomPainter {
  final int index;
  final Color color;

  _QuarterPainter({required this.index, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paintBg = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, paintBg);

    final paintFill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    if (index == 0) {
      canvas.drawCircle(center, radius - 2, paintFill);
    } else {
      double sweepAngle = (index * 90) * (math.pi / 180);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 1.5),
        -math.pi / 2,
        sweepAngle,
        true,
        paintFill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _QuarterPainter oldDelegate) {
    return oldDelegate.index != index || oldDelegate.color != color;
  }
}
