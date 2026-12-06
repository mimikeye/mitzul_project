
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuoteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 현재 로그인한 사용자의 문장 컬렉션
  CollectionReference<Map<String, dynamic>> get _quotesCollection {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('로그인한 사용자를 찾을 수 없습니다.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('quotes');
  }

  // 문장 추가
  Future<void> addQuote({
    required String quote,
    required String bookTitle,
    required String author,
    required String category,
    int? page,
    String? imageUrl,
    String? storagePath,
  }) async {
    await _quotesCollection.add({
      'quote': quote,
      'bookTitle': bookTitle,
      'author': author,
      'category': category,
      'page': page,
      'isBookmarked': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'imageUrl': imageUrl ?? '',
      'storagePath': storagePath ?? '',
    });
  }

  // 문장 목록 실시간 조회
  Stream<QuerySnapshot<Map<String, dynamic>>> getQuotesStream() {
    return _quotesCollection
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // 문장 수정
  Future<void> updateQuote({
    required String quoteId,
    required Map<String, dynamic> data,
  }) async {
    await _quotesCollection.doc(quoteId).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // 문장 삭제
  Future<void> deleteQuote(String quoteId) async {
    await _quotesCollection.doc(quoteId).delete();
  }

  // 북마크 변경
  Future<void> toggleBookmark({
    required String quoteId,
    required bool isBookmarked,
  }) async {
    await _quotesCollection.doc(quoteId).update({
      'isBookmarked': !isBookmarked,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
