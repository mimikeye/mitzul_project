import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class BottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<String> _activeIcons = [
    'assets/images/homeactive.png',
    'assets/images/collectactive.png',
    'assets/images/phraseactive.png',
    'assets/images/myactive.png',
  ];

  static const List<String> _inactiveIcons = [
    'assets/images/homeoff.png',
    'assets/images/collectoff.png',
    'assets/images/phraseoff.png',
    'assets/images/myoff.png',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: AppColors.ivory,
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          )
        ]
      ),
      child: Row(
        children: List.generate(4, (index) {
          final bool isSelected = currentIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(index),
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    isSelected
                        ? _activeIcons[index]
                        : _inactiveIcons[index],
                    width: index == 1 ? 64 : 50,
                    height: 50,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
