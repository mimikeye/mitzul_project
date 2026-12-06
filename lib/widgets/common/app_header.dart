
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class AppHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onNotificationTap;

  const AppHeader({
    super.key,
    required this.title,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.ivory,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      height: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Pretendard',
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          GestureDetector(
            onTap: onNotificationTap,
            child: const Icon(
              Icons.notifications_none,
              size: 28,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
