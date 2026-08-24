import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../dto/auth_dto.dart';
import '../../core/api_client.dart';

class AuthApi {
  final ApiClient _client;
  AuthApi(this._client);

  Future<AuthResponse> login(LoginRequest request) async {
    final res = await _client.post('/api/auth/login', body: request.toMap());
    if (kDebugMode) {
      debugPrint('[API] Login Response Body: ${res.body}');
    }
    return AuthResponse.fromMap(json.decode(res.body));
  }

  Future<AuthResponse> register(LoginRequest request) async {
    final res = await _client.post('/api/auth/register', body: request.toMap());
    return AuthResponse.fromMap(json.decode(res.body));
  }

  Future<AuthResponse> refresh(String refreshToken) async {
    final res = await _client.post('/api/auth/refresh',
        body: {'refreshToken': refreshToken});
    return AuthResponse.fromMap(json.decode(res.body));
  }

  Future<void> logout() async {
    await _client.post('/api/auth/logout');
  }
}
