class LoginResponse {
  final String token;
  final String userId;
  final String role;
  final Map<String, dynamic>? raw;

  LoginResponse({
    required this.token,
    required this.userId,
    required this.role,
    this.raw,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return LoginResponse(
      token: data['token'] ?? '',
      userId: data['user']?['_id'] ?? data['userId'] ?? '',
      role: data['user']?['role'] ?? data['role'] ?? '',
      raw: data,
    );
  }
}
