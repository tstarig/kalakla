import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:adhan/adhan.dart';
import 'db_helper.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data; // غيرنا الاسم هنا
import 'package:timezone/timezone.dart' as tz;
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/date_symbol_data_local.dart';


// --- بداية الكود الموحد والمصحح ---

void main() async {
  // 1. التأكد من تهيئة النظام (مرة واحدة فقط)
  WidgetsFlutterBinding.ensureInitialized();

  // 2. تهيئة بيانات اللغة العربية (لحل مشكلة LocaleDataException)
  await initializeDateFormatting('ar', null);

  // 3. تهيئة قواعد البيانات
  await QuranDbHelper.initAllDatabases();

  // 4. تشغيل التطبيق بالاسم الصحيح
  runApp(const NourAlHudaApp());
}

// دالة فتح الماسنجر وضعتها لك هنا لتبقى منظمة

class NourAlHudaApp extends StatelessWidget {
  const NourAlHudaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'نور الهدى',
      theme: ThemeData(primarySwatch: Colors.brown),
      home: Directionality(
        textDirection: ui.TextDirection.rtl,
        child: const HomeScreen(),
      ),
    );
  }
}

// --- 1. الشاشة الرئيسية المحدثة (Stateful) ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  // المتغيرات الأساسية للوقت والمكان
  String _timeString = "";
  String _dateString = "";
  String _hijriString = "";
  String displayCity = "الرياض";
  String displayCountry = "المملكة العربية السعودية";


  // متغيرات الحركة (القفز) للأزرار
  double _waOff = 0, _callOff = 0, _readOff = 0;

  // حفظ آخر صفحة في المصحف
  int lastSavedPage = 1;


  void _launchMessenger() async {
    final Uri url = Uri.parse('https://m.me/100007130742104');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint("خطأ في فتح الماسنجر: $e");
    }
  }




  void _shareAppWithHeart() async {
    // الرسالة المؤثرة
    const String message = """
قال صلى الله عليه وسلم: "الدال على الخير كفاعله".
تطبيق (نور الهدى) رفيقك في طريق الله.. قرآن، سبحة، ومواقيت صلاة.
شاركه الآن ليكون صدقة جارية في ميزان حسناتي وحسناتك.
  
حمل التطبيق من هنا: [رابط تطبيقك هنا]
""";

    final String encodedText = Uri.encodeComponent(message);
    final Uri whatsappUrl = Uri.parse("whatsapp://send?text=$encodedText");

    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl);
      } else {
        // إذا لم يتوفر واتساب، نفتح خيارات المشاركة العامة في الجوال
        final Uri webUrl = Uri.parse("https://api.whatsapp.com/send?text=$encodedText");
        await launchUrl(webUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint("خطأ في المشاركة: $e");
    }
  }

  @override
  void initState() {
    super.initState();

    // 1. ضبط لغة التقويم الهجري للعربية (ليظهر "ذو القعدة")
    HijriCalendar.setLocal('ar');

    // 2. مراقب لحالة التطبيق
    WidgetsBinding.instance.addObserver(this);

    // 3. استدعاء الوظائف الأساسية عند البدء
    _loadSavedLocation();
    _updateTime(); // هذه الدالة ستعرض الآن "ذو القعدة" و "مايو"
    _loadLastPage();

    // 4. تحديث الوقت كل ثانية بشكل دوري
    Timer.periodic(const Duration(seconds: 1), (timer) => _updateTime());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // إذا عاد المستخدم للتطبيق من الخلفية، نحدث آخر صفحة قرأها فوراً
    if (state == AppLifecycleState.resumed) {
      _loadLastPage();
      _loadSavedLocation(); // تحديث الموقع أيضاً تحسباً لتغييره في الإعدادات
    }
  }

  @override
  void dispose() {
    // إزالة المراقب عند إغلاق الشاشة لتجنب استهلاك الذاكرة
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // تحميل الموقع المحفوظ من الإعدادات
  Future<void> _loadSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();

    // المفاتيح الموحدة التي استخدمناها في صفحة الإعدادات
    String? savedCity = prefs.getString('selectedCity');
    String? savedCountry = prefs.getString('country');

    if (mounted) {
      setState(() {
        displayCity = savedCity ?? "الرياض";
        displayCountry = savedCountry ?? "المملكة العربية السعودية";
      });
      // هنا سنضيف لاحقاً: _calculatePrayerTimes();
    }
  }

  // تحميل رقم آخر صفحة تم الوصول إليها في المصحف
  Future<void> _loadLastPage() async {
    final prefs = await SharedPreferences.getInstance();
    // عمل Reload لضمان قراءة أحدث قيمة تم حفظها من شاشات أخرى
    await prefs.reload();
    int? saved = prefs.getInt('last_quran_page');
    if (mounted) {
      setState(() {
        lastSavedPage = saved ?? 1;
      });
    }
  }

  // دالة تحديث نص الوقت والتاريخ
  void _updateTime() {
    if (mounted) {
      setState(() {
        // 1. تعريب الوقت (مثال: 02:15 مساءً)
        _timeString = DateFormat('hh:mm:ss a', 'ar').format(DateTime.now());

        // 2. تعريب الميلادي (مثال: 06 مايو 2026)
        _dateString = DateFormat('dd MMMM yyyy', 'ar').format(DateTime.now());

        // 3. تعريب الهجري (ليظهر: 19 ذو القعدة 1447)
        var today = HijriCalendar.now();

        // هنا السر: نستخدم getLongMonthName لإظهار الاسم بدلاً من الرقم
        _hijriString = "${today.hDay} ${today.getLongMonthName()} ${today.hYear}";
      });
    }
  }



  // --- دالة الزر (تم تصغير الأيقونة والخط والمسافات) ---
  Widget buildMenuButton(String title, IconData icon, Color color, BuildContext context, Widget destination) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => destination));
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF433431).withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFF2E1A16), width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0xFF2E1A16),
                offset: Offset(0, 4),
                blurRadius: 0
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: Colors.white),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. صورتك الجديدة النظيفة (بدون نصوص iStock) تظهر هنا تلقائياً
        Positioned.fill(
          child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover),
        ),

        // 2. الطبقة اللونية التي تمنح الواجهة طابعها "الكريمي" الفخم
        Positioned.fill(
          child: Container(color: const Color(0xFFDFDCD6).withValues(alpha: 0.75)),
        ),

        Scaffold(
          backgroundColor: Colors.transparent, // لجعل الـ Stack يظهر خلف الواجهة
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                children: [
                  const SizedBox(height: 10),

                  // --- الهيدر (شعار نور الهدى والمدينة) ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    child: Row(
                      textDirection: ui.TextDirection.rtl,
                      children: [
                        Expanded(
                          child: Container(
                            height: 110,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4F3E8).withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: const Color(0xFF2E1A16), width: 2),
                              boxShadow: const [BoxShadow(color: Color(0xFF2E1A16), offset: Offset(0, 4), blurRadius: 0)],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 55, height: 55,
                                  decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: const Color(0xFF2E1A16), width: 2)),
                                  child: const Center(
                                    child: Text("نُورُ\nالْهُدَى", textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, fontFamily: 'ZakhrfaOutline', height: 1.1, color: Color(0xFF2E1A16))),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                FittedBox(fit: BoxFit.scaleDown, child: Text("$displayCity، $displayCountry", style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF2E1A16)))),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            height: 110,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4F3E8).withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: const Color(0xFF2E1A16), width: 2),
                              boxShadow: const [BoxShadow(color: Color(0xFF2E1A16), offset: Offset(0, 4), blurRadius: 0)],
                            ),
                            child: ClipRRect(borderRadius: BorderRadius.circular(13), child: Image.asset('assets/images/label.png', fit: BoxFit.cover)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // كارت الوقت (مواقيت الصلاة)
                  _buildInfoCard(),

                  const SizedBox(height: 15),

                  // زر مواصلة القراءة
                  _buildJumpContainer(
                    offset: _readOff,
                    onHover: (h) => setState(() => _readOff = h ? -3 : 0),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => QuranPageScreen(startPage: lastSavedPage))).then((_) => _loadLastPage());
                      },
                      child: Container(
                        alignment: Alignment.center,
                        child: Text("📖 مواصلة القراءة (ص $lastSavedPage)", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // شبكة الأزرار (المصحف، الأجزاء، الأذكار...)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      childAspectRatio: 1.8,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: [
                        buildMenuButton("المصحف", Icons.menu_book, const Color(0xFF5D4037), context, const SurahIndexScreen()),
                        buildMenuButton("الأجزاء", Icons.grid_view, const Color(0xFF795548), context, const JuzScreen()),
                        buildMenuButton("الأذكار", Icons.favorite, const Color(0xFF8D6E63), context, const AzkarScreen()),
                        buildMenuButton("السبحة", Icons.fingerprint, const Color(0xFF4E342E), context, const SebhaScreen()),
                        buildMenuButton("المواقيت", Icons.access_time, const Color(0xFF3E2723), context, const PrayersScreen()),
                        buildMenuButton("الإعدادات", Icons.settings, const Color(0xFF2E1A16), context, const SettingsScreen()),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // أزرار التواصل الاجتماعي
                  // أزرار التواصل الاجتماعي في أسفل الشاشة
                  // أزرار التواصل الاجتماعي في أسفل الشاشة
                  Padding(
                    padding: const EdgeInsets.only(top: 30.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // زر الواتساب
                        _buildSocialCircle(
                            Icons.chat,
                            Colors.green,
                            _waOff,
                                (h) => setState(() => _waOff = h ? -5 : 0),
                                () => _showFastWhatsApp(context) // دالة الكرت السريع
                        ),
                        const SizedBox(width: 20),
                        // زر الماسنجر
                        _buildSocialCircle(
                            Icons.facebook,
                            Colors.blue,
                            _callOff,
                                (h) => setState(() => _callOff = h ? -5 : 0),
                                () => _showFastMessenger(context) // دالة الكرت السريع
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 1.5),
        boxShadow: const [
          BoxShadow(color: Colors.black, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        // ابحث عن هذا الجزء داخل _buildInfoCard
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- التحكم في التاريخ الهجري ---
              Text(
                _hijriString,
                style: TextStyle(
                  fontSize: 11,               // غير هذا الرقم لتكبير أو تصغير الخط
                  fontWeight: FontWeight.bold, // سمك الخط
                  color: Colors.black87,       // لون الخط
                  fontFamily: 'Zakhrfa',        // إذا كنت تستخدم خطاً عربياً معيناً
                ),
              ),

              const SizedBox(height: 4), // مسافة بسيطة بين السطرين

              // --- التحكم في التاريخ الميلادي ---
              Text(
                _dateString,
                style: TextStyle(
                  fontSize: 11,               // غير هذا الرقم لتكبير أو تصغير الخط
                  fontWeight: FontWeight.bold,// درجة السمك
                  color: Colors.black87,
                  fontFamily: 'Zakhrfa',// لون رمادي هادئ
                ),
              ),
            ],
          ),
          const SizedBox(width: 8), // مسافة بسيطة بين التاريخ والوقت
          Text(
            _timeString,
            // غير الرقم هنا إلى 14 (أصغر قليلاً ليعطي مساحة)
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFC5953B),
                fontFamily: 'DigitalKhat',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJumpContainer({required double offset, required Function(bool) onHover, required Widget child}) {
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 10),
        transform: Matrix4.translationValues(0, offset, 0),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.black, width: 1.5), boxShadow: [BoxShadow(color: Colors.black, offset: Offset(0, offset == 0 ? 3 : 6))]),
        child: child,
      ),
    );
  }



  Widget _buildSocialCircle(IconData icon, Color color, double offset, Function(bool) onHover, VoidCallback onTap) {
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap, // ينفذ الأمر المباشر
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, offset, 0),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: 1.5),
              boxShadow: [BoxShadow(color: Colors.black, offset: Offset(0, offset == 0 ? 3 : 7))]
          ),
          child: Icon(icon, color: color, size: 24),
        ),
      ),
    );
  }

  void _showFastWhatsApp(BuildContext context) {
    showDialog(
      context: context,
      // ✅ التحديث الجديد: استخدام withValues بدلاً من withOpacity
      barrierColor: Colors.black.withValues(alpha: 0.1),
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF5D4037), width: 2)
        ),
        backgroundColor: const Color(0xFFFDF5E6),
        title: const Text("انشر الخير", textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold)),
        content: const Text("شارك التطبيق لتنال الأجر بإذن الله", textAlign: TextAlign.center),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                minimumSize: const Size(double.infinity, 45)
            ),
            onPressed: () {
              Navigator.pop(context);
              _shareAppWithHeart();
            },
            child: const Text("تأكيد المشاركة", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  void _showFastMessenger(BuildContext context) {
    showDialog(
      context: context,
      // ✅ التحديث الجديد: استخدام withValues بدلاً من withOpacity
      barrierColor: Colors.black.withValues(alpha: 0.1),
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF5D4037), width: 2)
        ),
        backgroundColor: const Color(0xFFFDF5E6),
        title: const Text("تواصل معنا", textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold)),
        content: const Text("يسعدنا سماع مقترحاتك لتطوير التطبيق", textAlign: TextAlign.center),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                minimumSize: const Size(double.infinity, 45)
            ),
            onPressed: () {
              Navigator.pop(context);
              _launchMessenger();
            },
            child: const Text("فتح الماسنجر", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }
}




