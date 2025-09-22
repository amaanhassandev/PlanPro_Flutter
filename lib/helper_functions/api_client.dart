import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

extension ApiClientMultipart on ApiClient {
  /// Multipart POST
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    Map<String, String>? fields,
    Map<String, String>? files, // fieldName -> filePath
    Map<String, String>? headers,
    Map<String, dynamic>? query,
  }) async {
    final uri = _uri(path, query);
    final req = http.MultipartRequest('POST', uri);

    // Merge headers (do NOT set JSON content-type here; MultipartRequest handles it)
    final h = _headers(headers)..remove('Content-Type');
    req.headers.addAll(h);

    // Text fields
    (fields ?? {}).forEach((k, v) {
      req.fields[k] = v;
    });

    // Files
    for (final e in (files ?? {}).entries) {
      final filePath = e.value;
      final file = File(filePath);
      if (await file.exists()) {
        req.files.add(await http.MultipartFile.fromPath(e.key, file.path));
      }
    }

    final streamed = await req.send().timeout(timeout);
    final res = await http.Response.fromStream(streamed);
    return _decode(res);
  }
}

class ApiClient {
  final http.Client _client;
  final Duration timeout;

  ApiClient({http.Client? client, this.timeout = const Duration(seconds: 12)})
      : _client = client ?? http.Client();

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = ApiConfig.baseUrl; // one source of truth
    final u = Uri.parse(base + path);
    if (query == null || query.isEmpty) return u;
    // Convert dynamic values to String for query params
    final qp = <String, String>{
      for (final e in query.entries)
        if (e.value != null) e.key: e.value.toString()
    };
    return u.replace(queryParameters: qp);
  }

  Map<String, String> _headers([Map<String, String>? extra]) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        ...?extra,
      };

  Map<String, dynamic> _decode(http.Response r) {
    dynamic body;
    try {
      body = r.body.isNotEmpty ? jsonDecode(r.body) : {};
    } catch (_) {
      body = {
        'ok': false,
        'error': {'message': 'Invalid JSON'}
      };
    }
    if (r.statusCode >= 200 && r.statusCode < 300) {
      return (body is Map<String, dynamic>) ? body : {'data': body};
    }
    final msg = (body is Map &&
            body['error'] is Map &&
            body['error']['message'] is String)
        ? body['error']['message'] as String
        : 'HTTP ${r.statusCode}';
    throw ApiException(r.statusCode, msg);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) async {
    final res = await _client
        .get(_uri(path, query), headers: _headers(headers))
        .timeout(timeout);
    return _decode(res);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) async {
    final res = await _client
        .post(_uri(path, query),
            headers: _headers(headers), body: jsonEncode(body ?? {}))
        .timeout(timeout);
    return _decode(res);
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) async {
    final res = await _client
        .put(_uri(path, query),
            headers: _headers(headers), body: jsonEncode(body ?? {}))
        .timeout(timeout);
    return _decode(res);
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) async {
    final res = await _client
        .delete(_uri(path, query), headers: _headers(headers))
        .timeout(timeout);
    return _decode(res);
  }
}
