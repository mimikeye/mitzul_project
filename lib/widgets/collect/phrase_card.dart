import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class PhraseCard extends StatelessWidget {
  final String category;
  final String quote;
  final String bookTitle;
  final String author;
  final String date;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;

  const PhraseCard({
    super.key,
    required this.category,
    required this.quote,
    required this.bookTitle,
    required this.author,
    required this.date,
    required this.isBookmarked,
    required this.onBookmarkTap,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 카테고리 및 북마크
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      category,
                      style: const TextStyle(
                        fontFamily: 'Pretendard',
                        fontSize: 11,
                        color: AppColors.subText,
                      ),
                    ),
                  ),

                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_horiz,
                      size: 24,
                      color: AppColors.text,
                    ),
                    color: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (value) {
                      switch (value) {
                        case 'bookmark':
                          onBookmarkTap();
                          break;
                        case 'edit':
                          onEditTap();
                          break;
                        case 'delete':
                          onDeleteTap();
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'bookmark',
                        child: Row(
                          children: [
                            Icon(
                              isBookmarked
                                  ? Icons.bookmark_remove_outlined
                                  : Icons.bookmark_border,
                              size: 18,
                              color: AppColors.text,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              isBookmarked ? '저장 취소' : '저장하기',
                              style: const TextStyle(
                                fontFamily: 'Pretendard',
                                fontSize: 13,
                                color: AppColors.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: AppColors.text,
                            ),
                            SizedBox(width: 10),
                            Text(
                              '수정하기',
                              style: TextStyle(
                                fontFamily: 'Pretendard',
                                fontSize: 13,
                                color: AppColors.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: AppColors.text,
                            ),
                            SizedBox(width: 10),
                            Text(
                              '삭제하기',
                              style: TextStyle(
                                fontFamily: 'Pretendard',
                                fontSize: 13,
                                color: AppColors.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 문장
              Text(
                quote,
                style: const TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 15,
                  height: 1.8,
                  color: AppColors.text,
                ),
              ),

              const SizedBox(height: 24),

              // 책 제목 및 작가
              Text(
                bookTitle,
                style: const TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 13,
                  color: AppColors.text,
                ),
              ),

              const SizedBox(height: 4),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    author,
                    style: const TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 11,
                      color: AppColors.subText,
                    ),
                  ),

                  Text(
                    date,
                    style: const TextStyle(
                      fontFamily: 'Pretendard',
                      fontSize: 10,
                      color: AppColors.subText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 클립 에셋
        Positioned(
          top: -10,
          left: 0,
          right: 0,
          child: Center(
            child: Image.asset(
              'assets/images/clip.png',
              width: 50,
              height: 25,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    );
  }
}