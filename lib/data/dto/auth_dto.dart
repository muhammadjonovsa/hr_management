import 'dart:convert';

class AuthResponse {
  final String accessToken;
  final String refreshToken;

  AuthResponse({required this.accessToken, required this.refreshToken});

  factory AuthResponse.fromJson(String source) =>
      AuthResponse.fromMap(json.decode(source));

  factory AuthResponse.fromMap(Map<String, dynamic> m) => AuthResponse(
        accessToken: m['accessToken'] as String? ?? '',
        refreshToken: m['refreshToken'] as String? ?? '',
      );
}

class LoginRequest {
  final String? fullName;
  final String email;
  final String password;

  LoginRequest({this.fullName, required this.email, required this.password});

  Map<String, dynamic> toMap() => {
        if (fullName != null) 'fullName': fullName,
        'email': email,
        'password': password,
      };
}
