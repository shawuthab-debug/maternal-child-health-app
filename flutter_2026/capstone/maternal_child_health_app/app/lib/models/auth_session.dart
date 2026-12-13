class AuthSession {
  final String accessToken;
  final String tokenType;
  final String role;
  final int userId;
  final String name;

  const AuthSession({
    required this.accessToken,
    required this.tokenType,
    required this.role,
    required this.userId,
    required this.name,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['access_token'] as String,
      tokenType: (json['token_type'] as String?) ?? 'bearer',
      role: json['role'] as String,
      userId: (json['user_id'] as num).toInt(),
      name: json['name'] as String,
    );
  }
}