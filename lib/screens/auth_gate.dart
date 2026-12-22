import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/user_service.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'user_management_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final userService = UserService();

    return StreamBuilder<User?>(
      stream: userService.authStateChanges,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (authSnapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Lỗi kiểm tra phiên đăng nhập:\n${authSnapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          );
        }

        final firebaseUser = authSnapshot.data;
        if (firebaseUser == null) {
          return const LoginScreen();
        }

        return _SignedInRouter(
          key: ValueKey(firebaseUser.uid),
          firebaseUser: firebaseUser,
        );
      },
    );
  }
}

class _SignedInRouter extends StatefulWidget {
  final User firebaseUser;

  const _SignedInRouter({
    super.key,
    required this.firebaseUser,
  });

  @override
  State<_SignedInRouter> createState() => _SignedInRouterState();
}

class _SignedInRouterState extends State<_SignedInRouter> {
  final UserService _userService = UserService();
  late final Stream<UserModel?> _profileStream;
  bool _isCreatingProfile = false;

  @override
  void initState() {
    super.initState();
    _profileStream = _userService.getUserStream(widget.firebaseUser.uid);
  }

  Future<void> _createDefaultProfile() async {
    setState(() => _isCreatingProfile = true);
    try {
      await _userService.ensureProfileExists(widget.firebaseUser);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể tạo hồ sơ: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isCreatingProfile = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: _profileStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Lỗi dữ liệu')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 52, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(
                      'Không đọc được hồ sơ từ Realtime Database:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => _userService.signOut(),
                      icon: const Icon(Icons.logout),
                      label: const Text('Đăng xuất'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final profile = snapshot.data;
        if (profile == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Thiếu hồ sơ người dùng')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_off_outlined, size: 64, color: Colors.orange),
                    const SizedBox(height: 12),
                    Text(
                      'Tài khoản ${widget.firebaseUser.email ?? ''} chưa có hồ sơ tại /users/${widget.firebaseUser.uid}.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _isCreatingProfile ? null : _createDefaultProfile,
                      icon: _isCreatingProfile
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.person_add),
                      label: const Text('Khởi tạo hồ sơ mặc định'),
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () => _userService.signOut(),
                      icon: const Icon(Icons.logout),
                      label: const Text('Đăng xuất'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (profile.status == 'Blocked') {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Tài khoản bị khóa'),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.block, size: 72, color: Colors.red),
                    const SizedBox(height: 16),
                    const Text(
                      'Tài khoản của bạn đã bị khóa',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Vui lòng liên hệ quản trị viên để được mở khóa lại.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _userService.signOut(),
                      icon: const Icon(Icons.logout),
                      label: const Text('Đăng xuất'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (profile.role == 'Admin') {
          return UserManagementScreen(currentAdminId: widget.firebaseUser.uid);
        }

        return ProfileScreen(userId: widget.firebaseUser.uid);
      },
    );
  }
}
