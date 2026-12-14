
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Theo dõi trạng thái đăng nhập
  Stream<User?> get authStateChanges =>
      _auth.authStateChanges();

  // Lấy tài khoản hiện tại
  User? get currentUser => _auth.currentUser;

  // Đăng ký tài khoản
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential =
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Không thể tạo tài khoản.');
    }

    // Cập nhật tên người dùng
    await user.updateDisplayName(name.trim());

    // Lưu thông tin người dùng vào Firestore
    await _firestore.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'role': 'user',
      'avatarUrl': '',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return credential;
  }

  // Đăng nhập
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Đăng xuất
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Lấy thông tin người dùng từ Firestore
  Future<Map<String, dynamic>?> getUserData(
      String uid,
      ) async {
    final document =
    await _firestore.collection('users').doc(uid).get();

    if (!document.exists) {
      return null;
    }

    return document.data();
  }
}
