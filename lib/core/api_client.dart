import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'app_config.dart';
import 'token_storage.dart';
import 'api_exception.dart';

class ApiClient {
  final TokenStorage _tokenStorage;
  http.Client? _httpClient;
  Completer<bool>? _refreshCompleter;

  ApiClient(this._tokenStorage);

  http.Client get _client {
    if (_httpClient == null) {
      // Allow self-signed TLS certificates (local LAN API over HTTPS).
      final inner = HttpClient()
        ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
      _httpClient = IOClient(inner);
    }
    return _httpClient!;
  }

  Map<String, String> get _headers {
    final token = _tokenStorage.accessToken;
    final hasToken = token != null && token.isNotEmpty;
    if (kDebugMode && hasToken) {
      try {
        final parts = token.split('.');
        if (parts.length == 3) {
          final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
          debugPrint('[API] Token Payload: $payload');
        } else {
          debugPrint('[API] Token is NOT a standard JWT (parts: ${parts.length}, start: ${token.substring(0, math.min(10, token.length))}...)');
        }
      } catch (e) {
        debugPrint('[API] Could not decode token: $e');
      }
    }
    if (kDebugMode) {
      debugPrint('[API] Auth Header: ${hasToken ? "PRESENT (len: ${token.length})" : "MISSING"}');
    }
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (hasToken) 'Authorization': 'Bearer $token',
    };
  }

  void _log(String method, String url, [int? status, String? body]) {
    if (kDebugMode) {
      debugPrint('[API] $method $url -> ${status ?? ''}');
      if (status != null && status >= 400) {
        debugPrint('[API] Error Body: $body');
      }
    }
  }

  Future<http.Response> _sendWithRetry(
    String method,
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
  }) async {
    final finalHeaders = headers ?? _headers;
    try {
      final request = http.Request(method, uri)
        ..headers.addAll(finalHeaders)
        ..body = body != null ? json.encode(body) : '';
      
      if (kDebugMode) {
        debugPrint('[API] Request Headers: ${request.headers.keys.join(", ")}');
        debugPrint('[API] Request Body: ${request.body}');
      }

      final response = await _client
          .send(request)
          .timeout(AppConfig.apiTimeout);
      final responseStream = await response.stream.bytesToString();
      return http.Response(responseStream, response.statusCode,
          headers: response.headers);
    } on TimeoutException {
      throw ApiException(message: 'Тайм-аут запроса');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Ошибка сети: ${e.toString()}');
    }
  }

  Future<http.Response> get(String path, {Map<String, String>? queryParams}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path')
        .replace(queryParameters: queryParams);
    _log('GET', uri.toString());
    var response = await _sendWithRetry('GET', uri);
    if (response.statusCode == 401 && _tokenStorage.refreshToken != null) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        response = await _sendWithRetry('GET', uri);
      }
    }
    _log('GET', uri.toString(), response.statusCode, response.body);
    _handleResponse(response);
    return response;
  }

  Future<http.Response> post(String path, {Object? body, Map<String, String>? queryParams}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path')
        .replace(queryParameters: queryParams);
    _log('POST', uri.toString());
    var response = await _sendWithRetry('POST', uri, body: body);
    if (response.statusCode == 401 && _tokenStorage.refreshToken != null) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        response = await _sendWithRetry('POST', uri, body: body);
      }
    }
    _log('POST', uri.toString(), response.statusCode, response.body);
    _handleResponse(response);
    return response;
  }

  Future<http.Response> put(String path, {Object? body, Map<String, String>? queryParams}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path')
        .replace(queryParameters: queryParams);
    _log('PUT', uri.toString());
    var response = await _sendWithRetry('PUT', uri, body: body);
    if (response.statusCode == 401 && _tokenStorage.refreshToken != null) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        response = await _sendWithRetry('PUT', uri, body: body);
      }
    }
    _log('PUT', uri.toString(), response.statusCode, response.body);
    _handleResponse(response);
    return response;
  }

  Future<http.Response> patch(String path, {Object? body, Map<String, String>? queryParams}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path')
        .replace(queryParameters: queryParams);
    _log('PATCH', uri.toString());
    var response = await _sendWithRetry('PATCH', uri, body: body);
    if (response.statusCode == 401 && _tokenStorage.refreshToken != null) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        response = await _sendWithRetry('PATCH', uri, body: body);
      }
    }
    _log('PATCH', uri.toString(), response.statusCode, response.body);
    _handleResponse(response);
    return response;
  }

  Future<http.Response> delete(String path, {Object? body, Map<String, String>? queryParams}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path')
        .replace(queryParameters: queryParams);
    _log('DELETE', uri.toString());
    var response = await _sendWithRetry('DELETE', uri, body: body);
    if (response.statusCode == 401 && _tokenStorage.refreshToken != null) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        response = await _sendWithRetry('DELETE', uri, body: body);
      }
    }
    _log('DELETE', uri.toString(), response.statusCode, response.body);
    if (response.statusCode == 200 || response.statusCode == 204) return response;
    _handleResponse(response);
    return response;
  }

  Future<http.Response> uploadFile(String path, String filePath,
      {Map<String, String>? queryParams}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path')
        .replace(queryParameters: queryParams);
    final file = await http.MultipartFile.fromPath('file', filePath);
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer ${_tokenStorage.accessToken}'
      ..files.add(file);
    _log('UPLOAD', uri.toString());
    final streamed = await _client.send(request).timeout(AppConfig.apiTimeout);
    final response = await http.Response.fromStream(streamed);
    _log('UPLOAD', uri.toString(), response.statusCode, response.body);
    _handleResponse(response);
    return response;
  }

  Future<void> replaceFile(String path, String filePath) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path');
    final file = await http.MultipartFile.fromPath('file', filePath);
    final request = http.MultipartRequest('PUT', uri)
      ..headers['Authorization'] = 'Bearer ${_tokenStorage.accessToken}'
      ..files.add(file);
    _log('REPLACE', uri.toString());
    final streamed = await _client.send(request).timeout(AppConfig.apiTimeout);
    final response = await http.Response.fromStream(streamed);
    _log('REPLACE', uri.toString(), response.statusCode, response.body);
    _handleResponse(response);
  }

  Future<String> downloadFile(String path) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path');
    _log('DOWNLOAD', uri.toString());
    final response = await _client
        .get(uri, headers: {'Authorization': 'Bearer ${_tokenStorage.accessToken}'})
        .timeout(AppConfig.apiTimeout);
    _log('DOWNLOAD', uri.toString(), response.statusCode, response.body);
    _handleResponse(response);
    return response.body;
  }

  Future<bool> _tryRefreshToken() async {
    if (_refreshCompleter != null) return _refreshCompleter!.future;
    _refreshCompleter = Completer<bool>();

    try {
      final refreshT = _tokenStorage.refreshToken;
      if (refreshT == null) {
        await _tokenStorage.clearTokens();
        _refreshCompleter!.complete(false);
        return false;
      }
      final uri = Uri.parse('${AppConfig.baseUrl}/api/auth/refresh');
      final response = await _client.post(uri,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'refreshToken': refreshT}));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await _tokenStorage.saveTokens(
          accessToken: data['accessToken'],
          refreshToken: data['refreshToken'],
        );
        _refreshCompleter!.complete(true);
        return true;
      } else {
        await _tokenStorage.clearTokens();
        _refreshCompleter!.complete(false);
        return false;
      }
    } catch (_) {
      await _tokenStorage.clearTokens();
      _refreshCompleter!.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }

  void _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw ApiException.fromResponse(response.statusCode, response.body);
  }

  void dispose() {
    _httpClient?.close();
    _httpClient = null;
  }
}
