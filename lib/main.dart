import 'package:flutter/material.dart';

const String _studentName = 'Họ tên sinh viên'; // Sửa thành họ tên của bạn
const String _studentClass = 'ĐHCNTT24A-IT';
const String _studentEmail = '0024416847@student.dthu.edu.vn';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bài thực hành 2',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MainHomeScreen(),
    );
  }
}

// ============================================================
// BƯỚC 1: Cấu trúc đa phân vùng Scaffold, AppBar, Drawer,
// BottomNavigationBar (Trang chủ / Tìm kiếm / Chụp ảnh)
// ============================================================
class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _currentIndex = 0;
  String _selectedDrawerItem = 'Chính';

  void _onSelectDrawerItem(String label) {
    setState(() => _selectedDrawerItem = label);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã chọn mục: $label'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(_studentName),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Colors.indigo),
              accountName: Text('$_studentName - $_studentClass'),
              accountEmail: Text(_studentEmail),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.indigo),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.inbox),
              title: const Text('Hộp thư'),
              selected: _selectedDrawerItem == 'Hộp thư',
              onTap: () => _onSelectDrawerItem('Hộp thư'),
            ),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('Chính'),
              selected: _selectedDrawerItem == 'Chính',
              onTap: () => _onSelectDrawerItem('Chính'),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Mạng xã hội'),
              selected: _selectedDrawerItem == 'Mạng xã hội',
              onTap: () => _onSelectDrawerItem('Mạng xã hội'),
            ),
            ListTile(
              leading: const Icon(Icons.local_offer),
              title: const Text('Khuyến mãi'),
              selected: _selectedDrawerItem == 'Khuyến mãi',
              onTap: () => _onSelectDrawerItem('Khuyến mãi'),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          UserFormTab(),
          TravelTabSection(),
          CameraPlaceholderTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.indigo,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Tìm kiếm',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: 'Chụp ảnh',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// BƯỚC 2: TabBar và TabBarView du lịch với DefaultTabController
// ============================================================
class TravelTabSection extends StatelessWidget {
  const TravelTabSection({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Material(
            color: Colors.indigo.shade600,
            child: const TabBar(
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              tabs: [
                Tab(icon: Icon(Icons.directions_car), text: 'Xe hơi'),
                Tab(icon: Icon(Icons.directions_transit), text: 'Tàu hỏa'),
                Tab(icon: Icon(Icons.directions_bike), text: 'Xe đạp'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildTravelPage(
                  Icons.directions_car,
                  'Di chuyển bằng xe hơi',
                  Colors.indigo,
                ),
                _buildTravelPage(
                  Icons.directions_transit,
                  'Di chuyển bằng tàu hỏa',
                  Colors.teal,
                ),
                _buildTravelPage(
                  Icons.directions_bike,
                  'Di chuyển bằng xe đạp',
                  Colors.orange.shade700,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTravelPage(IconData icon, String title, Color color) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 120, color: color),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// Trang minh họa cho mục "Chụp ảnh" trên BottomNavigationBar
class CameraPlaceholderTab extends StatelessWidget {
  const CameraPlaceholderTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.camera_alt, size: 100, color: Colors.indigo),
          const SizedBox(height: 16),
          const Text(
            'Màn hình Chụp ảnh',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã nhấn chức năng chụp ảnh (mô phỏng)'),
                ),
              );
            },
            icon: const Icon(Icons.photo_camera),
            label: const Text('Mở Camera'),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// BƯỚC 3: Form thu thập thông tin người dùng an toàn
// ============================================================
class UserFormTab extends StatefulWidget {
  const UserFormTab({super.key});

  @override
  State<UserFormTab> createState() => _UserFormTabState();
}

class _UserFormTabState extends State<UserFormTab> {
  final _formKey = GlobalKey<FormState>();

  final _hoController = TextEditingController();
  final _tenController = TextEditingController();
  final _ngaySinhController = TextEditingController();

  String _gioiTinh = 'Nam';
  double _tuoi = 20;
  DateTime? _selectedDate;

  @override
  void dispose() {
    _hoController.dispose();
    _tenController.dispose();
    _ngaySinhController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(now.year - 20, 1, 1),
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        final day = picked.day.toString().padLeft(2, '0');
        final month = picked.month.toString().padLeft(2, '0');
        _ngaySinhController.text = '$day/$month/${picked.year}';
      });
    }
  }

  String? _validateNameField(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Vui lòng nhập $label';
    }
    if (text.length <= 3) {
      return '$label phải nhập hơn 3 ký tự';
    }
    return null;
  }

  void _resetForm() {
    _hoController.clear();
    _tenController.clear();
    _ngaySinhController.clear();
    _formKey.currentState?.reset();
    setState(() {
      _gioiTinh = 'Nam';
      _tuoi = 20;
      _selectedDate = null;
    });
  }

  void _submitForm() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    // Lưu giá trị trước khi xóa form để hiển thị trên AlertDialog
    final ho = _hoController.text.trim();
    final ten = _tenController.text.trim();
    final gioiTinh = _gioiTinh;
    final tuoi = _tuoi.round();
    final ngaySinh = _ngaySinhController.text;

    _resetForm();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: const Text('Chúc mừng!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bạn đã nhập thông tin hợp lệ:'),
            const SizedBox(height: 8),
            Text('Họ và tên: $ho $ten'),
            Text('Giới tính: $gioiTinh'),
            Text('Độ tuổi: $tuoi'),
            Text('Ngày sinh: $ngaySinh'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Đăng ký thông tin người dùng',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Hàng ngang Row gồm 2 ô Họ và Tên chia đều bằng Expanded
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _hoController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Họ',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => _validateNameField(value, 'Họ'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _tenController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Tên',
                      prefixIcon: Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => _validateNameField(value, 'Tên'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Nhóm nút RadioButton chọn Giới tính (Nam/Nữ)
            const Text(
              'Giới tính',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            RadioGroup<String>(
              groupValue: _gioiTinh,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _gioiTinh = value);
                }
              },
              child: const Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: Text('Nam'),
                      value: 'Nam',
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: Text('Nữ'),
                      value: 'Nữ',
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Slider chọn độ tuổi từ 0 đến 100
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Độ tuổi',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
                Text(
                  '${_tuoi.round()} tuổi',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.indigo,
                  ),
                ),
              ],
            ),
            Slider(
              value: _tuoi,
              min: 0,
              max: 100,
              divisions: 100,
              label: '${_tuoi.round()}',
              onChanged: (value) => setState(() => _tuoi = value),
            ),
            const SizedBox(height: 12),

            // Ô Ngày sinh có biểu tượng lịch mở showDatePicker()
            TextFormField(
              controller: _ngaySinhController,
              readOnly: true,
              onTap: () => _selectDate(context),
              decoration: InputDecoration(
                labelText: 'Ngày sinh',
                hintText: 'dd/MM/yyyy',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _selectDate(context),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng chọn ngày sinh';
                }
                return null;
              },
            ),
            const SizedBox(height: 28),

            // Nút ElevatedButton gửi form, hiện AlertDialog chúc mừng và xóa form
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _submitForm,
                child: const Text(
                  'Gửi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}