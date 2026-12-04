import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/task.dart';

class TasksService {
  final ApiClient _api = ApiClient();

  Future<List<TaskItem>> getAllTasks() async {
    try {
      final res = await _api.dio.get('/tasks');
      if (res.statusCode == 200 && res.data != null) {
        final List list = res.data['data'] as List? ?? [];
        return list
            .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Error al cargar tareas';
      throw Exception(msg);
    }
  }

  Future<TaskItem> createTask(TaskItem task) async {
    try {
      final res = await _api.dio.post(
        '/tasks',
        data: task.toJson(),
      );
      return TaskItem.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? 'Error al crear tarea';
      throw Exception(msg);
    }
  }

  Future<TaskItem> updateTask(String id, Map<String, dynamic> data) async {
    try {
      final res = await _api.dio.patch(
        '/tasks/$id',
        data: data,
      );
      final item = res.data['data'];
      return TaskItem.fromJson(item as Map<String, dynamic>);
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Error al actualizar tarea';
      throw Exception(msg);
    }
  }

  Future<bool> deleteTask(String id, {bool permanent = false}) async {
    try {
      final query = permanent ? '?permanent=true' : '';
      final res = await _api.dio.delete('/tasks/$id$query');
      return res.statusCode == 200;
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Error al eliminar tarea';
      throw Exception(msg);
    }
  }
}
