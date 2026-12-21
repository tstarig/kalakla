import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:adhan/adhan.dart';
import '../main.dart';
import '../home/daily_verse.dart';
import '../azkar/azkar_screen.dart';
import '../prayer/hijri_uq.dart';
import '../prayer/prayers_screen.dart';
import '../quran/quran_screen.dart';
import 'db_helper.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // ---------------------------------------------------------------------------
  // القنوات
  // ---------------------------------------------------------------------------

  final AndroidNotificationChannel _prayerChannel =
  const AndroidNotificationChannel(
    'prayer_channel_v7',
    'مواقيت الصلاة',
    description: 'إشعارات أوقات الصلاة والأذان',
    importance: Importance.max,
    playSound: true,
    sound: RawResourceAndroidNotificationSound('adhan'),
    audioAttributesUsage: AudioAttributesUsage.alarm,
    enableVibration: true,
  );

  // قناة التذكيرات (السحور والأذكار وآية اليوم): صوت افتراضي بدون أذان
  final AndroidNotificationChannel _reminderChannel =
  const AndroidNotificationChannel(
    'reminders_channel_v1',
    'التذكيرات',
    description: 'السحور والأذكار وآية اليوم',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  // قناة تنبيه الصلاة بنغمة الإشعار الافتراضية (بدل صوت الأذان الكامل)
  final AndroidNotificationChannel _alertChannel =
  const AndroidNotificationChannel(
    'prayer_alert_v1',
    'تنبيه الصلاة',
    description: 'تنبيه بنغمة قصيرة عند دخول وقت الصلاة',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  // قناة التنبيه الصامت: إشعار ظاهر بلا صوت ولا اهتزاز
  final AndroidNotificationChannel _silentChannel =
  const AndroidNotificationChannel(
    'prayer_silent_v1',
    'تنبيه الصلاة (صامت)',
    description: 'إشعار صامت عند دخول وقت الصلاة',
    importance: Importance.defaultImportance,
    playSound: false,
    enableVibration: false,
  );

  // ---------------------------------------------------------------------------
  // تفاصيل الإشعارات
  // ---------------------------------------------------------------------------

  static const AndroidNotificationDetails _prayerDetails =
  AndroidNotificationDetails(
    'prayer_channel_v7',
    'مواقيت الصلاة',
    channelDescription: 'إشعارات أوقات الصلاة والأذان',
    importance: Importance.max,
    priority: Priority.max,
    playSound: true,
    sound: RawResourceAndroidNotificationSound('adhan'),
    audioAttributesUsage: AudioAttributesUsage.alarm,
    enableVibration: true,
    category: AndroidNotificationCategory.alarm,
    fullScreenIntent: false,
    visibility: NotificationVisibility.public,
  );

  static const AndroidNotificationDetails _reminderDetails =
  AndroidNotificationDetails(
    'reminders_channel_v1',
    'التذكيرات',
    channelDescription: 'السحور والأذكار وآية اليوم',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
    enableVibration: true,
    visibility: NotificationVisibility.public,
  );

  static const AndroidNotificationDetails _alertDetails =
  AndroidNotificationDetails(
    'prayer_alert_v1',
    'تنبيه الصلاة',
    channelDescription: 'تنبيه بنغمة قصيرة عند دخول وقت الصلاة',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
    enableVibration: true,
    visibility: NotificationVisibility.public,
  );

  static const AndroidNotificationDetails _silentDetails =
  AndroidNotificationDetails(
    'prayer_silent_v1',
    'تنبيه الصلاة (صامت)',
    channelDescription: 'إشعار صامت عند دخول وقت الصلاة',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    playSound: false,
    enableVibration: false,
    visibility: NotificationVisibility.public,
  );

  // ---------------------------------------------------------------------------
  // التهيئة والأذونات
  // ---------------------------------------------------------------------------

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Riyadh'));

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    await createChannels();

    _initialized = true;
  }

  Future<void> createChannels() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
    _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(_prayerChannel);
    await androidPlugin?.createNotificationChannel(_reminderChannel);
    await androidPlugin?.createNotificationChannel(_alertChannel);
    await androidPlugin?.createNotificationChannel(_silentChannel);
    await _cleanupLegacy(androidPlugin);
  }

  static const List<int> _legacyKursyIds = [880, 881, 888, 889];
  static const List<String> _legacyChannelIds = [
    'prayer_channel',
    'prayer_channel_v2',
    'prayer_channel_v3',
    'prayer_channel_v4',
    'prayer_channel_v5', 'prayer_channel_v6',
    'kursy_channel',
    'kursy_channel_v2',
    'kursy_channel_v3',
  ];

  /// تنظيف ما خلّفته الإصدارات السابقة (مرة واحدة فقط).
  Future<void> _cleanupLegacy(AndroidFlutterLocalNotificationsPlugin? androidPlugin) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('legacy_notifications_cleaned_v7') ?? false) return;

    for (final int id in _legacyKursyIds) {
      try {
        await _notifications.cancel(id: id);
      } catch (e) {
        debugPrint('تعذّر إلغاء إشعار قديم $id: $e');
      }
    }

    // صيغة deleteNotificationChannel تختلف بين إصدارات المكتبة (مُسمّاة أو موضعية)،
    // فنجرّب الصيغتين بأمان بدل أن نكسر البناء.
    final dynamic dyn = androidPlugin;
    for (final String channelId in _legacyChannelIds) {
      try {
        await dyn?.deleteNotificationChannel(channelId: channelId);
      } catch (_) {
        try {
          await dyn?.deleteNotificationChannel(channelId);
        } catch (e) {
          debugPrint('تعذّر حذف القناة القديمة $channelId: $e');
        }
      }
    }

    await prefs.setBool('legacy_notifications_cleaned_v7', true);
  }

  Future<bool> requestAzanPermissions() async {
    if (!_initialized) {
      await initialize();
    }

    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
    _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final bool notificationGranted =
        await androidPlugin?.requestNotificationsPermission() ?? true;

    await androidPlugin?.requestExactAlarmsPermission();
    await androidPlugin?.requestFullScreenIntentPermission();

    return notificationGranted;
  }

  // ---------------------------------------------------------------------------
  // حالة الأذونات
  // ---------------------------------------------------------------------------

  Future<bool> areNotificationsEnabled() async {
    if (!_initialized) {
      await initialize();
    }
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
    _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await androidPlugin?.areNotificationsEnabled() ?? true;
  }

  Future<bool> canScheduleExactAlarms() async {
    if (!_initialized) {
      await initialize();
    }
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
    _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await androidPlugin?.canScheduleExactNotifications() ?? true;
  }

  Future<void> openExactAlarmSettings() async {
    if (!_initialized) {
      await initialize();
    }
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
    _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  // ---------------------------------------------------------------------------
  // الضغط على الإشعار: يفتح الشاشة مباشرة (بدون مسارات مسمّاة)
  // ---------------------------------------------------------------------------

  void _onNotificationResponse(NotificationResponse response) {
    final String? payload = response.payload;
    debugPrint("تم النقر على الإشعار، الـ Payload هو: $payload");

    final NavigatorState? nav = navigatorKey.currentState;
    if (nav == null) return;

    switch (payload) {
      case 'prayer':
      case 'suhoor':
      case 'zakat_fitr':
      case 'eid':
        nav.push(MaterialPageRoute(builder: (_) => const PrayersScreen()));
        break;
      case 'adhkar_morning':
      case 'adhkar_evening':
        nav.push(MaterialPageRoute(builder: (_) => const AzkarScreen()));
        break;
      case 'ayat_kursy':
      case 'daily_verse':
        nav.push(MaterialPageRoute(builder: (_) => const SurahIndexScreen()));
        break;
      case 'wird_mulk':
        _openSurahFromReminder(67);
        break;
      case 'wird_kahf':
        _openSurahFromReminder(18);
        break;
    }
  }

  Future<AndroidScheduleMode> _scheduleMode() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
    _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final bool? canExact = await androidPlugin?.canScheduleExactNotifications();

    if (canExact == false) {
      debugPrint('⚠️ إذن المنبّهات الدقيقة غير ممنوح، سيتم استخدام الجدولة التقريبية');
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    return AndroidScheduleMode.exactAllowWhileIdle;
  }

  // ---------------------------------------------------------------------------
  // الأذان
  // ---------------------------------------------------------------------------

  Future<void> schedulePrayer({
    required int id,
    required String prayerName,
    required DateTime prayerTime,
    required String city,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    if (prayerTime.isBefore(DateTime.now())) {
      return;
    }

    final tz.TZDateTime scheduledDate = tz.TZDateTime.from(prayerTime, tz.local);
    final AndroidScheduleMode mode = await _scheduleMode();

    await _notifications.zonedSchedule(
      id: id,
      title: 'حان وقت صلاة $prayerName',
      body: 'حي على الصلاة • أذان $prayerName في $city',
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(android: _prayerDetails),
      androidScheduleMode: mode,
      payload: 'prayer',
    );
  }

  Future<void> cancelPrayer(int id) async {
    if (!_initialized) await initialize();
    await _notifications.cancel(id: id);
  }

  static const List<String> _prayerNames = [
    'الفجر',
    'الظهر',
    'العصر',
    'المغرب',
    'العشاء',
  ];

  int _prayerId(int dayOffset, int prayerIndex) => 100 + (dayOffset * 10) + prayerIndex;

  // ---- وضع التنبيه لكل صلاة: adhan (أذان كامل) | alert (تنبيه بنغمة) | silent (صامت) | off (متوقف) ----
  static String prayerModeKey(int prayerIndex) => 'prayer_mode_$prayerIndex';

  NotificationDetails _detailsForMode(String mode) {
    switch (mode) {
      case 'alert':
        return const NotificationDetails(android: _alertDetails);
      case 'silent':
        return const NotificationDetails(android: _silentDetails);
      default:
        return const NotificationDetails(android: _prayerDetails);
    }
  }

  Future<List<String>> getPrayerModes() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return List<String>.generate(5, (int i) => prefs.getString(prayerModeKey(i)) ?? 'adhan');
  }

  Future<void> setPrayerMode(int prayerIndex, String mode) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(prayerModeKey(prayerIndex), mode);
  }

  Future<void> scheduleAllPrayers({
    required double lat,
    required double lng,
    required String city,
    int days = 7,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('azan_notifications_enabled') ?? true)) return;

    for (int d = 0; d < days; d++) {
      for (int p = 0; p < 5; p++) {
        await _notifications.cancel(id: _prayerId(d, p));
      }
    }

    final Coordinates coordinates = Coordinates(lat, lng);
    final CalculationParameters params = CalculationMethod.umm_al_qura.getParameters();
    final DateTime today = DateTime.now();
    final AndroidScheduleMode mode = await _scheduleMode();
    final List<String> modes = await getPrayerModes();

    for (int d = 0; d < days; d++) {
      final DateTime date = today.add(Duration(days: d));
      final DateComponents comps = DateComponents(date.year, date.month, date.day);
      final PrayerTimes times = PrayerTimes(coordinates, comps, params);

      final List<DateTime> prayerTimes = [
        times.fajr,
        times.dhuhr,
        times.asr,
        times.maghrib,
        times.isha,
      ];

      for (int p = 0; p < prayerTimes.length; p++) {
        final DateTime prayerTime = prayerTimes[p];
        if (prayerTime.isBefore(DateTime.now())) continue;
        if (modes[p] == 'off') continue;

        final tz.TZDateTime scheduledDate = tz.TZDateTime.from(prayerTime, tz.local);

        await _notifications.zonedSchedule(
          id: _prayerId(d, p),
          title: 'حان وقت صلاة ${_prayerNames[p]}',
          body: modes[p] == 'adhan'
              ? 'حي على الصلاة • أذان ${_prayerNames[p]} في $city'
              : 'حان الآن وقت ${_prayerNames[p]} في $city',
          scheduledDate: scheduledDate,
          notificationDetails: _detailsForMode(modes[p]),
          androidScheduleMode: mode,
          payload: 'prayer',
        );
      }
    }
  }

  Future<void> scheduleAllPrayersFromSavedLocation({int days = 7}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('azan_notifications_enabled') ?? true)) return;

    final double lat = prefs.getDouble('latitude') ?? 24.7136;
    final double lng = prefs.getDouble('longitude') ?? 46.6753;
    final String city = prefs.getString('selectedCity') ?? 'الرياض';

    await scheduleAllPrayers(lat: lat, lng: lng, city: city, days: days);
  }

  Future<void> stopPrayerToday(int prayerIndex) async {
    if (!_initialized) await initialize();
    await _notifications.cancel(id: _prayerId(0, prayerIndex));
  }

  Future<void> cancelAll() async {
    await _notifications.cancelAll();
    // إيقاف الأذان لا يعني إيقاف التذكيرات (السحور والأذكار والأوراد...)
    await rescheduleAllReminders();
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() {
    return _notifications.pendingNotificationRequests();
  }

  // ===========================================================================
  // التذكيرات الجديدة: السحور + الأذكار + آية اليوم + التصحيح الهجري
  // ===========================================================================

  // معرّفات التذكيرات (بعيدة عن 100-199 للأذان و880-999 القديمة)
  static const int _suhoorBase = 500;          // 500..529
  static const int _adhkarMorningBase = 600;   // 600..629
  static const int _adhkarEveningBase = 650;   // 650..679
  static const int _dailyVerseBase = 700;      // 700..729
  static const int _mulkBase = 730;            // 730..759 (سورة الملك: ليلة لكل يوم)
  static const int _kahfBase = 760;            // 760..769 (سورة الكهف: جمعات الشهر القادم)
  static const int _reminderDays = 30;

  // مفاتيح الإعدادات
  static const String kSuhoorEnabled = 'suhoor_enabled';
  static const String kSuhoorMinutes = 'suhoor_minutes_before';
  static const String kSuhoorText = 'suhoor_text';
  static const String kAdhkarEnabled = 'adhkar_notifications_enabled';
  static const String kVerseEnabled = 'daily_verse_enabled';
  static const String kVerseHour = 'daily_verse_hour';
  static const String kVerseMinute = 'daily_verse_minute';
  static const String kHijriAdjust = 'hijri_adjustment_days';
  static const String kMulkEnabled = 'wird_mulk_enabled';
  static const String kMulkHour = 'wird_mulk_hour';
  static const String kMulkMinute = 'wird_mulk_minute';
  static const String kKahfEnabled = 'wird_kahf_enabled';
  static const String kKahfHour = 'wird_kahf_hour';
  static const String kKahfMinute = 'wird_kahf_minute';

  /// أوقات الصلاة ليوم معيّن من الموقع المحفوظ.
  Future<PrayerTimes> _timesFor(DateTime date) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final double lat = prefs.getDouble('latitude') ?? 24.7136;
    final double lng = prefs.getDouble('longitude') ?? 46.6753;
    return PrayerTimes(
      Coordinates(lat, lng),
      DateComponents(date.year, date.month, date.day),
      CalculationMethod.umm_al_qura.getParameters(),
    );
  }

  Future<void> _cancelRange(int base, int count) async {
    for (int i = 0; i < count; i++) {
      await _notifications.cancel(id: base + i);
    }
  }

  Future<void> _scheduleAt({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    required String payload,
    required AndroidScheduleMode mode,
  }) async {
    if (when.isBefore(DateTime.now())) return;
    await _notifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: const NotificationDetails(android: _reminderDetails),
      androidScheduleMode: mode,
      payload: payload,
    );
  }

  // ---- منبّه السحور ----
  Future<void> scheduleSuhoor() async {
    if (!_initialized) await initialize();
    await _cancelRange(_suhoorBase, _reminderDays);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(kSuhoorEnabled) ?? false)) return;

    final int minutes = prefs.getInt(kSuhoorMinutes) ?? 30;
    final String text = prefs.getString(kSuhoorText) ??
        'قاربَ الإمساك، تسحّروا فإن في السحور بركة';
    final AndroidScheduleMode mode = await _scheduleMode();
    final DateTime today = DateTime.now();

    for (int d = 0; d < _reminderDays; d++) {
      final DateTime day = today.add(Duration(days: d));
      final PrayerTimes t = await _timesFor(day);
      await _scheduleAt(
        id: _suhoorBase + d,
        title: 'السحور 🌙',
        body: text,
        when: t.fajr.subtract(Duration(minutes: minutes)),
        payload: 'suhoor',
        mode: mode,
      );
    }
  }

  // ---- أذكار الصباح والمساء ----
  Future<void> scheduleAdhkar() async {
    if (!_initialized) await initialize();
    await _cancelRange(_adhkarMorningBase, _reminderDays);
    await _cancelRange(_adhkarEveningBase, _reminderDays);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(kAdhkarEnabled) ?? false)) return;

    final AndroidScheduleMode mode = await _scheduleMode();
    final DateTime today = DateTime.now();

    for (int d = 0; d < _reminderDays; d++) {
      final DateTime day = today.add(Duration(days: d));
      final PrayerTimes t = await _timesFor(day);

      await _scheduleAt(
        id: _adhkarMorningBase + d,
        title: 'أذكار الصباح ☀️',
        body: 'ابدأ يومك بذكر الله، حان وقت أذكار الصباح',
        when: t.fajr.add(const Duration(minutes: 20)),
        payload: 'adhkar_morning',
        mode: mode,
      );
      await _scheduleAt(
        id: _adhkarEveningBase + d,
        title: 'أذكار المساء 🌙',
        body: 'حان وقت أذكار المساء، حصّن نفسك بذكر الله',
        when: t.maghrib.add(const Duration(minutes: 10)),
        payload: 'adhkar_evening',
        mode: mode,
      );
    }
  }

  // ---- آية اليوم (آية مختلفة كل يوم) ----
  Future<void> scheduleDailyVerse() async {
    if (!_initialized) await initialize();
    await _cancelRange(_dailyVerseBase, _reminderDays);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(kVerseEnabled) ?? false)) return;

    final int hour = prefs.getInt(kVerseHour) ?? 8;
    final int minute = prefs.getInt(kVerseMinute) ?? 0;
    final AndroidScheduleMode mode = await _scheduleMode();
    final DateTime today = DateTime.now();

    for (int d = 0; d < _reminderDays; d++) {
      final DateTime day = today.add(Duration(days: d));
      await _scheduleAt(
        id: _dailyVerseBase + d,
        title: 'آية اليوم 📖',
        body: DailyVerse.forDate(day).notificationText,
        when: DateTime(day.year, day.month, day.day, hour, minute),
        payload: 'daily_verse',
        mode: mode,
      );
    }
  }

  // ---- سورة الملك كل ليلة ----
  Future<void> scheduleMulk() async {
    if (!_initialized) await initialize();
    await _cancelRange(_mulkBase, _reminderDays);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(kMulkEnabled) ?? false)) return;

    final int hour = prefs.getInt(kMulkHour) ?? 22;
    final int minute = prefs.getInt(kMulkMinute) ?? 0;
    final AndroidScheduleMode mode = await _scheduleMode();
    final DateTime today = DateTime.now();

    for (int d = 0; d < _reminderDays; d++) {
      final DateTime day = today.add(Duration(days: d));
      await _scheduleAt(
        id: _mulkBase + d,
        title: 'ورد الليلة: سورة الملك 🌙',
        body: 'كان النبي ﷺ لا ينام حتى يقرأ «الم تنزيل» و«تبارك الذي بيده الملك»',
        when: DateTime(day.year, day.month, day.day, hour, minute),
        payload: 'wird_mulk',
        mode: mode,
      );
    }
  }

  // ---- سورة الكهف كل جمعة ----
  Future<void> scheduleKahf() async {
    if (!_initialized) await initialize();
    await _cancelRange(_kahfBase, 10);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(kKahfEnabled) ?? false)) return;

    final int hour = prefs.getInt(kKahfHour) ?? 8;
    final int minute = prefs.getInt(kKahfMinute) ?? 0;
    final AndroidScheduleMode mode = await _scheduleMode();
    final DateTime today = DateTime.now();

    int n = 0;
    for (int d = 0; d < _reminderDays; d++) {
      final DateTime day = today.add(Duration(days: d));
      if (day.weekday != DateTime.friday) continue;
      await _scheduleAt(
        id: _kahfBase + n,
        title: 'جمعة مباركة 🌿 سورة الكهف',
        body: 'من قرأ سورة الكهف يوم الجمعة أضاء له من النور ما بين الجمعتين',
        when: DateTime(day.year, day.month, day.day, hour, minute),
        payload: 'wird_kahf',
        mode: mode,
      );
      n++;
    }
  }

  // ---- زكاة الفطر وتهنئة العيدين ----
  static const int _eidBase = 770;            // 770..779
  static const int _eidLookAheadDays = 60;
  static const String kEidEnabled = 'eid_reminders_enabled'; // الافتراضي: مفعّل

  /// تذكير بزكاة الفطر في آخر يومين من رمضان (الرابعة عصراً)،
  /// وتهنئة صباح عيد الفطر وعيد الأضحى قبل الشروق بنصف ساعة.
  /// التواريخ من جدول أم القرى مع تصحيح التاريخ الهجري المحفوظ.
  Future<void> scheduleEidReminders() async {
    if (!_initialized) await initialize();
    await _cancelRange(_eidBase, 10);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(kEidEnabled) ?? true)) return;

    final int adjust = prefs.getInt(kHijriAdjust) ?? 0;
    final AndroidScheduleMode mode = await _scheduleMode();
    final DateTime now = DateTime.now();
    int zakatSlot = 0;

    for (int d = 0; d < _eidLookAheadDays; d++) {
      final DateTime day = DateTime(now.year, now.month, now.day + d);
      final HijriDate? h = HijriUq.fromGregorian(DateTime(day.year, day.month, day.day + adjust));
      if (h == null || !HijriUq.supports(h.year)) continue;

      if (h.month == 9) {
        final int left = HijriUq.daysInMonth(h.year, 9) - h.day;
        if (left <= 1 && zakatSlot < 3) {
          await _scheduleAt(
            id: _eidBase + zakatSlot,
            title: 'زكاة الفطر 🌙',
            body: left == 0
                ? 'آخر أيام رمضان، لا تنسَ إخراج زكاة الفطر قبل صلاة العيد'
                : 'اقترب العيد، أخرج زكاة الفطر عنك وعمّن تعول قبل صلاة العيد',
            when: DateTime(day.year, day.month, day.day, 16, 0),
            payload: 'zakat_fitr',
            mode: mode,
          );
          zakatSlot++;
        }
      } else if ((h.month == 10 && h.day == 1) || (h.month == 12 && h.day == 10)) {
        final bool fitr = h.month == 10;
        final PrayerTimes t = await _timesFor(day);
        await _scheduleAt(
          id: _eidBase + (fitr ? 5 : 6),
          title: fitr ? 'عيد الفطر المبارك 🌙' : 'عيد الأضحى المبارك 🐑',
          body: fitr
              ? 'الله أكبر الله أكبر الله أكبر، لا إله إلا الله، والله أكبر الله أكبر ولله الحمد. تقبّل الله منا ومنكم، ولا تنسَ زكاة الفطر قبل الصلاة'
              : 'الله أكبر الله أكبر الله أكبر، لا إله إلا الله، والله أكبر الله أكبر ولله الحمد. تقبّل الله منا ومنكم',
          when: t.sunrise.subtract(const Duration(minutes: 30)),
          payload: 'eid',
          mode: mode,
        );
      }
    }
  }

  /// يفتح السورة في المصحف عند النقر على إشعار الورد.
  Future<void> _openSurahFromReminder(int surahNum) async {
    try {
      final List<Map<String, dynamic>> surahs = await QuranDbHelper.getSurahs();
      final Map<String, dynamic> row = surahs.firstWhere(
            (Map<String, dynamic> m) => (m['number'] as num).toInt() == surahNum,
      );
      final int page = (row['page'] as num).toInt();
      navigatorKey.currentState?.push(
        MaterialPageRoute<void>(builder: (_) => QuranPageScreen(startPage: page)),
      );
    } catch (e) {
      debugPrint('تعذّر فتح السورة من التذكير: $e');
      navigatorKey.currentState?.push(
        MaterialPageRoute<void>(builder: (_) => const SurahIndexScreen()),
      );
    }
  }

  /// يعيد جدولة كل التذكيرات (استدعِها من الإعدادات ومن بدء التطبيق).
  Future<void> rescheduleAllReminders() async {
    await scheduleSuhoor();
    await scheduleAdhkar();
    await scheduleDailyVerse();
    await scheduleMulk();
    await scheduleKahf();
    await scheduleEidReminders();
  }

  // ---- تصحيح التاريخ الهجري (+/- يوم) ----
  Future<int> getHijriAdjustment() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt(kHijriAdjust) ?? 0;
  }

  Future<void> setHijriAdjustment(int days) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(kHijriAdjust, days.clamp(-2, 2));
  }

  // ---------------------------------------------------------------------------
  // التجارب والاختبارات
  // ---------------------------------------------------------------------------

  Future<void> testNotification() async {
    if (!_initialized) {
      await initialize();
    }

    final tz.TZDateTime fireAt =
    tz.TZDateTime.now(tz.local).add(const Duration(minutes: 1));

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('prayer_test_fire_at', fireAt.millisecondsSinceEpoch);

    await _notifications.zonedSchedule(
      id: 999,
      title: 'نور الهدى 🔔',
      body: 'هذا إشعار تجريبي للتأكد من عمل نظام الإشعارات.',
      scheduledDate: fireAt,
      notificationDetails: const NotificationDetails(android: _prayerDetails),
      androidScheduleMode: await _scheduleMode(),
      payload: 'test',
    );
  }

  Future<void> stopTestPrayerNow() async {
    if (!_initialized) await initialize();
    await _notifications.cancel(id: 999);
  }

  // ---------------------------------------------------------------------------
  // آية الكرسي: أُلغيت الجدولة التلقائية. الدالتان خاملتان للتوافق فقط.
  // ---------------------------------------------------------------------------

  Future<void> scheduleAyatKursyAlarm() async {
    if (!_initialized) await initialize();
  }

  Future<void> stopKursyNow() async {
    if (!_initialized) await initialize();
  }

  // ---------------------------------------------------------------------------
  // التشخيص
  // ---------------------------------------------------------------------------

  Future<String> diagnose() async {
    if (!_initialized) await initialize();

    final AndroidFlutterLocalNotificationsPlugin? android =
    _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final bool? enabled = await android?.areNotificationsEnabled();
    final bool? exact = await android?.canScheduleExactNotifications();
    final List<PendingNotificationRequest> pending =
    await _notifications.pendingNotificationRequests();
    final List<AndroidNotificationChannel> channels =
        await android?.getNotificationChannels() ?? [];

    final StringBuffer sb = StringBuffer();
    sb.writeln('الإشعارات مفعّلة: $enabled');
    sb.writeln('المنبّهات الدقيقة: $exact');
    sb.writeln('المجدولة: ${pending.map((e) => e.id).toList()}');
    for (final AndroidNotificationChannel c in channels) {
      final AndroidNotificationSound? s = c.sound;
      final String soundName =
      s is RawResourceAndroidNotificationSound ? s.sound : '${s?.runtimeType}';
      sb.writeln('قناة ${c.id}: importance=${c.importance}, sound=$soundName');
    }
    return sb.toString();
  }
}