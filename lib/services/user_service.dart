import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/user_model.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Đăng ký tài khoản mới và tự động tạo hồ sơ tại /users/{uid}
  Future<bool> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      final res = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = res.user;
      if (user != null) {
        await user.updateDisplayName(fullName.trim());
        final newUser = UserModel(
          id: user.uid,
          fullName: fullName.trim(),
          email: email.trim(),
          phone: phone.trim(),
          role: 'User',
          status: 'Active',
          createdAt: DateTime.now().toIso8601String(),
        );
        await _dbRef.child('users/${user.uid}').set(newUser.toMap());
        return true;
      }
      return false;
    } catch (e) {
      rethrow;
    }
  }

  // Đăng nhập
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Gửi email đặt lại mật khẩu
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      rethrow;
    }
  }

  // Đăng xuất
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Đổi mật khẩu (xác thực lại bằng mật khẩu hiện tại trước khi đổi)
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Không tìm thấy phiên đăng nhập hiện tại.',
      );
    }

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  // Khởi tạo hồ sơ mặc định nếu tài khoản Auth chưa có nhánh /users/{uid}
  Future<void> ensureProfileExists(User user) async {
    final fallbackUser = UserModel(
      id: user.uid,
      fullName: (user.displayName != null && user.displayName!.trim().isNotEmpty)
          ? user.displayName!.trim()
          : (user.email?.split('@').first ?? 'Người dùng mới'),
      email: user.email ?? '',
      phone: '',
      role: 'User',
      status: 'Active',
      createdAt: DateTime.now().toIso8601String(),
    );
    await _dbRef.child('users/${user.uid}').set(fallbackUser.toMap());
  }

  // Stream thông tin 1 người dùng theo thời gian thực
  Stream<UserModel?> getUserStream(String uid) {
    return _dbRef.child('users/$uid').onValue.map((event) {
      final raw = event.snapshot.value;
      if (!event.snapshot.exists || raw is! Map) {
        return null;
      }
      return UserModel.fromSnapshot(event.snapshot);
    });
  }

  // Stream toàn bộ danh sách người dùng (dành cho Admin)
  Stream<List<UserModel>> getAllUsersStream() {
    return _dbRef.child('users').onValue.map((event) {
      final usersList = <UserModel>[];
      final raw = event.snapshot.value;
      if (raw is Map) {
        final dataMap = Map<dynamic, dynamic>.from(raw);
        dataMap.forEach((key, value) {
          final userSnapshot = event.snapshot.child(key.toString());
          usersList.add(UserModel.fromSnapshot(userSnapshot));
        });
        usersList.sort(
              (a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
        );
      }
      return usersList;
    });
  }

  // Cập nhật thông tin cơ bản (Họ tên, Số điện thoại)
  Future<void> updateUserProfile({
    required String uid,
    required String fullName,
    required String phone,
  }) async {
    await _dbRef.child('users/$uid').update({
      'fullName': fullName.trim(),
      'phone': phone.trim(),
    });
    if (_auth.currentUser?.uid == uid) {
      await _auth.currentUser!.updateDisplayName(fullName.trim());
    }
  }

  // Cập nhật vai trò: 'User' <-> 'Admin'
  Future<void> updateUserRole(String uid, String newRole) async {
    await _dbRef.child('users/$uid').update({'role': newRole});
  }

  // Cập nhật trạng thái: 'Active' <-> 'Blocked'
  Future<void> updateUserStatus(String uid, String newStatus) async {
    await _dbRef.child('users/$uid').update({'status': newStatus});
  }

  // Xóa bản ghi người dùng khỏi Realtime Database
  Future<void> deleteUser(String uid) async {
    await _dbRef.child('users/$uid').remove();
  }

  // Chuyển mã lỗi FirebaseAuth sang thông báo tiếng Việt dễ hiểu
  static String mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Mật khẩu quá yếu (cần tối thiểu 6 ký tự).';
      case 'email-already-in-use':
        return 'Email này đã được đăng ký tài khoản khác.';
      case 'user-not-found':
        return 'Không tìm thấy tài khoản với email này.';
      case 'wrong-password':
        return 'Mật khẩu không chính xác.';
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không chính xác.';
      case 'invalid-email':
        return 'Định dạng email không hợp lệ.';
      case 'user-disabled':
        return 'Tài khoản này đã bị vô hiệu hóa trên hệ thống xác thực.';
      case 'too-many-requests':
        return 'Thao tác quá nhiều lần. Vui lòng thử lại sau ít phút.';
      case 'network-request-failed':
        return 'Lỗi kết nối mạng. Vui lòng kiểm tra Internet.';
      case 'requires-recent-login':
        return 'Phiên đăng nhập đã cũ. Vui lòng đăng xuất và đăng nhập lại.';
      default:
        return e.message ?? 'Lỗi xác thực Firebase (${e.code}).';
    }
  }
}
