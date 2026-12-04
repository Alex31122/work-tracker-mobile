class WorkSession {
  final String id;
  final String userId;
  final DateTime checkIn;
  final DateTime? checkOut;
  final DateTime? createdAt;

  WorkSession({
    required this.id,
    required this.userId,
    required this.checkIn,
    this.checkOut,
    this.createdAt,
  });

  factory WorkSession.fromJson(Map<String, dynamic> json) {
    return WorkSession(
      id: json['id'] as String,
      userId: json['userId'] as String,
      checkIn: DateTime.parse(json['checkIn'] as String),
      checkOut: json['checkOut'] != null
          ? DateTime.parse(json['checkOut'] as String)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'checkIn': checkIn.toIso8601String(),
    'checkOut': checkOut?.toIso8601String(),
    'createdAt': createdAt?.toIso8601String(),
  };
}
