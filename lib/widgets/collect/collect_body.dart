
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'phrase_card.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/quote_service.dart';

class CollectBody extends StatefulWidget {
  const CollectBody({super.key});

  @override
  State<CollectBody> createState() => _CollectBodyState();
}

class _CollectBodyState extends State<CollectBody> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = '전체';

  final List<String> _categories = [
    '전체',
    '소설',
    '에세이',
    '인문',
    '시',
  ];

  final QuoteService _quoteService = QuoteService();

  List<Map<String, dynamic>> _quotes = [];

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _quotesSubscription;

  List<Map<String, dynamic>> get _filteredQuotes {
    final searchText = _searchController.text.toLowerCase();

    return _quotes.where((quote) {
      final matchesCategory = _selectedCategory == '전체' ||
          quote['category'] == _selectedCategory;

      final matchesSearch =
          quote['quote'].toString().toLowerCase().contains(searchText) ||
          quote['bookTitle'].toString().toLowerCase().contains(searchText) ||
          quote['author'].toString().toLowerCase().contains(searchText);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  // 문장 수정
  Future<void> _editQuote(Map<String, dynamic> quote) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => _EditQuoteDialog(quote: quote),
    );

    if (result == null || !mounted) return;

    await _quoteService.updateQuote(
      quoteId: quote['id'],
      data: {
        'quote': result['quote'],
        'bookTitle': result['bookTitle'],
        'author': result['author'],
        'category': result['category'],
      },
    );
  }

  // 문장 삭제
  Future<void> _deleteQuote(Map<String, dynamic> quote) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.ivory,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 32),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFFE9E2D7),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                size: 26,
                color: Color(0xFF94766B),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '이 문장을 삭제할까요?',
              style: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '삭제한 문장은 다시 복구할 수 없어요.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 13,
                color: AppColors.subText,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        '취소',
                        style: TextStyle(
                          fontFamily: 'Pretendard',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFF94766B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        '삭제하기',
                        style: TextStyle(
                          fontFamily: 'Pretendard',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      await _quoteService.deleteQuote(quote['id']);
    }
  }

  @override
  void initState() {
    super.initState();

    _quotesSubscription = _quoteService.getQuotesStream().listen((snapshot) {
      setState(() {
        _quotes = snapshot.docs.map((doc) {
          final data = doc.data();
          final createdAt = data['createdAt'];

          DateTime? date;

          if (createdAt is Timestamp) {
            date = createdAt.toDate();
          }

          return {
            'id': doc.id,
            'category': data['category'] ?? '',
            'quote': data['quote'] ?? '',
            'bookTitle': data['bookTitle'] ?? '',
            'author': data['author'] ?? '',
            'date': date == null
                ? ''
                : '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}',
            'isBookmarked': data['isBookmarked'] ?? false,
          };
        }).toList();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _quotesSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            Text(
              '나의 밑줄 기록',
              style: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 13,
                color: AppColors.subText,
              ),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Text(
                  '수집한 문장들',
                  style: TextStyle(
                    fontFamily: 'Pretendard',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),

                const SizedBox(width: 10),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_quotes.length}',
                    style: TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 12,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: '문장, 책 제목, 작가 검색',
                hintStyle: TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 13,
                  color: AppColors.subText,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: AppColors.subText,
                  size: 20,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close,
                          color: AppColors.subText,
                          size: 18,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.green),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = _selectedCategory == category;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.green
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.green
                              : AppColors.border,
                        ),
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          fontFamily: 'Pretendard',
                          fontSize: 12,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 28),

            ..._filteredQuotes.map((quote) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: PhraseCard(
                  category: quote['category'],
                  quote: quote['quote'],
                  bookTitle: quote['bookTitle'],
                  author: quote['author'],
                  date: quote['date'],
                  isBookmarked: quote['isBookmarked'],
                  onBookmarkTap: () async {
                    await _quoteService.toggleBookmark(
                      quoteId: quote['id'],
                      isBookmarked: quote['isBookmarked'],
                    );
                  },
                  onEditTap: () {
                    _editQuote(quote);
                  },
                  onDeleteTap: () {
                    _deleteQuote(quote);
                  },
                ),
              );
            }),

            if (_filteredQuotes.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    '검색 결과가 없습니다.',
                    style: TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 14,
                      color: AppColors.subText,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _EditQuoteDialog extends StatefulWidget {
  final Map<String, dynamic> quote;

  const _EditQuoteDialog({
    required this.quote,
  });

  @override
  State<_EditQuoteDialog> createState() => _EditQuoteDialogState();
}

class _EditQuoteDialogState extends State<_EditQuoteDialog> {
  late final TextEditingController quoteController;
  late final TextEditingController bookController;
  late final TextEditingController authorController;
  late final TextEditingController categoryController;

  @override
  void initState() {
    super.initState();

    quoteController =
        TextEditingController(text: widget.quote['quote']);
    bookController =
        TextEditingController(text: widget.quote['bookTitle']);
    authorController =
        TextEditingController(text: widget.quote['author']);
    categoryController =
        TextEditingController(text: widget.quote['category']);
  }

  @override
  void dispose() {
    quoteController.dispose();
    bookController.dispose();
    authorController.dispose();
    categoryController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.ivory,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),

      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '문장 수정',
            style: TextStyle(
              fontFamily: 'Pretendard',
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '기록한 문장을 원하는 내용으로 수정해 보세요.',
            style: TextStyle(
              fontFamily: 'Pretendard',
              fontSize: 12,
              fontWeight: FontWeight.normal,
              color: AppColors.subText,
            ),
          ),
        ],
      ),

      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEditField(
              label: '문장',
              controller: quoteController,
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            _buildEditField(
              label: '책 제목',
              controller: bookController,
            ),
            const SizedBox(height: 16),
            _buildEditField(
              label: '작가',
              controller: authorController,
            ),
            const SizedBox(height: 16),
            _buildEditField(
              label: '카테고리',
              controller: categoryController,
            ),
          ],
        ),
      ),

      actions: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 46,
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    '취소',
                    style: TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 46,
                child: TextButton(
                  onPressed: () {
                    FocusScope.of(context).unfocus();

                    Navigator.pop(context, {
                      'quote': quoteController.text,
                      'bookTitle': bookController.text,
                      'author': authorController.text,
                      'category': categoryController.text,
                    });
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    '수정 완료',
                    style: TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 수정 입력 필드 공통 UI
  Widget _buildEditField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Pretendard',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(
            fontFamily: 'Pretendard',
            fontSize: 13,
            height: 1.6,
            color: AppColors.text,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.green,
                width: 1.3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
