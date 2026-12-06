
import 'package:shared_preferences/shared_preferences.dart';

class NotificationHistoryService {
  static const String _storageKey = 'notification_history';

  // 오늘 날짜를 YYYY-MM-DD 형식으로 반환
  static String _todayDate() {
    final now = DateTime.now();

    final year = now.year.toString();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // 알림 내역 불러오기
  static Future<List<String>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getStringList(_storageKey) ?? [];
  }

  // 오늘 알림 내역 저장
  static Future<void> saveTodayNotification() async {
    final now = DateTime.now();

    // 오후 6시 이전에는 저장하지 않음
    if (now.hour < 18) return;

    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_storageKey) ?? [];

    final today = _todayDate();

    // 이미 오늘 내역이 있다면 중복 저장하지 않음
    if (history.contains(today)) return;

    history.insert(0, today);

    await prefs.setStringList(_storageKey, history);
  }
}
