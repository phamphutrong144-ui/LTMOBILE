import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MainScreen(),
    );
  }
}

// Chuyển thành StatefulWidget để xử lý hành động chuyển đổi giao diện ở BottomNavigationBar
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Biến lưu trữ vị trí mục đang được chọn ở thanh điều hướng dưới đáy
  int _selectedIndex = 0;

  // Danh sách các giao diện tương ứng với 3 mục: Trang chủ, Tìm kiếm, Chụp ảnh
  final List<Widget> _pages = [
    // Trang chủ: Chứa thẻ Hồ sơ cá nhân của Sinh viên (đã làm ở các bước trước)
    const Center(child: ProfileCard()),
    // Trang Tìm kiếm
    const Center(
      child: Text(
        'Giao diện Tìm kiếm (Search)',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      ),
    ),
    // Trang Chụp ảnh
    const Center(
      child: Text(
        'Giao diện Máy ảnh (Camera)',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      // 1. Thanh tiêu đề AppBar hiển thị tên sinh viên
      appBar: AppBar(
        title: const Text('Nguyễn Văn A - Hồ sơ sinh viên'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 2,
      ),

      // 3. Thiết kế bảng Menu vuốt từ cạnh trái màn hình (Drawer)
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // SỬ DỤNG DRAWERHEADER BÌNH THƯỜNG
            DrawerHeader(
              // Tùy biến màu nền (hoặc hình nền) bằng BoxDecoration giống y như Container
              decoration: const BoxDecoration(
                color: Colors.indigo,
              ),
              // Bạn tự sắp xếp bố cục bên trong thông qua thuộc tính child
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. Ảnh đại diện hình tròn
                  const CircleAvatar(
                    radius: 35, // Độ lớn bán kính hình tròn
                    backgroundImage: NetworkImage('https://picsum.photos/250'),
                  ),
                  const SizedBox(width: 15), // Khoảng cách giữa ảnh và chữ

                  // 2. Cột chứa thông tin chữ
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Nguyễn Văn A',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'sv@school.edu.vn',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Phần thân danh sách ListTile giữ nguyên như cũ
            ListTile(
              leading: const Icon(Icons.mail),
              title: const Text('Hộp thư đến'),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('Chính'),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Mạng xã hội'),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.local_offer),
              title: const Text('Khuyến mãi'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),


      // Hiển thị giao diện tương ứng với mục được nhấp chọn ở thanh menu đáy
      body: _pages[_selectedIndex],

      // 2. Tích hợp thanh menu điều hướng dưới đáy màn hình BottomNavigationBar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (int index) {
          // Xử lý hành động cập nhật lại trạng thái giao diện khi người dùng nhấp chọn
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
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

// Widget thẻ Hồ sơ cá nhân (Kết quả tích hợp từ các bước trước)
class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      height: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20.0,
            spreadRadius: 2.0,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: NetworkImage('https://picsum.photos/250'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nguyễn Văn A',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1D1E),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sinh viên CNTT',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Mã SV: 12345678\nLớp: KTPM-K20\nEmail: sv@school.edu.vn',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
