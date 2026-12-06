
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/app_colors.dart';
import '../../services/quote_service.dart';
import '../../services/user_service.dart';
import '../../screens/notification_settings_screen.dart';
import '../../screens/support_screen.dart';

class MyBody extends StatefulWidget {
  final VoidCallback onLogout;

  const MyBody({
    super.key,
    required this.onLogout,
  });

  @override
  State<MyBody> createState() => _MyBodyState();
}

class _MyBodyState extends State<MyBody> {
  final QuoteService quoteService = QuoteService();
  final UserService userService = UserService();
  final ImagePicker _picker = ImagePicker();

  String _userName = '사용자';
  String _email = '';
  String _bio = '';
  String? _profileImageUrl;

  bool _isLoading = true;
  bool _isUploadingProfileImage = false;

  Timer? _bioSaveTimer;

  // 소개 문구 저장 요청을 순서대로 처리하기 위한 Future
  Future<void> _bioSaveQueue = Future<void>.value();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // 사용자 프로필 불러오기
  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final userDoc = await userService.getUser(user.uid);
      final userData = userDoc.data();

      if (!mounted) return;

      setState(() {
        _userName = userData?['name'] ?? '사용자';
        _email = user.email ?? userData?['email'] ?? '';
        _bio = userData?['bio'] ?? '';
        _profileImageUrl = userData?['profileImageUrl'];
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('[프로필] 불러오기 실패: $e');

      if (!mounted) return;

      setState(() {
        _email = user.email ?? '';
        _isLoading = false;
      });
    }
  }

