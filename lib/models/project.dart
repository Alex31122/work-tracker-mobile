import 'package:material_ui/material_ui.dart';

class ProjectItem {
  final String id;
  final String? userId;
  final String name;
  final String? description;
  final String? icon;
  final String? color;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProjectItem({
    required this.id,
    this.userId,
    required this.name,
    this.description,
    this.icon,
    this.color,
    this.createdAt,
    this.updatedAt,
  });

  String get displayIcon =>
      (icon != null && icon!.trim().isNotEmpty) ? icon!.trim() : '📁';

  Color? get parsedColor {
    if (color == null) return null;
    final cleaned = color!.trim().replaceFirst('#', '');
    if (cleaned.length != 6) return null;
    final value = int.tryParse('FF$cleaned', radix: 16);
    return value != null ? Color(value) : null;
  }

  factory ProjectItem.fromJson(Map<String, dynamic> json) {
    return ProjectItem(
      id: json['id'] as String,
      userId: json['userId'] as String? ?? json['user_id'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      icon: json['icon'] as String?,
      color: json['color'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }
}
