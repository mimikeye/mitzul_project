
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _dailyNotificationId = 100;

  static const String _title = '오늘의 밑줄';
  static const String _body = '오늘의 문장에 밑줄을 그어보세요✍️';

  static const String _enabledKey = 'daily_notification_enabled';
  static const String _hourKey = 'daily_notification_hour';
  static const String _minuteKey = 'daily_notification_minute';

  // 알림 초기화
  static Future<void> initialize() async {
    tz.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(
      tz.getLocation(timezoneInfo.identifier),
    );

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _plugin.initialize(initializationSettings);

    final enabled = await isEnabled();

    if (enabled) {
      await requestPermission();
      await scheduleDailyReminder();
    }
  }

  // 알림 활성화 여부
  static Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? true;
  }

  // 알림 시간 가져오기
  static Future<TimeOfDay> getNotificationTime() async {
    final prefs = await SharedPreferences.getInstance();

    return TimeOfDay(
      hour: prefs.getInt(_hourKey) ?? 18,
      minute: prefs.getInt(_minuteKey) ?? 0,
    );
  }

  // 알림 ON/OFF 설정
  static Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_enabledKey, enabled);

    if (enabled) {
      await requestPermission();
      await scheduleDailyReminder();
    } else {
      await cancelNotification();
    }
  }

  // 알림 시간 설정
  static Future<void> setNotificationTime(
    int hour,
    int minute,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_hourKey, hour);
    await prefs.setInt(_minuteKey, minute);

    if (await isEnabled()) {
      await scheduleDailyReminder();
    }
  }

  // 알림 권한 요청
  static Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  // 매일 설정한 시간에 알림 예약
  static Future<void> scheduleDailyReminder() async {
    if (!await isEnabled()) return;

    final notificationTime = await getNotificationTime();
    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      notificationTime.hour,
      notificationTime.minute,
    );

    if (!scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(
        const Duration(days: 1),
      );
    }

    await _plugin.zonedSchedule(
      _dailyNotificationId,
      _title,
      _body,
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder_channel',
          '매일 문장 알림',
          channelDescription: '매일 설정한 시간에 문장 작성을 알려줍니다.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // 예약된 알림 취소
  static Future<void> cancelNotification() async {
    await _plugin.cancel(_dailyNotificationId);
  }
}
