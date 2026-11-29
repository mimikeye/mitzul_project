
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class MyBody extends StatelessWidget {
  final VoidCallback onLogout;

  const MyBody({
    super.key,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Stack(
          children: [
            // 초록 별 장식
            Positioned(
              right: -10,
              top: 330,
              child: Opacity(
                opacity: 0.5,
                child: Image.asset(
                  'assets/images/star_green.png',
                  width: 180,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            // 화면 콘텐츠 전체 위로 이동
            Transform.translate(
              offset: const Offset(0, -10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),

                  // 프로필 카드
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 34,
                              backgroundColor: Color(0xFFD9D9D9),
                            ),

                            const SizedBox(width: 20),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '세영',
                                    style: TextStyle(
                                      fontFamily: 'Pretendard',
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.text,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    'test@test.com',
                                    style: TextStyle(
                                      fontFamily: 'Pretendard',
                                      fontSize: 12,
                                      color: AppColors.subText,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            IconButton(
                              onPressed: () {},
                              icon: Icon(
                                Icons.edit,
                                size: 20,
                                color: AppColors.green,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          '테스트 텍스트',
                          style: TextStyle(
                            fontFamily: 'Pretendard',
                            fontSize: 13,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 통계 카드
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.format_quote,
                          count: '42',
                          label: '수집한 문장',
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.menu_book_outlined,
                          count: '7',
                          label: '읽은 책',
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.bookmark_border,
                          count: '12',
                          label: '저장한 문장',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // 기본 메뉴 구분선
                  Container(
                    height: 1,
                    color: AppColors.border,
                  ),

                  const SizedBox(height: 8),

                  _buildMenuItem(
                    '내 밑줄 관리',
                    onTap: () {},
                  ),

                  _buildMenuItem(
                    '문장 스캔 설정',
                    onTap: () {},
                  ),

                  _buildMenuItem(
                    '백업 및 내보내기',
                    onTap: () {},
                  ),

                  const SizedBox(height: 48),

                  // 기타 메뉴
                  _buildMenuItem(
                    '알림 설정',
                    onTap: () {},
                  ),

                  _buildMenuItem(
                    '고객지원 및 버전 정보',
                    onTap: () {},
                  ),

                  const SizedBox(height: 80),

                  // 로그아웃
                  Center(
                    child: TextButton(
                      onPressed: onLogout,
                      child: Text(
                        '로그아웃',
                        style: TextStyle(
                          fontFamily: 'Pretendard',
                          fontSize: 12,
                          color: AppColors.subText,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 통계 카드
  Widget _buildStatCard({
    required IconData icon,
    required String count,
    required String label,
  }) {
    return Container(
      height: 115,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.green.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 18,
              color: AppColors.text,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            count,
            style: const TextStyle(
              fontFamily: 'Pretendard',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            label,
            style: TextStyle(
              fontFamily: 'Pretendard',
              fontSize: 10,
              color: AppColors.subText,
            ),
          ),
        ],
      ),
    );
  }

  // 메뉴 항목
  Widget _buildMenuItem(
    String title, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 14,
                  color: AppColors.text,
                ),
              ),

              const Spacer(),

              Icon(
                Icons.chevron_right,
                size: 22,
                color: AppColors.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