  // 갤러리에서 프로필 사진 선택 및 업로드
  Future<void> _pickProfileImage() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || _isUploadingProfileImage) return;

    try {
      debugPrint('[프로필] 갤러리 실행');

      final XFile? pickedImage = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      // 사진 선택을 취소한 경우
      if (pickedImage == null) {
        debugPrint('[프로필] 사진 선택 취소');
        return;
      }

      debugPrint('[프로필] 사진 선택 완료: ${pickedImage.path}');

      if (!mounted) return;

      setState(() {
        _isUploadingProfileImage = true;
      });

      final oldImageUrl = _profileImageUrl;

      // Firebase Storage 저장 경로
      final fileName =
          'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final storagePath =
          'users/${user.uid}/profile/$fileName';

      final storageRef =
          FirebaseStorage.instance.ref().child(storagePath);

      // 이미지 업로드
      debugPrint('[프로필] Storage 업로드 시작');

      final UploadTask uploadTask = storageRef.putFile(
        File(pickedImage.path),
        SettableMetadata(
          contentType: 'image/jpeg',
        ),
      );

      // 업로드 진행 상황 확인
      final progressSubscription = uploadTask.snapshotEvents.listen(
        (snapshot) {
          final total = snapshot.totalBytes;
          final transferred = snapshot.bytesTransferred;

          if (total > 0) {
            final percent = (transferred / total * 100).toStringAsFixed(1);
            debugPrint('[프로필] 업로드 진행률: $percent%');
          }
        },
        onError: (error) {
          debugPrint('[프로필] 업로드 스트림 오류: $error');
        },
      );

      TaskSnapshot uploadSnapshot;

      try {
        uploadSnapshot = await uploadTask.timeout(
          const Duration(seconds: 60),
          onTimeout: () async {
            debugPrint('[프로필] Storage 업로드 시간 초과');
            await uploadTask.cancel();
            throw TimeoutException('이미지 업로드 시간이 초과되었습니다.');
          },
        );
      } finally {
        await progressSubscription.cancel();
      }

      debugPrint('[프로필] Storage 업로드 완료');

      // 업로드된 이미지 URL 가져오기
      debugPrint('[프로필] 다운로드 URL 요청');

      final downloadUrl = await uploadSnapshot.ref
          .getDownloadURL()
          .timeout(const Duration(seconds: 20));

      debugPrint('[프로필] 다운로드 URL 가져오기 완료');

      try {
        // Firestore에 이미지 URL 저장
        debugPrint('[프로필] Firestore 저장 시작');

        await userService.updateProfileImageUrl(
          uid: user.uid,
          imageUrl: downloadUrl,
        ).timeout(const Duration(seconds: 20));

        debugPrint('[프로필] Firestore 저장 완료');
      } catch (e) {
        // Firestore 저장 실패 시 새로 업로드한 이미지 삭제
        debugPrint('[프로필] Firestore 저장 실패: $e');

        try {
          await storageRef.delete().timeout(
            const Duration(seconds: 10),
          );
        } catch (deleteError) {
          debugPrint('[프로필] 새 이미지 정리 실패: $deleteError');
        }

        rethrow;
      }

      if (!mounted) return;

      // 새 프로필 사진을 화면에 즉시 반영
      setState(() {
        _profileImageUrl = downloadUrl;
        _isUploadingProfileImage = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('프로필 사진이 변경되었습니다.'),
        ),
      );

      // 새 사진 저장이 완료된 후 기존 사진 삭제
      // 기존 사진 삭제가 오래 걸려도 새 사진 적용에는 영향을 주지 않음
      if (oldImageUrl != null && oldImageUrl.isNotEmpty) {
        try {
          debugPrint('[프로필] 기존 사진 삭제 시작');

          await FirebaseStorage.instance
              .refFromURL(oldImageUrl)
              .delete()
              .timeout(const Duration(seconds: 5));

          debugPrint('[프로필] 기존 사진 삭제 완료');
        } catch (e) {
          debugPrint('[프로필] 기존 사진 삭제 실패 또는 시간 초과: $e');
        }
      }
    } on TimeoutException catch (e) {
      debugPrint('[프로필] 작업 시간 초과: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('작업 시간이 초과되었습니다. 네트워크와 Firebase 설정을 확인해 주세요.'),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('[프로필] 사진 변경 실패: $e');
      debugPrint('[프로필] 오류 상세: $stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('프로필 사진 변경에 실패했습니다.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingProfileImage = false;
        });
      }
    }
  }

  // 프로필 사진 위젯
  Widget _buildProfileImage() {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 프로필 사진
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFD9D9D9),
            ),
            child: ClipOval(
              child: _profileImageUrl != null &&
                      _profileImageUrl!.isNotEmpty
                  ? Image.network(
                      _profileImageUrl!,
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.person,
                          size: 34,
                          color: Colors.white,
                        );
                      },
                    )
                  : const Icon(
                      Icons.person,
                      size: 34,
                      color: Colors.white,
                    ),
            ),
          ),

          // 오른쪽 아래 수정 배지
          Positioned(
            right: -2,
            bottom: -2,
            child: GestureDetector(
              onTap: _isUploadingProfileImage
                  ? null
                  : _pickProfileImage,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: _isUploadingProfileImage
                    ? const Padding(
                        padding: EdgeInsets.all(6),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.green,
                        ),
                      )
                    : const Icon(
                        Icons.edit,
                        size: 14,
                        color: AppColors.green,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 소개 문구 수정 다이얼로그
  Future<void> _editBio() async {
    final controller = TextEditingController(text: _bio);
    final originalBio = _bio;

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            '소개 문구 수정',
            style: TextStyle(
              fontFamily: 'Pretendard',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          content: TextField(
            controller: controller,
            maxLength: 100,
            maxLines: 3,
            autofocus: true,
            decoration: InputDecoration(
              hintText: '나를 소개하는 문구를 입력해 주세요.',
              hintStyle: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 13,
                color: AppColors.subText,
              ),
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            style: const TextStyle(
              fontFamily: 'Pretendard',
              fontSize: 14,
              color: AppColors.text,
            ),
            onChanged: (value) {
              // 기존 예약 저장 취소
              _bioSaveTimer?.cancel();

              // 화면에 즉시 반영
              if (mounted) {
                setState(() {
                  _bio = value.trim();
                });
              }

              // 입력을 멈추면 자동 저장
              _bioSaveTimer = Timer(
                const Duration(milliseconds: 700),
                () {
                  _saveBio(value);
                },
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(
                '취소',
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  color: AppColors.subText,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                '저장',
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  color: AppColors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    // 예약된 자동 저장 취소
    _bioSaveTimer?.cancel();

    if (shouldSave == true) {
      // 저장 버튼을 누르면 최종 입력 내용 저장
      await _saveBio(controller.text);
    } else {
      // 취소하면 기존 소개 문구로 복원
      if (mounted) {
        setState(() {
          _bio = originalBio;
        });
      }

      // 이미 진행 중인 저장 요청 이후 기존 내용 저장
      await _saveBio(originalBio);
    }

    controller.dispose();
  }

  // 소개 문구 Firestore 저장
  Future<void> _saveBio(String value) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Future<void>.value();
    }

    final trimmedValue = value.trim();

    // 이전 저장 작업이 끝난 뒤 다음 저장 실행
    _bioSaveQueue = _bioSaveQueue.then((_) async {
      try {
        await userService.updateBio(
          uid: user.uid,
          bio: trimmedValue,
        );

        if (!mounted) return;

        setState(() {
          _bio = trimmedValue;
        });
      } catch (e) {
        debugPrint('소개 문구 저장 실패: $e');

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('소개 문구 저장에 실패했습니다.'),
          ),
        );
      }
    });

    return _bioSaveQueue;
  }

  @override
  void dispose() {
    _bioSaveTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Stack(
          children: [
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
                            _buildProfileImage(),

                            const SizedBox(width: 20),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _isLoading
                                        ? '불러오는 중...'
                                        : _userName,
                                    style: const TextStyle(
                                      fontFamily: 'Pretendard',
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.text,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    _email,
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
                              onPressed: _editBio,
                              icon: Icon(
                                Icons.edit,
                                size: 20,
                                color: AppColors.green,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Text(
                          _bio.isEmpty
                              ? '소개 문구를 입력해 주세요.'
                              : _bio,
                          style: TextStyle(
                            fontFamily: 'Pretendard',
                            fontSize: 13,
                            color: _bio.isEmpty
                                ? AppColors.subText
                                : AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 통계 카드
                  StreamBuilder(
                    stream: quoteService.getQuotesStream(),
                    builder: (context, snapshot) {
                      int quoteCount = 0;
                      int bookCount = 0;
                      int bookmarkedCount = 0;

                      if (snapshot.hasData) {
                        final quotes = snapshot.data!.docs;

                        // 수집한 문장 개수
                        quoteCount = quotes.length;

                        // 중복을 제외한 책 제목 개수
                        final uniqueBooks = quotes
                            .map((doc) {
                              return (doc.data()['bookTitle'] ?? '')
                                  .toString()
                                  .trim();
                            })
                            .where((title) => title.isNotEmpty)
                            .toSet();

                        bookCount = uniqueBooks.length;

                        // 북마크한 문장 개수
                        bookmarkedCount = quotes.where((doc) {
                          return doc.data()['isBookmarked'] == true;
                        }).length;
                      }

                      return Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.format_quote,
                              count: quoteCount.toString(),
                              label: '수집한 문장',
                            ),
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.menu_book_outlined,
                              count: bookCount.toString(),
                              label: '읽은 책',
                            ),
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.bookmark_border,
                              count: bookmarkedCount.toString(),
                              label: '저장한 문장',
                            ),
                          ),
                        ],
                      );
                    },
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
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationSettingsScreen(),
                        ),
                      );
                    },
                  ),

                  _buildMenuItem(
                    '고객지원 및 버전 정보',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SupportScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 80),

                  // 로그아웃
                  Center(
                    child: TextButton(
                      onPressed: widget.onLogout,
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
