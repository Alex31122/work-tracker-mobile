import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/work_session.dart';

class AttendanceService {
  final ApiClient _api = ApiClient();

  Future<WorkSession?> getCurrentSession() async {
    try {
      final res = await _api.dio.get('/attendance/current');
      if (res.statusCode == 200 && res.data != null) {
        return WorkSession.fromJson(res.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<List<WorkSession>> getHistory() async {
    try {
      final res = await _api.dio.get('/attendance/history');
      if (res.statusCode == 200 && res.data is List) {
        return (res.data as List)
            .map((item) => WorkSession.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? 'Error al cargar historial';
      throw Exception(msg);
    }
  }

  Future<WorkSession> checkIn() async {
    try {
      final res = await _api.dio.post('/attendance/checkIn');
      return WorkSession.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? 'Error al registrar entrada';
      throw Exception(msg);
    }
  }

  Future<WorkSession?> checkOut() async {
    try {
      final res = await _api.dio.post('/attendance/checkOut');
      if (res.data != null) {
        return WorkSession.fromJson(res.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? 'Error al registrar salida';
      throw Exception(msg);
    }
  }
}