// --------------------السبحة ----------------------------2



class SebhaScreen extends StatefulWidget {
  const SebhaScreen({super.key});
  @override
  State<SebhaScreen> createState() => _SebhaScreenState();
}

class _SebhaScreenState extends State<SebhaScreen> {
  int counter = 0;
  String _currentZikr = "سبحان الله";
  final List<String> _zikrList = ["سبحان الله", "الحمد لله", "لا إله إلا الله", "الله أكبر", "أستغفر الله "];

  @override
  Widget build(BuildContext context) {

    const Color backgroundColor = Color(0xFFFDF5E6);
    const Color shadowColor = Color(0xFF5D4037);
    const Color appBarColor = Color(0xFF433431); // اللون البني الموحد

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text("السبحة الإلكترونية",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'ScheherazadeBold')),
        backgroundColor: appBarColor,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // 1. طبقة الخلفية المزخرفة (شفافة بنسبة 10%)
          Opacity(
            opacity: 0.1,
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/face.jpg"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // 2. محتوى السبحة
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    int next = (_zikrList.indexOf(_currentZikr) + 1) % _zikrList.length;
                    setState(() {
                      _currentZikr = _zikrList[next];
                      counter = 0;
                    });
                  },
                  child: _buildNeoCard(_currentZikr, isHighlight: true),
                ),
                const SizedBox(height: 40),
                const Text("عدد التسبيحات", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: shadowColor)),
                Text(
                    "$counter",
                    style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold, color: shadowColor)
                ),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => counter++);
                  },
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: shadowColor, width: 4),
                      boxShadow: const [
                        BoxShadow(color: shadowColor, offset: Offset(0, 8), blurRadius: 0),
                      ],
                    ),
                    child: const Center(
                        child: Text(
                            "سبّح",
                            style: TextStyle(color: shadowColor, fontSize: 28, fontWeight: FontWeight.bold)
                        )
                    ),
                  ),
                ),
                const SizedBox(height: 50),
                _buildResetButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNeoCard(String text, {bool isHighlight = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      decoration: BoxDecoration(
        color: isHighlight ? const Color(0xFF8D6E63) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF5D4037), width: 2.5),
        boxShadow: const [
          BoxShadow(color: Color(0xFF5D4037), offset: Offset(0, 5), blurRadius: 0),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.sync, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildResetButton() {
    return GestureDetector(
      onTap: () => setState(() => counter = 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF5D4037), width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0xFF5D4037), offset: Offset(0, 4), blurRadius: 0),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.refresh, color: Color(0xFF8D6E63)),
            SizedBox(width: 8),
            Text("تصفير العداد", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D4037))),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------- 3-----------------------------------------. شاشة الأذكار ---




