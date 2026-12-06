
import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // 사용자 정보 저장
  Future<void> createUser({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'name': name.trim(),
      'email': email.trim(),
      'bio': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // 사용자 정보 조회
  Future<DocumentSnapshot<Map<String, dynamic>>> getUser(
    String uid,
  ) async {
    return await _firestore.collection('users').doc(uid).get();
  }

  // 프로필 소개 문구 수정
  Future<void> updateBio({
    required String uid,
    required String bio,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'bio': bio.trim(),
    }, SetOptions(merge: true));
  }

  // 프로필 사진 URL 저장
  Future<void> updateProfileImageUrl({
    required String uid,
    required String imageUrl,
  }) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set(
      {
        'profileImageUrl': imageUrl,
      },
      SetOptions(merge: true),
    );
  }
}
