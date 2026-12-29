import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/models.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _studyChannelId = 'bcs_study_alarms';
  static const _exerciseChannelId = 'bcs_exercise_alarms';

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Dhaka'));

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  Future<bool> requestPermissions() async {
    if (!_initialized || kIsWeb) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final notifOk = await android?.requestNotificationsPermission() ?? true;
      await android?.requestExactAlarmsPermission();
      return notifOk;
    } catch (e) {
      debugPrint('Permission request error: $e');
      return false;
    }
  }

  NotificationDetails _studyDetails(AppLanguage lang) {
    final isBn = lang == AppLanguage.bn;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _studyChannelId,
        isBn ? 'পড়ার অ্যালার্ম' : 'Study Alarms',
        channelDescription: isBn
            ? 'শিফট অনুযায়ী পড়ার সময় শুরু হলে অ্যালার্ম নোটিফিকেশন'
            : 'Alarms reminding you when your shift-aware study slot begins',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        category: AndroidNotificationCategory.alarm,
      ),
    );
  }

  NotificationDetails _exerciseDetails(AppLanguage lang) {
    final isBn = lang == AppLanguage.bn;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _exerciseChannelId,
        isBn ? 'ব্যায়ামের অ্যালার্ম' : 'Exercise Alarms',
        channelDescription: isBn
            ? 'পড়ার ১৫ মিনিট আগে ব্যায়ামের অ্যালার্ম নোটিফিকেশন'
            : 'Alarms reminding you to exercise 15 minutes before studying',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        category: AndroidNotificationCategory.alarm,
      ),
    );
  }

  /// Cancels all previous alarms and schedules weekly recurring study & exercise alarms
  /// matched to each day's shift schedule.
  Future<void> rescheduleAllAlarms({
    required List<ShiftModel> shifts,
    required AppSettings settings,
  }) async {
    if (!_initialized || kIsWeb) return;
    try {
      await _plugin.cancelAll();
      final isBn = settings.language == AppLanguage.bn;

      for (final shift in shifts) {
        final slots = _alarmSlotsForShift(shift.type);
        final mainSlot = slots.first;

        // 1. Study Alarm (main slot)
        if (settings.studyAlarmEnabled) {
          await _scheduleWeekly(
            id: shift.weekday * 10 + 1,
            weekday: shift.weekday,
            hour: mainSlot.$1,
            minute: mainSlot.$2,
            title: isBn ? 'পড়ার সময় হয়েছে!' : 'Time to Study!',
            body: shift.plannedNote(settings.language).isNotEmpty
                ? shift.plannedNote(settings.language)
                : (isBn
                    ? 'আপনার ফোকাস সেশন শুরু করুন।'
                    : 'Start your focus study session.'),
            details: _studyDetails(settings.language),
          );

          // Optional second slot alarm (Tuesday/Friday afternoon, Wednesday afternoon)
          if (slots.length > 1) {
            final second = slots[1];
            await _scheduleWeekly(
              id: shift.weekday * 10 + 2,
              weekday: shift.weekday,
              hour: second.$1,
              minute: second.$2,
              title: isBn
                  ? 'দ্বিতীয় পড়ার স্লট শুরু'
                  : 'Second Study Slot',
              body: shift.plannedNote(settings.language),
              details: _studyDetails(settings.language),
            );
          }
        }

        // 2. Exercise Alarm (15 minutes before main study slot)
        if (settings.exerciseReminderEnabled) {
          var exTotalMins = mainSlot.$1 * 60 + mainSlot.$2 - settings.exerciseMinutes;
          if (exTotalMins < 0) exTotalMins += 24 * 60;
          await _scheduleWeekly(
            id: shift.weekday * 10 + 3,
            weekday: shift.weekday,
            hour: exTotalMins ~/ 60,
            minute: exTotalMins % 60,
            title: isBn
                ? 'ব্যায়ামের সময় (${settings.exerciseMinutes} মিনিট)'
                : 'Exercise Time (${settings.exerciseMinutes} min)',
            body: isBn
                ? 'পড়ার আগে হালকা স্ট্রেচ, দ্রুত হাঁটা বা স্কিপিং করুন।'
                : 'Light stretch, brisk walk, or skipping before studying.',
            details: _exerciseDetails(settings.language),
          );
        }
      }
    } catch (e) {
      debugPrint('Failed to schedule alarms: $e');
    }
  }

  Future<void> showFocusCompleteNotification({
    required AppLanguage lang,
    required bool isExercise,
    required String subjectName,
  }) async {
    if (!_initialized || kIsWeb) return;
    final isBn = lang == AppLanguage.bn;
    try {
      await _plugin.show(
        id: 9001,
        title: isExercise
            ? (isBn ? 'ব্যায়াম সম্পন্ন!' : 'Exercise Complete!')
            : (isBn ? 'ফোকাস সেশন শেষ!' : 'Focus Session Complete!'),
        body: isExercise
            ? (isBn
                ? 'এখন মনোযোগ দিয়ে পড়া শুরু করতে পারেন।'
                : 'Ready to start your focused study session.')
            : (isBn
                ? '$subjectName শেষ! সিলেবাস চেকলিস্টে টিক দিন ও বিরতি নিন।'
                : '$subjectName done! Submit your syllabus checklist & take a break.'),
        notificationDetails:
            isExercise ? _exerciseDetails(lang) : _studyDetails(lang),
      );
    } catch (e) {
      debugPrint('showFocusCompleteNotification error: $e');
    }
  }

  Future<void> showTestNotification(AppLanguage lang) async {
    if (!_initialized || kIsWeb) return;
    final isBn = lang == AppLanguage.bn;
    try {
      await requestPermissions();
      await _plugin.show(
        id: 9999,
        title: isBn
            ? 'বিসিএস ফোকাস অ্যালার্ম চালু আছে'
            : 'BCS Focus Alarm Active',
        body: isBn
            ? 'পড়ার সময় ও ব্যায়ামের ১৫ মিনিট আগে আপনি অ্যালার্ম পাবেন।'
            : 'You will receive alarms for study slots and pre-study exercise.',
        notificationDetails: _studyDetails(lang),
      );
    } catch (e) {
      debugPrint('showTestNotification error: $e');
    }
  }

  /// Alarm (hour, minute) pairs matching the January 2027 PDF routine.
  List<(int, int)> _alarmSlotsForShift(ShiftType type) {
    switch (type) {
      case ShiftType.evening:
        return const [(8, 0)];
      case ShiftType.morning:
        return const [(4, 45), (16, 30)];
      case ShiftType.doubleDuty:
        return const [(5, 0)];
      case ShiftType.dayOff:
        return const [(8, 0), (15, 0)];
    }
  }

  Future<void> _scheduleWeekly({
    required int id,
    required int weekday,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required NotificationDetails details,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    while (scheduled.weekday != weekday || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }
}