// --- 1. شاشة تصنيفات الأذكار ---
class AzkarScreen extends StatelessWidget {
  const AzkarScreen({super.key});

  final Color primaryColor = const Color(0xFF8D6E63);
  final Color backgroundColor = const Color(0xFFFDF5E6);
  final Color shadowColor = const Color(0xFF5D4037);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // الخلفية الثابتة من الواجهة
        Positioned.fill(
          child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(color: const Color(0xFFBBB7AE).withValues(alpha: 0.9)),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text("الأذكار", style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'ScheherazadeBold')),
            backgroundColor: primaryColor.withValues(alpha: 0.2),
            foregroundColor: Colors.white,
            centerTitle: true,
            elevation: 0,
          ),
          body: FutureBuilder<List<String>>(
            future: QuranDbHelper.getAzkarCategories(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              List<String> categories = snapshot.data!;

              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: categories.length,
                itemBuilder: (context, i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: GestureDetector(
                      onTap: () async {
                        final list = await QuranDbHelper.getAzkarByCategory(categories[i]);
                        if (context.mounted) {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => AzkarDetailsPage(title: categories[i], azkarList: list)
                              )
                          );
                        }
                      },
                      // استبدل الـ Container الموجود داخل itemBuilder في AzkarScreen بهذا الكود:
                      child: Container(
                        // الهوامش والتباعد لضمان ظهور الظل بوضوح
                        margin: const EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          color: Colors.white, // بياض ناصع كما طلبت
                          borderRadius: BorderRadius.circular(15),
                          // الإطار البني الداكن (مثل كود المصحف الخاص بك)
                          border: Border.all(color: const Color(0xFF5D4037), width: 2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF5D4037), // نفس لون الإطار ليعطي تأثير العمق
                              offset: Offset(0, 5),     // الإزاحة للأسفل فقط ليعطي شكل الصندوق
                              blurRadius: 0,            // أهم نقطة: صفر تعني ظل حاد وصلب (تأثير 3D)
                            ),
                          ],
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
                            child: Text(
                              categories[i],
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF5D4037), // لون النص متناسق مع الإطار والظل
                                fontFamily: 'ZakhrfaOutline',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// --- 2. شاشة تفاصيل الأذكار ---------------------------------------------------





class AzkarDetailsPage extends StatefulWidget {
  final String title;
  final List azkarList;
  const AzkarDetailsPage({super.key, required this.title, required this.azkarList});

  @override
  State<AzkarDetailsPage> createState() => _AzkarDetailsPageState();
}

class _AzkarDetailsPageState extends State<AzkarDetailsPage> {
  // 1. متغيرات التحكم (نفس منطق المصحف)
  double _fontSize = 22.0;
  String _fontFamily = 'Amiri';
  bool _showSettings = false;



  @override
  void initState() {
    super.initState();
    _loadDefaultSettings(); // نادِ القيمة المحفوظة من صفحة الإعدادات
  }

  Future<void> _loadDefaultSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // جلب القيمة التي حفظها المستخدم في "صفحة الإعدادات"
      _fontSize = double.tryParse(prefs.getString('fontSize') ?? '24') ?? 24.0;
      _fontFamily = prefs.getString('font') ?? 'Amiri';
    });
  }







  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(color: const Color(0xFFFFFFFF).withValues(alpha: 0.85)),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(widget.title, style: const TextStyle(fontFamily: 'ScheherazadeBold')),
            backgroundColor: const Color(0xFF8D6E63).withValues(alpha: 0.9),
            foregroundColor: Colors.white,
            centerTitle: true,
            elevation: 0,
            actions: [
              // زر الإعدادات (نفس أيقونة المصحف)
              IconButton(
                icon: Icon(_showSettings ? Icons.close : Icons.format_size),
                onPressed: () => setState(() => _showSettings = !_showSettings),
              ),
            ],
          ),
          body: Stack(
            children: [
              ListView.builder(
                padding: const EdgeInsets.only(top: 10, bottom: 80, left: 15, right: 15),
                itemCount: widget.azkarList.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [BoxShadow(color: Colors.white.withValues(alpha: 0.5), blurRadius: 5)],
                    ),
                    // تمرير المتغيرات لـ ZekrCounterItem ليتم التحديث فعلياً
                    child: ZekrCounterItem(
                      item: widget.azkarList[index],
                      fontSize: _fontSize,
                      fontFamily: _fontFamily,
                    ),
                  );
                },
              ),

              // 2. شريط الإعدادات السريع (المحاكاة)
              if (_showSettings) _buildQuickSettings(),
            ],
          ),
        ),
      ],
    );
  }

  // دالة الإعدادات السريعة (نفس تصميم المصحف اللي عندك)
  Widget _buildQuickSettings() {
    return Positioned(
      bottom: 20, left: 20, right: 20,
      child: Material(
        elevation: 10,
        borderRadius: BorderRadius.circular(15),
        color: const Color(0xFF433431).withValues(alpha: 0.95),
        child: Container(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("تخصيص الخط", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  const Icon(Icons.text_fields, color: Colors.white, size: 20),
                  Expanded(
                    child: Slider(
                      value: _fontSize,
                      min: 14, max:32,
                      activeColor: const Color(0xFFC6A664),
                      inactiveColor: Colors.white24,
                      onChanged: (v) => setState(() => _fontSize = v),
                    ),
                  ),
                  Text(_fontSize.toInt().toString(), style: const TextStyle(color: Colors.white)),
                ],
              ),
              // خيارات أنواع الخطوط
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['Zakhrfa', 'ScheherazadeBold', 'UthmanTNB', 'Lalezar','TajweedV4'].map((font) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(font, style: const TextStyle(fontSize: 12)),
                        selected: _fontFamily == font,
                        onSelected: (selected) {
                          if (selected) setState(() => _fontFamily = font);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 3. عنصر العداد (البطاقة) --------------------------------------




class ZekrCounterItem extends StatefulWidget {
  final dynamic item;
  final double fontSize;  // 👈 إضافة هذا
  final String fontFamily; // 👈 إ
  const ZekrCounterItem({
    super.key,
    required this.item,
    required this.fontSize,
    required this.fontFamily,



  });

  @override
  State<ZekrCounterItem> createState() => _ZekrCounterItemState();
}

class _ZekrCounterItemState extends State<ZekrCounterItem> with AutomaticKeepAliveClientMixin {
  late int count;
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    // ✅ هنا نضع القيد الصحيح:
    // 1. استخراج العدد المطلوب تكراره من البيانات القادمة من الفهرس
    var rawCount = widget.item['count'] ?? "1";
    count = int.tryParse(rawCount.toString()) ?? 1;

    // ❌ لا نضع هنا _loadUserFontSettings لأن الخط يأتي "حوالة" من الصفحة الأم
  }



  @override
  Widget build(BuildContext context) {

    super.build(context);
    String zekrText = widget.item['text'] ?? "";


    return GestureDetector(
      onTap: () {
        if (count > 0) {
          HapticFeedback.mediumImpact();
          setState(() => count--);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        key: ValueKey(zekrText),
        margin: const EdgeInsets.only(bottom: 25, left: 8, right: 8), // هوامش موزونة
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFF5D4037), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFF5D4037),
              offset: Offset(0, 5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              // حشو داخلي متساوي لضبط المسافات من كل الجهات
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              child: Column(
                mainAxisSize: MainAxisSize.min, // لجعل الحاوية تتمدد حسب طول النص فقط
                crossAxisAlignment: CrossAxisAlignment.stretch, // لضبط عرض العناصر
                children: [
                  // 1. نص الذكر: مضبوط في المنتصف وبخط واضح
                  Text(
                    zekrText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      // 👈 هنا التعديل الجوهري:
                      fontFamily: widget.fontFamily, // نستخدم الخط المختار من الإعدادات
                      fontSize: widget.fontSize,     // نستخدم الحجم المختار من الإعدادات

                      fontWeight: FontWeight.bold, // يمكنك تركه ثابتاً أو تمريره أيضاً
                      color: count == 0 ? Colors.grey : const Color(0xFF1A1A1A),
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 25), // مسافة ثابتة ومنظمة قبل العداد

                  // 2. حاوية العداد: مضبوطة في المنتصف تماماً
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 150), // عرض أدنى للزر ليكون شكله متناسق
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                      decoration: BoxDecoration(
                        // تغيير اللون بناءً على حالة العداد
                        color: count == 0 ? Colors.green.withValues(alpha: 0.1) : const Color(0xFFAE971E),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: count == 0 ? Colors.brown: const Color(0xFF5D4037),
                            width: 1.5
                        ),
                      ),
                      child: Text(
                        count == 0 ? "تم بحمد الله" : "المتبقي: $count",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          // ✅ الربط الصحيح والمباشر مع القيم القادمة من الإعدادات
                          fontFamily: widget.fontFamily,
                          fontSize: widget.fontSize,
                          fontWeight: FontWeight.bold,
                          color: count == 0 ? Colors.grey : const Color(0xFF1A1A1A),
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 3. طبقة الانتهاء (عند وصول العداد للصفر)
            if (count == 0)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5), // تعتيم بسيط لإظهار النجاح
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Center(
                    child: Icon(Icons.check_circle, color: Color(0xFFAE971E), size: 80),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}




// --- 4. شاشة الإعدادات -----------------------------------------------------------------
// 1. الجزء الأول: تعريف الشاشة (الرأس)




class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<dynamic> _allCities = [];
  String selectedFont = 'Amiri';
  String selectedFontSize = '24';
  String selectedFontWeight = 'Normal';
  String selectedCity = "Riyadh";


  // بدلاً من final Color... اجعلها هكذا:
  Color primaryColor = Color(0xFF8D6E63);
  Color backgroundColor = Color(0xFFFDF5E6);
  Color shadowColor = Color(0xFF5D4037);

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadCities();

  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      // 1. تثبيت الألوان (الوضع العادي) لضمان عدم وجود أخطاء
      backgroundColor = const Color(0xFFFDF5E6);
      primaryColor = const Color(0xFF8D6E63);
      shadowColor = const Color(0xFF5D4037);

      // 2. تحميل إعدادات الخط العربي
      selectedFont = prefs.getString('font') ?? 'Amiri';

      String savedSize = prefs.getString('fontSize') ?? '24';
      List<String> allowedSizes = ['18', '22', '24', '28', '32'];
      selectedFontSize = allowedSizes.contains(savedSize) ? savedSize : '24';

      selectedFontWeight = prefs.getString('fontWeight') ?? 'Normal';

      // 3. تحميل المدينة الافتراضية
      selectedCity = prefs.getString('city') ?? 'Riyadh';
    });
  }

  // 1. تعديل دالة تحميل المدن لضمان استلام البيانات بشكل صحيح
  Future<void> _loadCities() async {
    // 1. طلب المدن من المساعد
    final List<Map<String, dynamic>> dbCities = await QuranDbHelper.getAllCities();

    // 2. تحديث الواجهة بالبيانات الحقيقية (الـ 53 مدينة)
    if (mounted) {
      setState(() {
        if (dbCities.isNotEmpty) {
          _allCities = dbCities;
          debugPrint("📊 تم تحديث الواجهة بـ ${dbCities.length} مدينة");
        } else {
          // إذا فشل تماماً (وهذا لن يحدث الآن) نضع الطوارئ
          _allCities = [
            {"city": "الرياض", "country": "المملكة العربية السعودية", "lat": 24.7136, "lng": 46.6753},
          ];
        }
      });
    }
  }

  // 2. تعديل دالة الحفظ لتستخدم المفاتيح التي تعتمد عليها الواجهة الرئيسية
  Future<void> _saveAllSettings() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. منطق حفظ المدينة والموقع (كما هو عندك)
    final Map<String, dynamic> cityData = _allCities.firstWhere(
          (c) => c['city'] == selectedCity,
      orElse: () => <String, dynamic>{},
    );

    if (cityData.isNotEmpty) {
      await prefs.setString('city', selectedCity);
      await prefs.setString('selectedCity', selectedCity);
      await prefs.setString('country', cityData['country']?.toString() ?? "");

      double lat = double.tryParse(cityData['lat'].toString()) ?? 24.7136;
      double lng = double.tryParse(cityData['lng'].toString()) ?? 46.6753;

      await prefs.setDouble('latitude', lat);
      await prefs.setDouble('longitude', lng);
    }

    // 2. حفظ إعدادات الخط (كما هي عندك)
    await prefs.setString('font', selectedFont);
    await prefs.setString('fontSize', selectedFontSize);
    await prefs.setString('fontWeight', selectedFontWeight);



    // إظهار رسالة التأكيد للمستخدم
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ تم حفظ التعديلات وتحديث الثيم بنجاح"),
          backgroundColor: Colors.green,
        ),
      );
    }

    // انتظر قليلاً ثم عد للشاشة الرئيسية لتطبيق التغييرات
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    // العودة للرئيسية وتصفير المسار (لإعادة بناء التطبيق بالثيم الجديد)
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text("الإعدادات والتخصيص",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white, fontFamily: 'ScheherazadeBold')),
        backgroundColor: const Color(0xFF433431), // لون البني الموحد الذي اعتمدناه
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        elevation: 0,
      ),
      body: Stack( // وضعنا الـ Stack هنا لتركيب الخلفية تحت المحتوى
        children: [
          // 1. طبقة الخلفية المزخرفة (شفافة بنسبة 10%)
          Opacity(
            opacity: 0.1,
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/face.jpg"), // تأكد أن الامتداد jpg في المجلدات عندك
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // 2. محتوى الإعدادات (ListView)
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            children: [
              _buildSectionTitle("إعدادات الخط العربي"),
              _build3DDropdownButton("نوع الخط", selectedFont, ['Amiri','AmiriBold' ,'UthmanTNB', 'AmiriQuran', 'ZakhrfaOutline', 'Scheherazade', 'ScheherazadeBold','DigitalKhat', 'MeQuran', 'TajweedV4', 'Zakhrfa', 'HafsScript'], (v) => setState(() => selectedFont = v!)),
              _build3DDropdownButton("الحجم", selectedFontSize, ['18', '22', '24', '28', '32'], (v) => setState(() => selectedFontSize = v!)),
              _build3DDropdownButton("السمك", selectedFontWeight, ['Normal', 'Bold','blackBold'], (v) => setState(() => selectedFontWeight = v!)),

              const SizedBox(height: 10),
              const Divider(height: 10, color: Colors.grey),

              _buildSectionTitle("الموقع والمواقيت"),
              _build3DCityDropdown(),

              const SizedBox(height: 20),
              _buildSaveButton(),
            ],
          ),
        ],
      ),
    );
  }

  // --- الأزرار الأصلية مع تقليل الارتفاع والمسافات ---

  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 5),
    child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: shadowColor), textAlign: TextAlign.center),
  );

  Widget _build3DButtonContainer({required Widget child, Color? color}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        // تم نقل اللون لداخل الـ decoration لحل خطأ color isn't defined
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: shadowColor, width: 2),
        boxShadow: [
          BoxShadow(
            // حل تحذير withOpacity باستخدام التحديث الجديد
              color: shadowColor.withValues(alpha: 0.8), // أو ببساطة shadowColor إذا أردته معتماً
              offset: const Offset(0, 4),
              blurRadius: 0
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _build3DDropdownButton(String title, String value, List<String> items, ValueChanged<String?> onChanged) {
    return _build3DButtonContainer(
      child: ListTile(
        dense: true, // جعل الليست تايل "مضغوطاً"
        visualDensity: VisualDensity.compact, // تقليل المساحات الداخلية
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: shadowColor, fontSize: 14)),
        trailing: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: items.contains(value) ? value : items.first,
            icon: Icon(Icons.arrow_drop_down_circle, color: primaryColor, size: 20),
            style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 14),
            items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
            onChanged: onChanged,
            dropdownColor: backgroundColor,
          ),
        ),
      ),
    );


  }



  Widget _build3DCityDropdown() {
    if (_allCities.isEmpty) {
      return _build3DButtonContainer(child: const ListTile(title: Text("جاري تحميل المدن...", style: TextStyle(fontSize: 14))));
    }
    bool cityExists = _allCities.any((c) => c['city'] == selectedCity);
    String currentCity = cityExists ? selectedCity : _allCities[0]['city'];

    return _build3DButtonContainer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: currentCity,
            icon: Icon(Icons.location_on, color: primaryColor, size: 20),
            style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 14),
            items: _allCities.map((c) => DropdownMenuItem<String>(
                value: c['city'].toString(),
                child: Text("${c['city']} - ${c['country']}", style: const TextStyle(fontSize: 13))
            )).toList(),
            onChanged: (val) => setState(() => selectedCity = val!),
            dropdownColor: backgroundColor,
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return GestureDetector(
      onTap: _saveAllSettings,
      child: _build3DButtonContainer(
        color: primaryColor,
        child: const SizedBox(
          height: 50, // تقليل ارتفاع زر الحفظ من 60 لـ 50
          width: double.infinity,
          child: Center(
            child: Text("حفظ الإعدادات", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}


// --- 5------------------------------------------------------. شاشة المواقيت ---



class PrayersScreen extends StatefulWidget {
  const PrayersScreen({super.key});

  @override
  State<PrayersScreen> createState() => _PrayersScreenState();
}

class _PrayersScreenState extends State<PrayersScreen> {
  String _selectedCity = "الرياض";
  String _timeLeft = "00:00:00";
  String _nextPrayerName = "جاري الحساب...";
  Timer? _timer;
  Map<String, String> _prayerTimes = {};
  bool _isLoading = true;

  // تعريف محرك التنبيهات
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initNotifications(); // تهيئة نظام التنبيهات
    _initializeData();    // حساب المواقيت
  }

  // دالة تهيئة التنبيهات (لا تلمس الأقواس هنا)
  // دالة تهيئة التنبيهات المحدثة للإصدار 21
  Future<void> _initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    // التعديل هنا: أضفنا كلمة (settings:) قبل المتغير
    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );

    tz_data.initializeTimeZones();
  }

  // دالة جدولة التنبيه لكل صلاة
  Future<void> _schedulePrayerNotification(int id, String name, DateTime time) async {
    if (time.isBefore(DateTime.now())) return;

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: id, // أضفنا id:
      title: 'حان وقت صلاة $name', // أضفنا title:
      body: 'حي على الصلاة، موعد أذان $name في $_selectedCity', // أضفنا body:
      scheduledDate: tz.TZDateTime.from(time, tz.local), // أضفنا scheduledDate:
      notificationDetails: const NotificationDetails( // أضفنا notificationDetails:
        android: AndroidNotificationDetails(
          'prayer_channel',
          'Prayer Times',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      // تم استبدال السطر الذي كان يسبب خطأ UILocalNotificationDateInterpretation
      // في الإصدار 21، يتم التعامل مع التوقيت بشكل تلقائي أو عبر قيم أخرى
    );
  }

  Future<void> _initializeData() async {
    await _loadSavedCityAndCalculate();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // أضف متغير للدولة في أعلى كلاس المواقيت
  String _selectedCountry = "المملكة العربية السعودية";

  Future<void> _loadSavedCityAndCalculate() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. القراءة من الذاكرة (استخدمنا المفاتيح الموحدة)
    // تم استخدام 'selectedCity' و 'country' لتطابق ما يتم حفظه في الإعدادات
    String savedCityName = prefs.getString('selectedCity') ?? "الرياض";
    String savedCountryName = prefs.getString('country') ?? "المملكة العربية السعودية";

    double lat = prefs.getDouble('latitude') ?? 24.7136;
    double lng = prefs.getDouble('longitude') ?? 46.6753;

    if (mounted) {
      setState(() {
        // 2. حل خطأ Undefined name عبر استخدام المتغيرات المعرفة في الكلاس (التي تبدأ بـ _)
        _selectedCity = savedCityName;
        _selectedCountry = savedCountryName; // الآن استخدمنا الحقل الذي كان يظهر أنه غير مستخدم
      });

      // 3. تحديث المواقيت بناءً على الإحداثيات
      _updatePrayersByLocation(lat, lng);
    }
  }

  void _updatePrayersByLocation(double latitude, double longitude) {
    final myCoordinates = Coordinates(latitude, longitude);
    final params = CalculationMethod.umm_al_qura.getParameters();
    final prayerTimes = PrayerTimes.today(myCoordinates, params);

    if (mounted) {
      setState(() {
        _prayerTimes = {
          "الفجر": DateFormat('HH:mm').format(prayerTimes.fajr),
          "الشروق": DateFormat('HH:mm').format(prayerTimes.sunrise),
          "الظهر": DateFormat('HH:mm').format(prayerTimes.dhuhr),
          "العصر": DateFormat('HH:mm').format(prayerTimes.asr),
          "المغرب": DateFormat('HH:mm').format(prayerTimes.maghrib),
          "العشاء": DateFormat('HH:mm').format(prayerTimes.isha),
        };
        _isLoading = false;
        _updateNextPrayer();
      });

      // جدولة التنبيهات تلقائياً
      _schedulePrayerNotification(1, "الفجر", prayerTimes.fajr);
      _schedulePrayerNotification(2, "الظهر", prayerTimes.dhuhr);
      _schedulePrayerNotification(3, "العصر", prayerTimes.asr);
      _schedulePrayerNotification(4, "المغرب", prayerTimes.maghrib);
      _schedulePrayerNotification(5, "العشاء", prayerTimes.isha);
    }
  }

  void _updateNextPrayer() {
    if (_prayerTimes.isEmpty) return;
    final now = DateTime.now();
    final currentTime = DateFormat('HH:mm').format(now);
    List<String> prayerNames = ["الفجر", "الشروق", "الظهر", "العصر", "المغرب", "العشاء"];
    String nextName = "الفجر";

    for (String name in prayerNames) {
      if (currentTime.compareTo(_prayerTimes[name]!) < 0) {
        nextName = name;
        break;
      }
    }
    setState(() { _nextPrayerName = nextName; });
  }

  void _calculateTimeLeft() {
    if (_prayerTimes.isEmpty || _nextPrayerName == "جاري الحساب...") return;
    final now = DateTime.now();
    final nextTimeStr = _prayerTimes[_nextPrayerName]!;
    final parts = nextTimeStr.split(':');
    final prayerTime = DateTime(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
    var targetTime = prayerTime;
    if (targetTime.isBefore(now)) { targetTime = targetTime.add(const Duration(days: 1)); }
    Duration diff = targetTime.difference(now);
    if (mounted) {
      setState(() { _timeLeft = _formatDuration(diff); });
      if (diff.inSeconds <= 0) { _updateNextPrayer(); }
    }
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    return "${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) => _calculateTimeLeft());
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5E6), // لون احتياطي
      appBar: AppBar(
        title: const Text("مواقيت الصلاة", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Scheherazade')),
        backgroundColor: const Color(0xFF433431),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        elevation: 0,
      ),
      body: Stack( // استخدمنا Stack لضمان عدم حدوث أخطاء في الأقواس داخل Container
        children: [
          // 1. طبقة الخلفية المزخرفة (شفافة جداً)
          Opacity(
            opacity: 0.1, // تخفيف الصورة بنسبة 10%
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/face.jpg"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // 2. طبقة المحتوى
          _isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF8D6E63)))
              : Column(
            children: [
              const SizedBox(height: 10),
              _buildNeoCard("الموقع: $_selectedCity - $_selectedCountry", Icons.location_on),
              _buildNeoCard("متبقي على $_nextPrayerName: $_timeLeft", Icons.timer, isHighlight: true),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text("مواقيت اليوم", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D4037), fontSize: 18)),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: _prayerTimes.length,
                  itemBuilder: (context, index) {
                    String key = _prayerTimes.keys.elementAt(index);
                    String value = _prayerTimes[key]!;
                    return _buildPrayerListItem(key, value);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNeoCard(String text, IconData icon, {bool isHighlight = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isHighlight ? const Color(0xFF8D6E63) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF5D4037), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF5D4037),
            offset: Offset(0, 4),
            blurRadius: 0,
          )
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: isHighlight ? Colors.white : const Color(0xFF5D4037)),
          const SizedBox(width: 15),
          Expanded(child: Text(text, style: TextStyle(color: isHighlight ? Colors.white : const Color(0xFF5D4037), fontWeight: FontWeight.bold, fontSize: 15))),
        ],
      ),
    );
  }

  Widget _buildPrayerListItem(String name, String time) {
    bool isNext = (name == _nextPrayerName);
    return Container(
      // تم وضع التباعد هنا في الـ margin بدلاً من bottom البرمجي
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: isNext ? const Color(0xFFFFF3E0) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isNext ? const Color(0xFFAE971E) : const Color(0xFF5D4037), width: 2.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF5D4037),
            offset: Offset(0, 5),
            blurRadius: 0,
          )
        ],
      ),
      child: ListTile(
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D4037), fontSize: 18)),
        trailing: Text(time, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8D6E63), fontSize: 20)),
      ),
    );
  }


}


