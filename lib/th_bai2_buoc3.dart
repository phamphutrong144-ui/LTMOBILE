import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Để định dạng ngày tháng dễ đọc (Thêm package intl nếu cần, hoặc dùng chuỗi thủ công)

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: UserFormScreen(),
        ),
      ),
    );
  }
}

class UserFormScreen extends StatefulWidget {
  const UserFormScreen({super.key});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  // 1. Khóa chung GlobalKey<FormState> để quản lý và xác thực Form
  final _formKey = GlobalKey<FormState>();

  // Bộ điều khiển (Controller) cho các ô nhập liệu
  final TextEditingController _hoController = TextEditingController();
  final TextEditingController _tenController = TextEditingController();
  final TextEditingController _ngaySinhController = TextEditingController();

  // Trạng thái lưu trữ Giới tính và Tuổi
  String _gioiTinh = 'Nam'; // Mặc định là Nam
  double _tuoi = 18;        // Mặc định tuổi ban đầu là 18

  // 4. Hàm mở hộp thoại chọn lịch showDatePicker()
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        // Định dạng ngày thành chuỗi dễ đọc (Ngày/Tháng/Năm)
        _ngaySinhController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  @override
  void dispose() {
    _hoController.dispose();
    _tenController.dispose();
    _ngaySinhController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      // 1. Biểu mẫu nằm gọn trong widget Form kết hợp sử dụng khóa chung
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'THÔNG TIN NGƯỜI DÙNG',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
            ),
            const SizedBox(height: 20),

            // 2. Sử dụng dòng Row chứa hai ô nhập liệu phân chia kích thước đều nhau bằng Expanded
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _hoController,
                    decoration: const InputDecoration(
                      labelText: 'Họ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16), // Khoảng cách giữa Họ và Tên
                Expanded(
                  child: TextFormField(
                    controller: _tenController,
                    decoration: const InputDecoration(
                      labelText: 'Tên',
                      border: OutlineInputBorder(),
                    ),
                    // 5. Quy tắc xác thực đầu vào (Validator) cho Tên: bắt buộc nhập và dài > 3 ký tự
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Bắt buộc nhập tên';
                      }
                      if (value.trim().length <= 3) {
                        return 'Phải lớn hơn 3 ký tự';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 3. Sử dụng nhóm nút chọn RadioButton để người dùng tích chọn thông tin Giới tính
            const Text('Giới tính:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            Row(
              children: [
                Radio<String>(
                  value: 'Nam',
                  groupValue: _gioiTinh,
                  onChanged: (value) {
                    setState(() {
                      _gioiTinh = value!;
                    });
                  },
                ),
                const Text('Nam'),
                const SizedBox(width: 20),
                Radio<String>(
                  value: 'Nữ',
                  groupValue: _gioiTinh,
                  onChanged: (value) {
                    setState(() {
                      _gioiTinh = value!;
                    });
                  },
                ),
                const Text('Nữ'),
              ],
            ),
            const SizedBox(height: 10),

            // 3. Tích hợp thanh kéo trượt Slider cho phép chọn độ tuổi chạy mượt mà từ 0 đến 100
            Text('Tuổi: ${_tuoi.round()}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            Slider(
              value: _tuoi,
              min: 0,
              max: 100,
              divisions: 100,
              label: _tuoi.round().toString(),
              onChanged: (double value) {
                setState(() {
                  _tuoi = value;
                });
              },
            ),
            const SizedBox(height: 10),

            // 4. Thiết kế một ô nhập liệu thu thập Ngày sinh có chứa biểu tượng chọn lịch ở góc cuối (SuffixIcon)
            TextFormField(
              controller: _ngaySinhController,
              readOnly: true, // Không cho người dùng gõ trực tiếp mà phải chọn qua lịch
              decoration: InputDecoration(
                labelText: 'Ngày sinh',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _selectDate(context), // Mở hộp thoại chọn lịch khi nhấp chọn
                ),
              ),
            ),
            const SizedBox(height: 30),

            // 5. Thiết kế nút bấm "Gửi" (ElevatedButton)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  // Hệ thống thực hiện kiểm tra an toàn đầu vào
                  if (_formKey.currentState!.validate()) {
                    // Nếu tất cả dữ liệu hợp lệ thì hiển thị hộp thoại thông báo chúc mừng AlertDialog thành công
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text('Thành công'),
                          content: const Text('Chúc mừng! Đăng ký thông tin người dùng thành công.'),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: const Text('Đóng'),
                            ),
                          ],
                        );
                      },
                    );

                    // Xóa sạch toàn bộ dữ liệu đang có trên Form về trạng thái rỗng ban đầu
                    _formKey.currentState!.reset();
                    _hoController.clear();
                    _tenController.clear();
                    _ngaySinhController.clear();
                    setState(() {
                      _gioiTinh = 'Nam';
                      _tuoi = 18;
                    });
                  }
                },
                child: const Text('Gửi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
