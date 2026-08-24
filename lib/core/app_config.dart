import 'dart:convert';
import 'dart:io';
import 'package:http/io_client.dart';

class AppConfig {
  static const String _defaultBaseUrl = 'http://localhost:8081';
  static String baseUrl = _defaultBaseUrl;
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration refreshBuffer = Duration(minutes: 5);
  static const String configFileName = 'hr_config.json';

  /// Trims and normalizes a user-typed API address: removes surrounding
  /// whitespace and one trailing slash (e.g. `https://host/` -> `https://host`).
  /// Keeps the scheme's `//` intact so `http://` is not mangled into `http:`.
  static String normalizeUrl(String raw) {
    var value = raw.trim();
    if (value.length > 1 && value.endsWith('/') && !value.endsWith('//')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }

  /// Normalizes the address and prepends `https://` when the user typed it
  /// without a scheme (e.g. `10.64.110.57:8081` -> `https://10.64.110.57:8081`).
  static String ensureScheme(String raw) {
    final value = normalizeUrl(raw);
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    return 'https://$value';
  }

  /// Loads `baseUrl` from `hr_config.json` located next to the executable.
  /// If the file is missing or invalid, the compiled default is used.
  static Future<void> init() async {
    try {
      final exeDir = File(Platform.resolvedExecutable).parent.path;
      final file = File('$exeDir${Platform.pathSeparator}$configFileName');
      if (await file.exists()) {
        final data = json.decode(await file.readAsString());
        if (data is Map && data['baseUrl'] is String) {
          final value = ensureScheme(data['baseUrl'] as String);
          if (value.isNotEmpty) baseUrl = value;
        }
      }
    } catch (_) {
      // Keep the compiled default on any parse error.
    }
  }

  /// Saves the given `baseUrl` to `hr_config.json` next to the executable and
  /// updates the in-memory value so the next request uses it immediately.
  /// Returns `false` (without writing) if the value is not a valid URL.
  static Future<bool> save(String newBaseUrl) async {
    final value = ensureScheme(newBaseUrl);
    final uri = Uri.tryParse(value);
    if (uri == null || uri.host.isEmpty) {
      return false;
    }
    try {
      final exeDir = File(Platform.resolvedExecutable).parent.path;
      final file = File('$exeDir${Platform.pathSeparator}$configFileName');
      await file.writeAsString(json.encode({'baseUrl': value}));
      baseUrl = value;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Checks whether `url` answers an HTTP request (any status code counts,
  /// so a 404/403 still means the server is reachable). Accepts self-signed
  /// TLS certificates like the main API client. Returns the status code, or
  /// `null` if the address is unreachable.
  static Future<int?> checkReachable(String url) async {
    final value = normalizeUrl(url);
    try {
      final inner = HttpClient()
        ..badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
      final client = IOClient(inner);
      final response = await client
          .get(Uri.parse(value))
          .timeout(const Duration(seconds: 8));
      client.close();
      return response.statusCode;
    } catch (_) {
      return null;
    }
  }

  /// Finds which candidate actually works for a user-typed address.
  /// For scheme-less input it tries `https://` first, then falls back to
  /// `http://` (many LAN backends are plain HTTP, so `10.64.110.57:8081`
  /// must not be forced to HTTPS). Returns the working full URL, or `null`
  /// if none of the candidates respond. Explicit `http://`/`https://`
  /// input is tested as-is.
  static Future<String?> findReachableBaseUrl(String raw) async {
    final value = normalizeUrl(raw);
    final candidates = <String>[];
    if (value.startsWith('http://') || value.startsWith('https://')) {
      candidates.add(value);
    } else {
      candidates.add('https://$value');
      candidates.add('http://$value');
    }
    final inner = HttpClient()
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
    final client = IOClient(inner);
    for (final candidate in candidates) {
      try {
        final response = await client
            .get(Uri.parse(candidate))
            .timeout(const Duration(seconds: 6));
        if (response.statusCode > 0) {
          client.close();
          return candidate;
        }
      } catch (_) {
        // Try the next candidate (https may fail while http works).
      }
    }
    client.close();
    return null;
  }
}
