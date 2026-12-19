import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/container_dimension_controller.dart';

class Page1 extends StatefulWidget {
  const Page1({super.key});

  @override
  State<Page1> createState() => _Page1State();
}

class _Page1State extends State<Page1> {
  final _radiusController = TextEditingController(text: '50');
  String? _errorMessage;

  @override
  void dispose() {
    _radiusController.dispose();
    super.dispose();
  }

  void _handleUpdate() {
    FocusScope.of(context).unfocus();
    final rawText = _radiusController.text.trim();

    if (rawText.isEmpty) {
      setState(() {
        _errorMessage = 'Vui lòng nhập bán kính (từ 10 đến 200)';
      });
      return;
    }

    final parsedValue = double.tryParse(rawText);
    if (parsedValue == null || parsedValue < 10 || parsedValue > 200) {
      setState(() {
        _errorMessage = 'Bán kính phải nằm trong khoảng từ 10 đến 200 pixel';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
    });
    context.read<ContainerDimensionController>().updateRadius(parsedValue);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page 1 - Trang khởi đầu'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Điều chỉnh bán kính hình tròn (Provider)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Consumer lắng nghe thay đổi kích thước thời gian thực
              Consumer<ContainerDimensionController>(
                builder: (context, controller, child) {
                  final radius = controller.radius;
                  return Column(
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 160),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Container(
                              width: radius * 2,
                              height: radius * 2,
                              decoration: BoxDecoration(
                                color: Colors.indigo,
                                borderRadius: BorderRadius.circular(radius),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Bán kính hiện tại: ${radius.toInt()} px (Đường kính: ${(radius * 2).toInt()} px)',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.indigo,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // Ô nhập chỉ nhận số 0–9 và hiện cảnh báo đỏ nếu ngoài khoảng 10–200
              TextField(
                controller: _radiusController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: InputDecoration(
                  labelText: 'Bán kính mới (10 - 200 px)',
                  hintText: 'Nhập số từ 10 đến 200',
                  prefixIcon: const Icon(Icons.circle_outlined),
                  border: const OutlineInputBorder(),
                  errorText: _errorMessage,
                ),
                onSubmitted: (_) => _handleUpdate(),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _handleUpdate,
                  icon: const Icon(Icons.refresh),
                  label: const Text(
                    'Cập nhật',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Divider(),
              const SizedBox(height: 16),

              SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/second'),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Sang Page 2 (pushNamed)'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}