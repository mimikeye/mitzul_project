
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'phrase_card.dart';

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

  final List<Map<String, dynamic>> _quotes = [
    {
      'category': '소설',
      'quote': '사람은 누구나 자신만의 이야기를 가지고 살아간다.',
      'bookTitle': '어떤 책의 제목',
      'author': '작가 이름',
      'date': '2026.11.30',
      'isBookmarked': false,
    },
    {
      'category': '인문',
      'quote': '우리는 생각하는 만큼 살아가는 것이 아니라, 살아가는 만큼 생각한다.',
      'bookTitle': '어떤 책의 제목',
      'author': '작가 이름',
      'date': '2026.11.29',
      'isBookmarked': true,
    },
    {
      'category': '에세이',
      'quote': '평범한 하루 속에서도 발견할 수 있는 작은 순간들이 삶을 채워준다.',
      'bookTitle': '어떤 책의 제목',
      'author': '작가 이름',
      'date': '2026.11.28',
      'isBookmarked': false,
    },
    {
      'category': '소설',
      'quote': '지나간 시간은 돌아오지 않지만, 그 시간의 의미는 언제든 다시 발견할 수 있다.',
      'bookTitle': '어떤 책의 제목',
      'author': '작가 이름',
      'date': '2026.11.27',
      'isBookmarked': false,
    },
  ];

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
    final quoteController = TextEditingController(text: quote['quote']);
    final bookController = TextEditingController(text: quote['bookTitle']);
    final authorController = TextEditingController(text: quote['author']);
    final categoryController = TextEditingController(text: quote['category']);

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.ivory,
          title: const Text(
            '문장 수정',
            style: TextStyle(fontFamily: 'Pretendard'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: quoteController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: '문장',
                  ),
                ),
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
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                    labelText: '카테고리',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, {
                  'quote': quoteController.text,
                  'bookTitle': bookController.text,
                  'author': authorController.text,
                  'category': categoryController.text,
                });
              },
              child: const Text('완료'),
            ),
          ],
        );
      },
    );

    quoteController.dispose();
    bookController.dispose();
    authorController.dispose();
    categoryController.dispose();

    if (result != null) {
      setState(() {
        quote['quote'] = result['quote'];
        quote['bookTitle'] = result['bookTitle'];
        quote['author'] = result['author'];
        quote['category'] = result['category'];
      });
    }
  }

  // 문장 삭제
  Future<void> _deleteQuote(Map<String, dynamic> quote) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.ivory,
        title: const Text(
          '문장 삭제',
          style: TextStyle(fontFamily: 'Pretendard'),
        ),
        content: const Text(
          '이 문장을 삭제하시겠어요?',
          style: TextStyle(fontFamily: 'Pretendard'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _quotes.remove(quote);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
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
                separatorBuilder: (_, __) =>
                    const SizedBox(width: 8),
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
                  onBookmarkTap: () {
                    setState(() {
                      quote['isBookmarked'] = !quote['isBookmarked'];
                    });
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
