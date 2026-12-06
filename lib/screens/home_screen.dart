import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../services/auth_service.dart';
import '../widgets/common/app_header.dart';
import '../widgets/common/bottom_navigation.dart';
import '../widgets/home/home_body.dart';
import '../widgets/collect/collect_body.dart';
import '../widgets/my/my_body.dart';
import '../widgets/capture/capture_body.dart';
import 'login_screen.dart';
import 'notification_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<String> _titles = [
    '오늘의 밑줄',
    '문장 수집',
    '문장함',
    '마이',
  ];

  Future<void> _logout(BuildContext context) async {
    await AuthService().signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return const HomeBody();
      case 1:
        return const CaptureBody();
      case 2:
        return const CollectBody();
      case 3:
        return MyBody(onLogout: () => _logout(context),);
      default:
        return const HomeBody();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: _titles[_currentIndex],
              onNotificationTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationScreen(),
                  ),
                );
              },
            ),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}