import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/cat_fact.dart';

typedef ApiResult = Map<String, dynamic>;

class ApiService {
  static const String _catFactUrl = 'https://catfact.ninja/fact';
  static const String _registerUrl =
      'http://restapi.adequateshop.com/api/authaccount/registration';
  static const String _loginUrl =
      'http://restapi.adequateshop.com/api/authaccount/login';

  // Bước 1: Gửi GET tới catfact.ninja, giải mã JSON qua Model CatFact
  static Future<String?> getRandomFact() async {
    try {
      final response = await http
          .get(Uri.parse(_catFactUrl))
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final catFact = CatFact.fromJson(decoded);
        if (catFact.fact.isNotEmpty) {
          return catFact.fact;
        }
        throw Exception('Dữ liệu API không có trường "fact".');
      }
      throw Exception('Máy chủ trả về lỗi HTTP ${response.statusCode}.');
    } on TimeoutException {
      throw Exception('Hết thời gian chờ phản hồi từ máy chủ (Timeout).');
    } on http.ClientException catch (e) {
      throw Exception(
        'Lỗi kết nối mạng hoặc trình duyệt chặn CORS: ${e.message}',
      );
    } on FormatException {
      throw Exception('Dữ liệu JSON trả về không hợp lệ.');
    }
  }

  // Bước 3: Gửi POST đăng ký tài khoản
  static Future<ApiResult> registerAPI({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse(_registerUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      )
          .timeout(const Duration(seconds: 12));

      return _parseAuthResponse(response);
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Hết thời gian chờ phản hồi từ máy chủ đăng ký.',
      };
    } on http.ClientException catch (e) {
      return {
        'success': false,
        'message':
        'Không kết nối được API (lỗi mạng hoặc CORS trên Web): ${e.message}',
      };
    } on FormatException {
      return {
        'success': false,
        'message': 'Phản hồi JSON từ máy chủ không hợp lệ.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Đã xảy ra lỗi không xác định: $e',
      };
    }
  }

  // Bước 3: Gửi POST đăng nhập tài khoản
  static Future<ApiResult> loginAPI({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
        Uri.parse(_loginUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      )
          .timeout(const Duration(seconds: 12));

      return _parseAuthResponse(response);
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Hết thời gian chờ phản hồi từ máy chủ đăng nhập.',
      };
    } on http.ClientException catch (e) {
      return {
        'success': false,
        'message':
        'Không kết nối được API (lỗi mạng hoặc CORS trên Web): ${e.message}',
      };
    } on FormatException {
      return {
        'success': false,
        'message': 'Phản hồi JSON từ máy chủ không hợp lệ.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Đã xảy ra lỗi không xác định: $e',
      };
    }
  }

  static ApiResult _parseAuthResponse(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      final rawCode = decoded['code'];
      final int? code =
      rawCode is num ? rawCode.toInt() : int.tryParse('$rawCode');
      final message =
          decoded['message']?.toString() ?? 'Không có thông báo từ máy chủ.';

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          code == 0) {
        return {
          'success': true,
          'message': message,
          'data': decoded['data'],
        };
      }
      return {
        'success': false,
        'message': message,
        'data': decoded['data'],
      };
    }
    return {
      'success': false,
      'message': 'Lỗi máy chủ HTTP ${response.statusCode}.',
    };
  }
}