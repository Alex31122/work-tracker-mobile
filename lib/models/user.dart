class AuthUser {
  final String id;
  final bool isAdmin;

  AuthUser({required this.id, required this.isAdmin});

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      isAdmin: json['isAdmin'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'isAdmin': isAdmin,
  };
}