//------------------------------------------------ -----فهرسة السور تبوبيب---------




class SurahIndexScreen extends StatelessWidget {

  // احذف السطر القديم تماماً وضع هذا مكانه
  const SurahIndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF5E6),
        appBar: AppBar(
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text(
            "فهرس السور",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF433431),
          centerTitle: true,
        ),
        // 👈 استخدام Stack هنا أيضاً لدمج الخلفية مع القائمة
        body: Stack(
          children: [
            // 1. طبقة الخلفية المزخرفة (نفس الكود الذي استخدمناه في السبحة والأجزاء)
            Opacity(
              opacity: 0.1, // شفافة جداً حتى لا تزعج القارئ
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/face.jpg"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // 2. محتوى الفهرس (FutureBuilder)
            FutureBuilder<List<Map<String, dynamic>>>(
              future: QuranDbHelper.getSurahs(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF8D6E63)));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("لم يتم العثور على سور في قاعدة البيانات"));
                }

                final dbSurahs = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: dbSurahs.length,
                  itemBuilder: (context, index) {
                    final surah = dbSurahs[index];
                    int surahNum = surah['number'] ?? (index + 1);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: GestureDetector(
                        onTap: () {
                          int pageToOpen = surah['page'] ?? 1;
                          debugPrint("🚀 جاري الانتقال لصفحة: $pageToOpen");
                          Navigator.push(context, MaterialPageRoute(
                            builder: (context) => QuranPageScreen(startPage: pageToOpen),
                          ));
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white, // جعل خلفية الكرت بيضاء مع شفافية بسيطة جداً ليمتزج مع الزخرفة
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: const Color(0xFF5D4037), width: 2),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFF5D4037),
                                offset: Offset(0, 5),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF8D6E63),
                              child: Text("$surahNum",
                                  style: const TextStyle(color: Colors.white, fontSize: 14)),
                            ),
                            title: Text(
                                  () {
                                int sNum = index.toInt() + 1;
                                if (sNum == 102) return String.fromCharCode(0xE102);
                                return String.fromCharCode(0xE000 + sNum);
                              }(),
                              style: const TextStyle(
                                  fontFamily: 'SurahNameV2',
                                  fontSize: 35,
                                  color: Color(0xFF5D4037)
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

}

class QuranPageScreen extends StatefulWidget {
  final int startPage;
  const QuranPageScreen({super.key, required this.startPage});

  @override
  State<QuranPageScreen> createState() => _QuranPageScreenState();
}

class _QuranPageScreenState extends State<QuranPageScreen> with WidgetsBindingObserver {
  late PageController _pageController;
  final Map<int, List<Map<String, dynamic>>> _pagesMap = {};
  final Map<int, String> _surahStarts = {};
  final List<Map<String, dynamic>> _allSurahs = [];
  bool _isLoading = true;
  int _currentPage = 1;

  double _currentFontSize = 22.0;            // تعريف واحد فقط وبحجم 22 كما طلبت
  String _selectedFont = 'ScheherazadeBold'; // الخط الافتراضي شهرزاد
  bool _showSettings = false;         // تحديد الحجم الافتراضي 22



  String _getCurrentSurahName(int page) {
    if (_surahStarts.isEmpty) return "المصحف الشريف";

    String currentSurah = "المصحف الشريف";
    // ترتيب المفاتيح (أرقام الصفحات) لضمان البحث الصحيح
    var sortedPages = _surahStarts.keys.toList()..sort();

    for (var startPage in sortedPages) {
      if (page >= startPage) {
        currentSurah = _surahStarts[startPage]!;
      } else {
        break; // توقف بمجرد تجاوز الصفحة الحالية
      }
    }
    return currentSurah;
  }

  @override
  void initState() {
    super.initState();
    _currentPage = widget.startPage;
    _pageController = PageController(initialPage: widget.startPage - 1);
    _loadData();
  }

  Future<void> _saveLastPage(int pageNum) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_quran_page', pageNum);
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final List<Map<String, dynamic>> dbSurahs = await QuranDbHelper.getSurahs();
      final List<Map<String, dynamic>> dbAyahs = await QuranDbHelper.getAllAyahs();
      _pagesMap.clear();
      _surahStarts.clear();
      _allSurahs.clear();
      _allSurahs.addAll(dbSurahs);
      for (var v in dbAyahs) {
        int p = v['page'] ?? 1;
        _pagesMap.putIfAbsent(p, () => []).add(v);
        if (v['ayah_num'].toString() == "1") {
          _surahStarts[p] = v['name_ar'] ?? "سورة";
        }
      }
      if (mounted) {
        setState(() => _isLoading = false);
        Future.delayed(const Duration(milliseconds: 150), () {
          if (_pageController.hasClients) {
            _pageController.jumpToPage(widget.startPage - 1);
          }
        });
      }
    } catch (e) {
      debugPrint("❌ خطأ: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. الخلفية الموحدة للتطبيق (اللمة الجمالية)
        Positioned.fill(
          child: Image.asset('assets/images/face.jpg', fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(color: const Color(0xFFBBB7AE).withValues(alpha: 0.9)), // طبقة كريمية دافئة
        ),

        Scaffold(
          backgroundColor: Colors.transparent, // لجعل الخلفية تظهر
          appBar: AppBar(
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(
              // ✅ هنا التعديل الجوهري يا أبا علاء:
              _getCurrentSurahName(_currentPage),
              style: const TextStyle(
                  fontSize: 18, // كبرنا الخط قليلاً للوضوح
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'ScheherazadeBold'
              ),
            ),
            backgroundColor: const Color(0xFF433431),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(
                  _showSettings ? Icons.close : Icons.format_size,
                  color: Colors.white,
                ),
                onPressed: () => setState(() => _showSettings = !_showSettings),
              ),
              IconButton(
                icon: const Icon(
                  Icons.format_list_numbered_rtl,
                  color: Colors.white,
                ),
                onPressed: _showSurahIndex,
              ),
            ],
          ),
          body: Stack(
            children: [
              // شريط التقدم الذهبي الملكي
              Positioned(
                top: 0, left: 0, right: 0,
                child: LinearProgressIndicator(
                  value: _currentPage / 604,
                  backgroundColor: Colors.brown.withValues(alpha: 0.1),
                  color: const Color(0xFFF3F1EE),
                  minHeight: 4,
                ),
              ),

              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFC6A664)))
                  : PageView.builder(
                controller: _pageController,
                itemCount: 604,
                reverse: true,
                onPageChanged: (index) async {
                  await _saveLastPage(index + 1);
                  HapticFeedback.selectionClick();
                  setState(() => _currentPage = index + 1);
                },
                itemBuilder: (context, index) {
                  return AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, child) {
                      double value = 0.0;
                      if (_pageController.position.haveDimensions) {
                        value = index - _pageController.page!;
                      }
                      return Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(value * 0.3)
                          ..multiply(Matrix4.diagonal3Values(1 - (value.abs() * 0.04), 1.0, 1.0)),
                        alignment: value > 0 ? Alignment.centerRight : Alignment.centerLeft,
                        child: child,
                      );
                    },
                    child: _buildQuranPage(index + 1),
                  );
                },
              ),

              if (_showSettings) _buildQuickSettings(),
            ],
          ),
        ),
      ],
    );
  }

  // --- واجهة الإعدادات بشكل "ملموم" وأنيق ---
  Widget _buildQuickSettings() {
    // 1. جعلنا شهرزاد هو الأول في القائمة ليكون الافتراضي
    List<String> availableFonts = ['ScheherazadeBold', 'HafsScript', 'AmiriBold', 'MeQuran'];

    return Positioned(
      top: 5, left: 10, right: 10,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          border: Border.all(color: const Color(0xFFC6A664), width: 2),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("تخصيص القراءة",
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF433431), fontFamily: 'ScheherazadeBold')),
            const Divider(),

            DropdownButton<String>(
              value: availableFonts.contains(_selectedFont) ? _selectedFont : availableFonts.first,
              isExpanded: true,
              underline: const SizedBox(),
              items: availableFonts.map((font) {
                return DropdownMenuItem(
                  value: font,
                  child: Text(
                    font == 'HafsScript' ? "خط حفص العثماني" :
                    font == 'AmiriBold' ? "الخط الأميري عريض" :
                    font == 'MeQuran' ? "خط مصحف المدينة" :
                    font == 'ScheherazadeBold' ? "خط شهرزاد العريض" : "خط افتراضي",
                    style: const TextStyle(fontFamily: 'ScheherazadeBold'), // توحيد الخط في القائمة
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedFont = newValue;
                  });
                }
              },
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF433431)),
                  onPressed: () => setState(() => _currentFontSize -= 2),
                ),
                // عرض الحجم الحالي
                Text("حجم الخط: ${_currentFontSize.toInt()}",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'ScheherazadeBold')),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: Color(0xFF433431)),
                  onPressed: () => setState(() => _currentFontSize += 2),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuranPage(int pageNum) {
    List<Map<String, dynamic>> verses = List<Map<String, dynamic>>.from(_pagesMap[pageNum] ?? []);
    List<Widget> pageElements = [];
    List<Map<String, dynamic>> currentSurahVerses = [];

    for (int i = 0; i < verses.length; i++) {
      var v = verses[i];
      if (v['ayah_num'].toString() == "1") {
        if (currentSurahVerses.isNotEmpty) {
          pageElements.add(_buildVersesBlock(currentSurahVerses));
          currentSurahVerses = [];
        }
        pageElements.add(_buildSurahHeaderCard(v['name_ar'] ?? "", int.tryParse(v['surah_num'].toString()) ?? 1));
      }
      currentSurahVerses.add(v);
    }
    if (currentSurahVerses.isNotEmpty) {
      pageElements.add(_buildVersesBlock(currentSurahVerses));
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      children: [
        ...pageElements,
        // تم حذف SizedBox و Container الخاص برقم الصفحة القديم من هنا
      ],
    );
  }

  Widget _buildVersesBlock(List<Map<String, dynamic>> versesList) {
    if (versesList.isEmpty) return const SizedBox.shrink();

    int surahNum = versesList.first['surah_num'] ?? 0;
    const String basmalahStandard = "بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ";

    bool isStartOfSurah = versesList.any((v) => v['ayah_num'] == 1);
    bool showBasmalahHeader = (surahNum != 1 && surahNum != 9 && isStartOfSurah);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFC6A664), width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(17),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8D6E63).withValues(alpha: 0.1),
              blurRadius: 10,
              spreadRadius: 2,
            )
          ],
        ),
        child: Column(
          children: [
            if (showBasmalahHeader)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(
                  basmalahStandard,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'ScheherazadeBold',
                    fontSize: _currentFontSize - 8,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF433431),
                  ),
                ),
              ),

            // هنا التعديل الجذري لحل مشكلة الـ List<Null>
            RichText(
              textAlign: TextAlign.center,
              textDirection: ui.TextDirection.rtl,
              text: TextSpan(
                // أضفنا <InlineSpan> لتحديد النوع ومنع الخطأ
                children: versesList.map<InlineSpan>((v) {
                  String text = v['text'] ?? "";
                  int ayahNum = v['ayah_num'] ?? 0;

                  if (showBasmalahHeader && ayahNum == 1) {
                    text = text.length > 38 ? text.substring(38).trim() : "";
                  }

                  return TextSpan(
                    text: text.isEmpty ? "" : "$text ",
                    style: TextStyle(
                      fontFamily: _selectedFont,
                      fontSize: _currentFontSize,
                      height: 2.2,
                      color: const Color(0xFF1A1A1A),
                    ),
                    children: [
                      TextSpan(
                        text: " ﴿$ayahNum﴾ ",
                        style: TextStyle(
                          fontFamily: 'DigitalKhat',
                          fontSize: _currentFontSize - 6,
                          color: const Color(0xFF8C6B26),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),

            // فاصل أنيق قبل رقم الصفحة
            const Divider(color: Color(0xFFC6A664), thickness: 0.5, indent: 60, endIndent: 60),

            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                "صفحة $_currentPage",
                style: const TextStyle(
                  fontFamily: 'ScheherazadeBold',
                  fontSize: 14,
                  color: Color(0xFF8C6B26),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahHeaderCard(String surahName, int surahNumber) {
    String surahKey = (surahNumber == 102) ? String.fromCharCode(0xE102) : String.fromCharCode(0xE000 + surahNumber);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 15),
      height: 60,
      decoration: BoxDecoration(
        image: const DecorationImage(image: AssetImage('assets/images/label.png'), fit: BoxFit.contain, opacity: 0.2), // خلفية خفيفة خلف العنوان
      ),
      alignment: Alignment.center,
      child: Text(" ﴾ $surahKey ﴿ ", textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: 'SurahNameV2', fontSize: 32, color: Color(
              0xFF1C0E0E))),
    );
  }

  void _showSurahIndex() {
    // كود الفهرس يبقى كما هو عندك مع تعديل بسيط في الألوان ليتناسب مع "اللمة الحلوة"
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFDF5E6),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Directionality(
        textDirection: ui.TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text("فهرس السور", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF433431))),
              const Divider(color: Color(0xFFECD3D3)),
              Expanded(
                child: ListView.builder(
                  itemCount: 114,
                  itemBuilder: (context, index) {
                    var surah = _allSurahs[index];
                    int sNum = index + 1;
                    return ListTile(
                      leading: CircleAvatar(backgroundColor: const Color(0xFFC6A664), child: Text("$sNum", style: const TextStyle(color: Colors.white, fontSize: 12))),
                      title: Text(String.fromCharCode(sNum == 102 ? 0xE102 : 0xE000 + sNum),
                          style: const TextStyle(fontFamily: 'SurahNameV2', fontSize: 25, color: Color(0xFF433431))),
                      onTap: () {
                        _pageController.jumpToPage(surah['page'] - 1);
                        Navigator.pop(context);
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
} // نهاية الكلاس

// --- شاشة الأجزاء (JuzScreen) ---

class JuzScreen extends StatelessWidget {
  const JuzScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<int> juzPages = [
      1, 22, 42, 62, 82, 102, 122, 142, 162, 182,
      202, 222, 242, 262, 282, 302, 322, 342, 362, 382,
      402, 422, 442, 462, 482, 502, 522, 542, 562, 582
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFDF5E6),
      appBar: AppBar(
        title: const Text("الأجزاء الثلاثون"),
        backgroundColor: const Color(0xFF8D6E63),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      // استخدمنا Stack لوضع الخلفية خلف الشبكة (Grid)
      body: Stack(
        children: [
          // 1. طبقة الخلفية المزخرفة (نفس فكرة السبحة)
          Opacity(
            opacity: 0.1, // شفافة جداً لكي لا تؤثر على وضوح أرقام الأجزاء
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/face.jpg"), // تأكد من وجود الصورة
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // 2. محتوى الأجزاء (الـ GridView)
          Directionality(
            textDirection: ui.TextDirection.rtl,
            child: GridView.builder(
              padding: const EdgeInsets.all(15),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 15,
                  crossAxisSpacing: 15,
                  childAspectRatio: 1.1
              ),
              itemCount: 30,
              itemBuilder: (context, index) => _buildJuzButton(
                  index + 1,
                  context,
                  QuranPageScreen(startPage: juzPages[index])
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJuzButton(int juzNumber, BuildContext context, Widget destination) {
    int unicodePoint = 0xE000 + juzNumber;
    String juzNameSymbol = String.fromCharCode(unicodePoint);

    return GestureDetector(
      onTap: () async {
        // 1. الانتقال للمصحف
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => destination),
        );

        // 2. العودة للرئيسية مع إشارة تحديث
        if (context.mounted) {
          Navigator.pop(context, true);
        }
      }, // <-- إغلاق الـ onTap
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF7E1AD),
              Color(0xFFD4AF37),
              Color(0xFFC5A028),
            ],
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFE3CCCC), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),// تم تصحيح withValues للنسخ القديمة/الجديدة
              offset: const Offset(0, 10),
              blurRadius: 10,
              spreadRadius: -3,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              juzNameSymbol,
              style: const TextStyle(
                fontFamily: 'JuzName',
                color: Color(0xFF5D4037),
                fontSize: 12,
                height: 1.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "الجزء $juzNumber",
              style: const TextStyle(
                color: Color(0xFF5D4037),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ), // <-- إغلاق الـ Container
    ); // <-- إغلاق الـ GestureDetector
  } // <-- إغلاق دالة _buildJuzButton
} // <-- إغلاق كلاس JuzScreen


