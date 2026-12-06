import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../services/notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _isEnabled = true;
  TimeOfDay _notificationTime = const TimeOfDay(
    hour: 18,
    minute: 0,
  );

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // 저장된 설정 불러오기
  Future<void> _loadSettings() async {
    final enabled = await NotificationService.isEnabled();
    final time = await NotificationService.getNotificationTime();

    if (!mounted) return;

    setState(() {
      _isEnabled = enabled;
      _notificationTime = time;
      _isLoading = false;
    });
  }

  // 알림 ON/OFF 변경
  Future<void> _changeEnabled(bool value) async {
    await NotificationService.setEnabled(value);

    if (!mounted) return;

    setState(() {
      _isEnabled = value;
    });
  }

  // 알림 시간 변경
  Future<void> _selectTime() async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: _notificationTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.green,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.text,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedTime == null) return;

    await NotificationService.setNotificationTime(
      selectedTime.hour,
      selectedTime.minute,
    );

    if (!mounted) return;

    setState(() {
      _notificationTime = selectedTime;
    });
  }

  String _formatTime(TimeOfDay time) {
    final period = time.period == DayPeriod.am ? '오전' : '오후';
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');

    return '$period $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        backgroundColor: AppColors.ivory,
        elevation: 0,
        title: const Text(
          '알림 설정',
          style: TextStyle(
            fontFamily: 'Pretendard',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.text,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 16,
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.notifications_none,
                          color: AppColors.text,
                          size: 26,
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text(
                            '알림 받기',
                            style: TextStyle(
                              fontFamily: 'Pretendard',
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        Switch(
                          value: _isEnabled,
                          activeThumbColor: AppColors.green,
                          onChanged: _changeEnabled,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: _isEnabled ? _selectTime : null,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            color: AppColors.text,
                            size: 25,
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Text(
                              '알림 시간',
                              style: TextStyle(
                                fontFamily: 'Pretendard',
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                          Text(
                            _formatTime(_notificationTime),
                            style: TextStyle(
                              fontFamily: 'Pretendard',
                              fontSize: 14,
                              color: _isEnabled
                                  ? AppColors.text
                                  : AppColors.disabled,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.chevron_right,
                            color: _isEnabled
                                ? AppColors.text
                                : AppColors.disabled,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '설정한 시간에 매일 문장 작성 알림을 보내드려요.',
                      style: TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: 12,
                        color: AppColors.subText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
