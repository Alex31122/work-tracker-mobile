import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/user.dart';

class AuthService {
  final ApiClient _api = ApiClient();

  Future<AuthUser?> login(String email, String password) async {
    try {
      final res = await _api.dio.post(
        '/auth/login',
        data: {
          'email': email.trim(),
          'password': password,
        },
      );
      if (res.statusCode == 200 && res.data != null) {
        final userData = res.data['user'];
        return AuthUser.fromJson(userData as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['error'] ?? 'Credenciales inválidas';
      throw Exception(errorMsg);
    }
  }

  Future<AuthUser?> getSession() async {
    try {
      final res = await _api.dio.get('/auth/session');
      if (res.statusCode == 200 && res.data != null) {
        final userData = res.data['user'];
        return AuthUser.fromJson(userData as Map<String, dynamic>);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _api.dio.post('/auth/logout');
    } finally {
      await _api.clearCookies();
    }
  }
}
