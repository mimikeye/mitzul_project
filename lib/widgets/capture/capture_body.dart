import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../services/quote_service.dart';
import 'capture_edit_screen.dart';
import 'dart:io';
import 'package:flutter/services.dart';

class CaptureBody extends StatefulWidget {
  const CaptureBody({super.key});

  @override
  State<CaptureBody> createState() => _CaptureBodyState();
}

class _CaptureBodyState extends State<CaptureBody> {
  final ImagePicker _picker = ImagePicker();
  static const MethodChannel _iosOcrChannel =
    MethodChannel('mitzul/korean_ocr');
  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.korean,
  );
  final QuoteService _quoteService = QuoteService();

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

    Future<void> _pickAndRecognize(ImageSource source) async {
      try {
        final XFile? image = await _picker.pickImage(source: source);
        if (image == null) return;

        String recognizedText;

        if (Platform.isIOS) {
          // iOS: 네이티브 Google ML Kit 한국어 OCR
          recognizedText = await _iosOcrChannel.invokeMethod<String>(
                'recognizeKoreanText',
                {'imagePath': image.path},
              ) ??
              '';
        } else {
          // Android: 기존 Flutter Google ML Kit
          final inputImage = InputImage.fromFilePath(image.path);
          final result = await _textRecognizer.processImage(inputImage);
          recognizedText = result.text;
        }

        if (!mounted) return;

        if (recognizedText.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('인식된 문장이 없습니다.')),
          );
          return;
        }

        // OCR 결과를 문장 수정 화면으로 전달
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CaptureEditScreen(
              recognizedText: recognizedText,
            ),
          ),
        );

      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('사진 처리 중 오류가 발생했습니다: $e')),
        );
      }
    }

    Future<void> _showSaveDialog(String recognizedText) async {
    final quoteController = TextEditingController(text: recognizedText);
    final bookController = TextEditingController();
    final authorController = TextEditingController();

    String selectedCategory = '소설';

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.ivory,
              title: const Text(
                '문장 저장',
                style: TextStyle(fontFamily: 'Pretendard'),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: quoteController,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: '인식된 문장',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: bookController,
                      decoration: const InputDecoration(
                        labelText: '책 제목',
                      ),
                    ),
                    TextField(
                      controller: authorController,
                      decoration: const InputDecoration(
                        labelText: '작가',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: '카테고리',
                      ),
                      items: ['소설', '에세이', '인문', '시'].map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedCategory = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('취소'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('저장'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      if (quoteController.text.trim().isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('문장을 입력해 주세요.')),
          );
        }
      } else {
        try {
          await _quoteService.addQuote(
            quote: quoteController.text.trim(),
            bookTitle: bookController.text.trim(),
            author: authorController.text.trim(),
            category: selectedCategory,
          );

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('문장이 저장되었습니다.')),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('문장 저장에 실패했습니다: $e')),
            );
          }
        }
      }
    }

    quoteController.dispose();
    bookController.dispose();
    authorController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 배경 별 장식
        Positioned(
          right: 5,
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
                const SizedBox(height: 20),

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
                                _pickAndRecognize(ImageSource.camera);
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
                              _pickAndRecognize(ImageSource.gallery);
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