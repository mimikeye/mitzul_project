import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class CaptureBody extends StatelessWidget {
  const CaptureBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 배경 별 장식
        Positioned(
          right: -10,
          bottom: 0,
          child: Opacity(
            opacity: 0.35,
            child: Image.asset(
              'assets/images/star_green.png',
              width: 140,
            ),
          ),
        ),

        // 메인 콘텐츠
        SingleChildScrollView(
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                const SizedBox(height: 42),

                // 제목
                Text(
                  '마음에 드는 문장에\n밑줄을 그어 보세요',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Pretendard',
                    fontSize: 24,
                    height: 1.7,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),

                const SizedBox(height: 17),

                // 설명
                Text(
                  '책을 촬영하면\n문장을 텍스트로 담아드려요',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Pretendard',
                    fontSize: 16,
                    height: 1.8,
                    color: AppColors.subText,
                  ),
                ),

                const SizedBox(height: 5),

                // 클립보드 및 펜
                SizedBox(
                  width: double.infinity,
                  height: 700,
                  child: Stack(
                    children: [
                      // 클립보드 이미지
                      Align(
                        alignment: Alignment.topCenter,
                        child: Transform.translate(
                          offset: const Offset(0, 0),
                          child: Image.asset(
                            'assets/images/capture_clip.png',
                            width: 320,
                            height: 390,
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),

                      // 펜 이미지
                      Positioned(
                        left: 81,
                        top: 10,
                        child: Image.asset(
                          'assets/images/capture_pen.png',
                          width: 290,
                        ),
                      ),

                      // 카메라 스캔 버튼
                      Positioned(
                        top: 210,
                        left: 0,
                        right: 0,
                        height: 50,
                        child: Center(
                          child: SizedBox(
                            width: 230,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () {
                                // 다음 단계에서 카메라 기능 연결
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.green,
                                foregroundColor: Colors.white,
                                elevation: 3,
                                shape: const StadiumBorder(),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/images/scan_detail_icon.png',
                                    width: 20,
                                    height: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    '카메라로 스캔하기',
                                    style: TextStyle(
                                      fontFamily: 'Pretendard',
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // 앨범에서 사진 가져오기
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 280,
                        child: Center(
                          child: TextButton(
                            onPressed: () {
                              // 다음 단계에서 앨범 기능 연결
                            },
                            child: Text(
                              '앨범에서 사진 가져오기',
                              style: TextStyle(
                                fontFamily: 'Pretendard',
                                fontSize: 14,
                                color: AppColors.subText,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.subText
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ],
    );
  }
}