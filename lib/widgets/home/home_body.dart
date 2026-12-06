
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../services/quote_service.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';

class HomeBody extends StatefulWidget {
  const HomeBody({super.key});

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  String _userName = '사용자';

  final QuoteService _quoteService = QuoteService();
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  StreamSubscription? _quotesSubscription;

  Map<String, dynamic>? _randomQuote;
  String? _randomQuoteId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _loadUserName();
    _listenToQuotes();
  }

  // 로그인한 사용자 이름 불러오기
  Future<void> _loadUserName() async {
    final user = _authService.currentUser;

    if (user == null) return;

    try {
      final userDoc = await _userService.getUser(user.uid);

      if (!mounted) return;

      if (userDoc.exists) {
        final name = userDoc.data()?['name']?.toString().trim();

        setState(() {
          _userName = (name != null && name.isNotEmpty)
              ? name
              : '사용자';
        });
      }
    } catch (e) {
      debugPrint('사용자 이름 불러오기 실패: $e');
    }
  }

  // 수집한 문장 불러오기
  void _listenToQuotes() {
    _quotesSubscription =
        _quoteService.getQuotesStream().listen((snapshot) {
      if (!mounted) return;

      setState(() {
        if (snapshot.docs.isEmpty) {
          _randomQuote = null;
          _randomQuoteId = null;
        } else {
          // 기존에 선택한 문장이 아직 존재하는지 확인
          final existingQuote = snapshot.docs.where(
            (doc) => doc.id == _randomQuoteId,
          );

          if (existingQuote.isNotEmpty) {
            _randomQuote = existingQuote.first.data();
          } else {
            // 처음 로드하거나 기존 문장이 삭제된 경우 랜덤 선택
            final random = Random();
            final selectedDoc = snapshot.docs[
              random.nextInt(snapshot.docs.length)
            ];

            _randomQuote = selectedDoc.data();
            _randomQuoteId = selectedDoc.id;
          }
        }

        _isLoading = false;
      });
    });
  }

  @override
  void dispose() {
    _quotesSubscription?.cancel();
    super.dispose();
  }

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
              '안녕하세요, $_userName님',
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
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : _randomQuote == null
                            ? const Text(
                                '아직 수집한 문장이 없어요.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Pretendard',
                                  fontSize: 15,
                                  color: AppColors.subText,
                                ),
                              )
                            : Text(
                                '“${_randomQuote!['quote'] ?? ''}”',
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
                    _randomQuote == null
                        ? ''
                        : '${_randomQuote!['author'] ?? ''} · 「${_randomQuote!['bookTitle'] ?? ''}」',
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
                    _randomQuote?['page'] == null
                        ? ''
                        : 'p.${_randomQuote!['page']}',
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
