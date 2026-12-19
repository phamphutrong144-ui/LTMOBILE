import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: WeatherScreen(),
  ));
}

// 1. MODEL: Hứng dữ liệu JSON từ Backend Server
class Weather {
  final double temperature;
  final double windSpeed;
  final int weatherCode;
  final String apiTime; // Thời gian cập nhật từ server

  Weather({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.apiTime,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'];
    return Weather(
      temperature: (current['temperature'] as num).toDouble(),
      windSpeed: (current['windspeed'] as num).toDouble(),
      weatherCode: current['weathercode'] as int,
      apiTime: current['time'] as String,
    );
  }
}

// 2. SERVICE: Gọi API kết nối Backend
class WeatherService {
  Future<Weather> fetchWeather(double lat, double lon) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
          '?latitude=$lat'
          '&longitude=$lon'
          '&current_weather=true'
          '&timezone=auto', // Tự động lấy giờ địa phương thay vì giờ GMT
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Lỗi tải dữ liệu thời tiết: ${response.statusCode}');
    }
  }
}

// 3. UI: Giao diện hiển thị thời tiết & thời gian thực
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService _weatherService = WeatherService();
  late Future<Weather> _weatherFuture;

  // Tọa độ mặc định: Cao Lãnh, Đồng Tháp
  final String _cityName = 'Sadec, Đồng Tháp';
  final double _lat = 10.29085;
  final double _lon = 105.75635;

  // Biến quản lý đồng hồ thời gian thực
  late Timer _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadWeather();

    // Cập nhật đồng hồ mỗi 1 giây
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel(); // Hủy bộ đếm khi đóng màn hình để tránh rò rỉ bộ nhớ
    super.dispose();
  }

  void _loadWeather() {
    setState(() {
      _weatherFuture = _weatherService.fetchWeather(_lat, _lon);
    });
  }

  // Định dạng thời gian hiện tại sang tiếng Việt (VD: Thứ 7, 12/12/2026 - 12:41:05)
  String _formatCurrentTime(DateTime dt) {
    const weekdays = [
      'Thứ 2',
      'Thứ 3',
      'Thứ 4',
      'Thứ 5',
      'Thứ 6',
      'Thứ 7',
      'Chủ Nhật',
    ];
    final weekdayStr = weekdays[dt.weekday - 1];
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    final second = dt.second.toString().padLeft(2, '0');

    return '$weekdayStr, $day/$month/${dt.year} • $hour:$minute:$second';
  }

  // Chuyển chuỗi "2026-12-12T12:30" từ API thành "12:30 (12/12/2026)"
  String _formatApiTime(String rawTime) {
    try {
      final parsed = DateTime.parse(rawTime);
      final hour = parsed.hour.toString().padLeft(2, '0');
      final minute = parsed.minute.toString().padLeft(2, '0');
      final day = parsed.day.toString().padLeft(2, '0');
      final month = parsed.month.toString().padLeft(2, '0');
      return '$hour:$minute ($day/$month/${parsed.year})';
    } catch (_) {
      return rawTime;
    }
  }

  // Chuyển mã thời tiết sang mô tả tiếng Việt và Icon
  (String, IconData) _getWeatherInfo(int code) {
    if (code == 0) return ('Trời quang đãng', Icons.wb_sunny);
    if (code <= 3) return ('Có mây rải rác', Icons.wb_cloudy);
    if (code <= 67) return ('Có mưa', Icons.water_drop);
    return ('Giông bão', Icons.thunderstorm);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        title: const Text('Thời Tiết Hôm Nay'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadWeather,
            tooltip: 'Cập nhật lại',
          )
        ],
      ),
      body: Center(
        child: FutureBuilder<Weather>(
          future: _weatherFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }

            if (snapshot.hasError) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 12),
                  Text('Không thể kết nối máy chủ:\n${snapshot.error}',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadWeather,
                    child: const Text('Thử lại'),
                  )
                ],
              );
            }

            if (snapshot.hasData) {
              final weather = snapshot.data!;
              final (description, icon) = _getWeatherInfo(weather.weatherCode);

              return Card(
                elevation: 4,
                margin: const EdgeInsets.all(24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 28, horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _cityName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Hiển thị thời gian hiện tại chạy từng giây
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _formatCurrentTime(_now),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue.shade800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Icon(icon, size: 80, color: Colors.orangeAccent),
                      const SizedBox(height: 16),
                      Text(
                        '${weather.temperature}°C',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const Divider(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.air, color: Colors.blueGrey),
                          const SizedBox(width: 8),
                          Text(
                            'Tốc độ gió: ${weather.windSpeed} km/h',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Hiển thị mốc thời gian trạm đo từ server
                      Text(
                        'Cập nhật từ trạm đo: ${_formatApiTime(weather.apiTime)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}
