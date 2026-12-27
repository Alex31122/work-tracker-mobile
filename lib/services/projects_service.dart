import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/project.dart';

class ProjectsService {
  final ApiClient _api = ApiClient();

  Future<List<ProjectItem>> getAllProjects() async {
    try {
      final res = await _api.dio.get('/projects');
      if (res.statusCode == 200 && res.data != null) {
        final List list = res.data['data'] as List? ?? [];
        return list
            .map((e) => ProjectItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      final msg =
          e.response?.data?['message'] ?? 'Error al cargar los proyectos';
      throw Exception(msg);
    }
  }

  Future<ProjectItem> createProject({
    required String name,
    String? description,
    String? icon,
    String? color,
  }) async {
    try {
      final res = await _api.dio.post(
        '/projects',
        data: {
          'name': name.trim(),
          'description': (description != null && description.trim().isNotEmpty)
              ? description.trim()
              : null,
          'icon':
              (icon != null && icon.trim().isNotEmpty) ? icon.trim() : null,
          'color':
              (color != null && color.trim().isNotEmpty) ? color.trim() : null,
        },
      );
      return ProjectItem.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final msg = e.response?.data?['error'] ?? 'Error al crear el proyecto';
      throw Exception(msg);
    }
  }

  Future<ProjectItem> updateProject(
    String id, {
    required String name,
    String? description,
    String? icon,
    String? color,
  }) async {
    try {
      final res = await _api.dio.patch(
        '/projects/$id',
        data: {
          'name': name.trim(),
          'description': (description != null && description.trim().isNotEmpty)
              ? description.trim()
              : null,
          'icon':
              (icon != null && icon.trim().isNotEmpty) ? icon.trim() : null,
          'color':
              (color != null && color.trim().isNotEmpty) ? color.trim() : null,
        },
      );
      final item = res.data['data'] as Map<String, dynamic>;
      return ProjectItem.fromJson(item);
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ??
          e.response?.data?['error'] ??
          'Error al actualizar el proyecto';
      throw Exception(msg);
    }
  }

  Future<bool> deleteProject(String id, {bool permanent = false}) async {
    try {
      final query = permanent ? '?permanent=true' : '';
      final res = await _api.dio.delete('/projects/$id$query');
      return res.statusCode == 200;
    } on DioException catch (e) {
      final msg =
          e.response?.data?['message'] ?? 'Error al eliminar el proyecto';
      throw Exception(msg);
    }
  }
}
