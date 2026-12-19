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
      home: TravelTabScreen(),
    );
  }
}

class TravelTabScreen extends StatelessWidget {
  const TravelTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Xây dựng trang mẫu du lịch sử dụng cấu trúc DefaultTabController với độ dài tab bằng 3
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),

        appBar: AppBar(
          title: const Text('Cẩm nang Du lịch'),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          centerTitle: true,

          // 2. Tích hợp thanh tab TabBar chứa các biểu tượng phương tiện di chuyển nằm ở phần đáy của thanh AppBar
          bottom: const TabBar(
            indicatorColor: Colors.white,         // Màu thanh gạch chân tab đang chọn
            indicatorWeight: 4.0,                 // Độ dày thanh gạch chân
            labelColor: Colors.white,             // Màu biểu tượng khi được chọn
            unselectedLabelColor: Colors.white60, // Màu biểu tượng khi chưa chọn
            tabs: [
              Tab(icon: Icon(Icons.directions_car)),     // Biểu tượng xe hơi
              Tab(icon: Icon(Icons.directions_transit)), // Biểu tượng tàu hỏa
              Tab(icon: Icon(Icons.directions_bike)),    // Biểu tượng xe đạp
            ],
          ),
        ),

        // 3. Viết mã nguồn hiển thị nội dung cho từng tab tương ứng bên trong widget TabBarView
        body: const TabBarView(
          children: [
            // Nội dung Tab 1: Xe hơi
            Center(
              child: Icon(
                Icons.directions_car,
                size: 150.0, // Hình ảnh biểu tượng trung tâm kích thước lớn
                color: Colors.indigo,
              ),
            ),

            // Nội dung Tab 2: Tàu hỏa
            Center(
              child: Icon(
                Icons.directions_transit,
                size: 150.0, // Hình ảnh biểu tượng trung tâm kích thước lớn
                color: Colors.indigo,
              ),
            ),

            // Nội dung Tab 3: Xe đạp
            Center(
              child: Icon(
                Icons.directions_bike,
                size: 150.0, // Hình ảnh biểu tượng trung tâm kích thước lớn
                color: Colors.indigo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
