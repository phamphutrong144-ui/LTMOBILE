import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/user_model.dart';
import '../services/user_service.dart';
import 'profile_screen.dart';

class UserManagementScreen extends StatefulWidget {
  final String currentAdminId;

  const UserManagementScreen({
    super.key,
    required this.currentAdminId,
  });

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final UserService _userService = UserService();
  final TextEditingController _searchController = TextEditingController();
  late final Stream<List<UserModel>> _usersStream;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _usersStream = _userService.getAllUsersStream();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleMenuAction(String action, UserModel user) async {
    final isSelf = user.id == widget.currentAdminId;

    try {
      switch (action) {
        case 'edit':
          final saved = await showDialog<bool>(
            context: context,
            builder: (_) => _AdminEditUserDialog(user: user),
          );
          if (saved == true && mounted) {
            _showMessage('Đã cập nhật thông tin "${user.fullName}".');
          }
          break;
        case 'toggle_role':
          if (isSelf) {
            _showMessage('Không thể tự thay đổi vai trò của tài khoản đang đăng nhập.');
            return;
          }
          final nextRole = user.role == 'Admin' ? 'User' : 'Admin';
          await _userService.updateUserRole(user.id, nextRole);
          if (!mounted) return;
          _showMessage('Đã đổi vai trò "${user.fullName}" sang $nextRole.');
          break;
        case 'toggle_status':
          if (isSelf) {
            _showMessage('Không thể tự khóa tài khoản đang đăng nhập.');
            return;
          }
          final nextStatus = user.status == 'Blocked' ? 'Active' : 'Blocked';
          await _userService.updateUserStatus(user.id, nextStatus);
          if (!mounted) return;
          _showMessage(
            nextStatus == 'Blocked'
                ? 'Đã khóa tài khoản "${user.fullName}".'
                : 'Đã mở khóa tài khoản "${user.fullName}".',
          );
          break;
        case 'delete':
          if (isSelf) {
            _showMessage('Không thể tự xóa tài khoản đang đăng nhập.');
            return;
          }
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Xác nhận xóa'),
              content: Text(
                'Xóa hồ sơ "${user.fullName}" khỏi Realtime Database?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Xóa'),
                ),
              ],
            ),
          );
          if (confirmed != true) return;
          await _userService.deleteUser(user.id);
          if (!mounted) return;
          _showMessage('Đã xóa hồ sơ "${user.fullName}".');
          break;
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage('Thao tác thất bại: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý người dùng (Admin)'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Hồ sơ cá nhân',
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(
                    userId: widget.currentAdminId,
                    isPushedFromAdmin: true,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: () => _userService.signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: Colors.blue.shade50,
            child: const Text(
              'Phạm Phú Trọng - MSSV: 0024416847',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Tìm theo tên hoặc email...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value.trim().toLowerCase());
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _usersStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Không thể tải danh sách người dùng:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                final allUsers = snapshot.data ?? [];
                if (allUsers.isEmpty) {
                  return const Center(
                    child: Text('Chưa có người dùng nào trong hệ thống.'),
                  );
                }

                final activeCount =
                    allUsers.where((u) => u.status == 'Active').length;
                final blockedCount =
                    allUsers.where((u) => u.status == 'Blocked').length;
                final adminCount =
                    allUsers.where((u) => u.role == 'Admin').length;

                final filteredUsers = _searchQuery.isEmpty
                    ? allUsers
                    : allUsers.where((u) {
                  return u.fullName.toLowerCase().contains(_searchQuery) ||
                      u.email.toLowerCase().contains(_searchQuery);
                }).toList();

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _StatChip(label: 'Tổng: ${allUsers.length}', color: Colors.blue),
                          _StatChip(label: 'Hoạt động: $activeCount', color: Colors.green),
                          _StatChip(label: 'Đã khóa: $blockedCount', color: Colors.red),
                          _StatChip(label: 'Admin: $adminCount', color: Colors.purple),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filteredUsers.isEmpty
                          ? const Center(
                        child: Text('Không tìm thấy người dùng phù hợp.'),
                      )
                          : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                        itemCount: filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = filteredUsers[index];
                          final isSelf = user.id == widget.currentAdminId;
                          final isAdmin = user.role == 'Admin';
                          final isBlocked = user.status == 'Blocked';
                          final initial = user.fullName.trim().isNotEmpty
                              ? user.fullName.trim()[0].toUpperCase()
                              : '?';

                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isBlocked
                                    ? Colors.red.shade100
                                    : isAdmin
                                    ? Colors.purple.shade100
                                    : Colors.blue.shade100,
                                foregroundColor: isBlocked
                                    ? Colors.red.shade900
                                    : isAdmin
                                    ? Colors.purple.shade900
                                    : Colors.blue.shade900,
                                child: Text(
                                  initial,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                isSelf
                                    ? '${user.fullName} (Bạn)'
                                    : user.fullName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(user.email),
                                  if (user.phone.isNotEmpty)
                                    Text('SĐT: ${user.phone}'),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    children: [
                                      _TinyBadge(
                                        text: user.role,
                                        bgColor: isAdmin
                                            ? Colors.purple.shade50
                                            : Colors.blue.shade50,
                                        textColor: isAdmin
                                            ? Colors.purple.shade800
                                            : Colors.blue.shade800,
                                      ),
                                      _TinyBadge(
                                        text: user.status,
                                        bgColor: isBlocked
                                            ? Colors.red.shade50
                                            : Colors.green.shade50,
                                        textColor: isBlocked
                                            ? Colors.red.shade800
                                            : Colors.green.shade800,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) =>
                                    _handleMenuAction(value, user),
                                itemBuilder: (_) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Sửa thông tin'),
                                  ),
                                  PopupMenuItem(
                                    value: 'toggle_role',
                                    child: Text(
                                      isAdmin
                                          ? 'Chuyển thành User'
                                          : 'Cấp quyền Admin',
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'toggle_status',
                                    child: Text(
                                      isBlocked
                                          ? 'Mở khóa tài khoản'
                                          : 'Khóa tài khoản',
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text(
                                      'Xóa người dùng',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final MaterialColor color;

  const _StatChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.shade200),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color.shade800,
        ),
      ),
    );
  }
}

class _TinyBadge extends StatelessWidget {
  final String text;
  final Color bgColor;
  final Color textColor;

  const _TinyBadge({
    required this.text,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _AdminEditUserDialog extends StatefulWidget {
  final UserModel user;

  const _AdminEditUserDialog({required this.user});

  @override
  State<_AdminEditUserDialog> createState() => _AdminEditUserDialogState();
}

class _AdminEditUserDialogState extends State<_AdminEditUserDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.fullName);
    _phoneController = TextEditingController(text: widget.user.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      await UserService().updateUserProfile(
        uid: widget.user.id,
        fullName: _nameController.text,
        phone: _phoneController.text,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Lỗi lưu dữ liệu: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sửa thông tin người dùng'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Họ và tên',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Vui lòng nhập họ và tên.'
                  : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Số điện thoại',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isNotEmpty && (text.length < 9 || text.length > 12)) {
                  return 'SĐT cần từ 9 đến 12 chữ số.';
                }
                return null;
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context, false),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('Lưu'),
        ),
      ],
    );
  }
}
