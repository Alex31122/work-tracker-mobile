class TaskItem {
  final String? id;
  final String? userId;
  final String? projectId;
  final String title;
  final String? description;
  final String category; // 'work', 'personal', 'note'
  final String status;
  final String priority; // 'low', 'medium', 'high', 'urgent'
  final bool isDone;
  final DateTime? startDate;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TaskItem({
    this.id,
    this.userId,
    this.projectId,
    required this.title,
    this.description,
    this.category = 'work',
    this.status = 'pending',
    this.priority = 'medium',
    this.isDone = false,
    this.startDate,
    this.dueDate,
    this.completedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] as String?,
      userId: json['userId'] as String? ?? json['user_id'] as String?,
      projectId: json['projectId'] as String? ?? json['project_id'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      category: json['category'] as String? ?? 'work',
      status: json['status'] as String? ?? 'pending',
      priority: json['priority'] as String? ?? 'medium',
      isDone: json['isDone'] as bool? ?? json['is_done'] as bool? ?? false,
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'].toString())
          : null,
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'].toString())
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (projectId != null) 'projectId': projectId,
      'title': title,
      if (description != null) 'description': description,
      'category': category,
      'status': status,
      'priority': priority,
      'isDone': isDone,
      if (startDate != null) 'startDate': startDate!.toIso8601String(),
      if (dueDate != null) 'dueDate': dueDate!.toIso8601String(),
    };
  }

  TaskItem copyWith({
    String? id,
    String? userId,
    String? projectId,
    bool clearProjectId = false,
    String? title,
    String? description,
    String? category,
    String? status,
    String? priority,
    bool? isDone,
    DateTime? startDate,
    DateTime? dueDate,
    DateTime? completedAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      projectId: clearProjectId ? null : (projectId ?? this.projectId),
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
