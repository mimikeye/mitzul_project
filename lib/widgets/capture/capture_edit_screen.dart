
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/app_colors.dart';
import '../../services/quote_service.dart';

class CaptureEditScreen extends StatefulWidget {
  const CaptureEditScreen({
    super.key,
    required this.recognizedText,
  });

  final String recognizedText;

  @override
  State<CaptureEditScreen> createState() => _CaptureEditScreenState();
}

class _CaptureEditScreenState extends State<CaptureEditScreen> {
  final _formKey = GlobalKey<FormState>();

  final _quoteController = TextEditingController();
  final _bookTitleController = TextEditingController();
  final _authorController = TextEditingController();
  final _pageController = TextEditingController();

  final QuoteService _quoteService = QuoteService();

  final List<String> _categories = [
    '소설',
    '에세이',
    '인문',
    '시',
  ];

  String _selectedCategory = '소설';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _quoteController.text = widget.recognizedText;
  }

  @override
  void dispose() {
    _quoteController.dispose();
    _bookTitleController.dispose();
    _authorController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // 문장 저장
  Future<void> _saveQuote() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final pageText = _pageController.text.trim();

      await _quoteService.addQuote(
        quote: _quoteController.text.trim(),
        bookTitle: _bookTitleController.text.trim(),
        author: _authorController.text.trim(),
        category: _selectedCategory,
        page: pageText.isEmpty ? null : int.tryParse(pageText),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('문장이 저장되었습니다.'),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('문장 저장에 실패했습니다: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // 입력 필드 공통 디자인
  InputDecoration _fieldDecoration({
    required String hintText,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        color: AppColors.subText,
        fontFamily: 'Pretendard',
        fontSize: 15,
      ),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(
          color: AppColors.green,
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(
          color: AppColors.green,
        ),
      ),
    );
  }

  // 항목 제목
  Widget _sectionLabel(
    String text, {
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 5,
        bottom: 9,
      ),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(
              color: AppColors.text,
              fontFamily: 'Pretendard',
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (required)
            const Text(
              ' *',
              style: TextStyle(
                color: AppColors.text,
                fontFamily: 'Pretendard',
                fontSize: 14,
              ),
            ),
        ],
      ),
    );
  }

  // 인식된 문장 수정 영역
  Widget _buildQuoteEditor() {
    return SizedBox(
      height: 260,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Image.asset(
            'assets/images/update_clip.png',
            width: double.infinity,
            height: 260,
            fit: BoxFit.fill,
          ),
          Positioned(
            left: 28,
            right: 28,
            top: 68,
            bottom: 22,
            child: TextFormField(
              controller: _quoteController,
              expands: true,
              minLines: null,
              maxLines: null,
              textAlignVertical: TextAlignVertical.top,
              style: const TextStyle(
                color: AppColors.text,
                fontFamily: 'Pretendard',
                fontSize: 16,
                height: 1.65,
              ),
              decoration: const InputDecoration(
                hintText: '인식된 문장을 확인하고 수정해 주세요.',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '문장을 입력해 주세요.';
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  // 카테고리 선택
  Widget _buildCategorySelector() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: _categories.map((category) {
        final isSelected = _selectedCategory == category;

        return ChoiceChip(
          label: Text(category),
          selected: isSelected,
          onSelected: (_) {
            setState(() {
              _selectedCategory = category;
            });
          },
          showCheckmark: false,
          backgroundColor: Colors.white,
          selectedColor: AppColors.green,
          labelStyle: TextStyle(
            color: isSelected
                ? Colors.white
                : AppColors.text,
            fontFamily: 'Pretendard',
            fontSize: 14,
            fontWeight: isSelected
                ? FontWeight.w600
                : FontWeight.w400,
          ),
          shape: const StadiumBorder(),
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 7,
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,

      // 상단 앱바
      appBar: AppBar(
        backgroundColor: AppColors.ivory,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.text,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          '문장 기록',
          style: TextStyle(
            color: AppColors.text,
            fontFamily: 'Pretendard',
            fontSize: 19,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              24,
              14,
              24,
              28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 안내 문구
                const Center(
                  child: Text(
                    '수집한 문장을 확인하고 보관해 보세요',
                    style: TextStyle(
                      color: AppColors.subText,
                      fontFamily: 'Pretendard',
                      fontSize: 13,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // 문장 수정 영역
                _buildQuoteEditor(),

                const SizedBox(height: 25),

                // 카테고리
                _sectionLabel('카테고리 선택'),
                _buildCategorySelector(),

                const SizedBox(height: 25),

                // 책 제목
                _sectionLabel(
                  '책 제목',
                  required: true,
                ),

                TextFormField(
                  controller: _bookTitleController,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontFamily: 'Pretendard',
                    fontSize: 15,
                  ),
                  decoration: _fieldDecoration(
                    hintText: '책 제목을 입력해 주세요.',
                    prefixIcon: const Icon(
                      Icons.menu_book_outlined,
                      color: AppColors.subText,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return '책 제목을 입력해 주세요.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // 작가 및 페이지
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 작가
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionLabel('작가'),
                          TextFormField(
                            controller: _authorController,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontFamily: 'Pretendard',
                              fontSize: 15,
                            ),
                            decoration: _fieldDecoration(
                              hintText: '작가 이름',
                              prefixIcon: const Icon(
                                Icons.edit_note,
                                color: AppColors.subText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // 페이지
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionLabel('페이지'),
                          TextFormField(
                            controller: _pageController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: const TextStyle(
                              color: AppColors.text,
                              fontFamily: 'Pretendard',
                              fontSize: 15,
                            ),
                            decoration: _fieldDecoration(
                              hintText: '페이지',
                              prefixIcon: const Icon(
                                Icons.bookmark_border,
                                color: AppColors.subText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 26),

                // 문장 저장 버튼
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveQuote,
                    icon: const Icon(
                      Icons.bookmark_add,
                      color: Colors.white,
                    ),
                    label: Text(
                      _isSaving ? '저장 중...' : '문장 저장하기',
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'Pretendard',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      disabledBackgroundColor: AppColors.border,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
