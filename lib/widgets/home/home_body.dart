import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class HomeBody extends StatelessWidget {
  const HomeBody({super.key});

  static const String _greetingName = '세영님';
  static const String _quote =
      '“어떤 문장은 우리가 아직 가보지 못한 계절의 냄새를 미리 데려다 놓는다. 페이지의 모서리를 접어두는 일은, 그 계절을 잊지 않겠다는 조용한 약속이다.”';
  static const String _author = '윤서연';
  static const String _bookTitle = '아침의 문장들';
  static const String _page = 'p.84';

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double cardWidth = screenWidth - 48;
    final double cardHeight = cardWidth * (590 / 342);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(height: 12),
          ),

          // 오늘의 독서 기록
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                const Text(
                  'mitzul',
                  style: TextStyle(
                    fontFamily: 'Pretendard',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  '• 오늘의 독서 기록',
                  style: TextStyle(
                    fontFamily: 'Pretendard',
                    fontSize: 12,
                    color: AppColors.subText,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // 인사말
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              '안녕하세요, $_greetingName',
              style: const TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),

          const SizedBox(height: 6),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              '오늘도 마음에 남는 한 줄을 만나보세요',
              style: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 13,
                color: AppColors.subText,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // 클립보드
          SizedBox(
            width: screenWidth,
            height: cardHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/home_clipboard.png',
                    fit: BoxFit.fill,
                  ),
                ),

                // 문장
                Positioned(
                  left: cardWidth * 0.10 + 24,
                  right: cardWidth * 0.10 + 24,
                  top: cardHeight * 0.25,
                  height: cardHeight * 0.40,
                  child: Center(
                    child: Text(
                      _quote,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: 19,
                        height: 1.8,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ),

                // 작가 및 책 제목
                Positioned(
                  left: cardWidth * 0.10 + 24,
                  right: cardWidth * 0.10 + 24,
                  top: cardHeight * 0.795,
                  child: Text(
                    '$_author · 「$_bookTitle」',
                    style: const TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 13,
                      color: AppColors.text,
                    ),
                  ),
                ),

                // 페이지
                Positioned(
                  left: cardWidth * 0.10 + 24,
                  right: cardWidth * 0.10 + 24,
                  top: cardHeight * 0.83,
                  child: Text(
                    _page,
                    style: const TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 11,
                      color: AppColors.subText,
                    ),
                  ),
                ),
              ],
            ),
          ),


          // 문장 스캔 버튼
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.edit_rounded,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      '책 속 문장 밑줄 긋기',
                      style: TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Center(
              child: Text(
                '사진을 찍어 바로 텍스트로 보관하세요',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 12,
                  color: AppColors.subText,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}