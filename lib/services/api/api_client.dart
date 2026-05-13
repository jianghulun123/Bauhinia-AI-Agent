// DEV-ONLY: Go Core HTTP 兼容层。
// 所有功能页面已切换为本地 Dart Service，此文件仅保留用于开发调试。
// 生产构建不再依赖 127.0.0.1:9527 的 Go Core 服务。

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  static const String _defaultHost = '127.0.0.1';
  static const int _defaultPort = 9527;

  final String baseUrl;
  final http.Client _client;

  ApiClient({String? host, int? port, http.Client? client})
      : baseUrl = 'http://${host ?? _defaultHost}:${port ?? _defaultPort}',
        _client = client ?? http.Client();

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final resp = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 30));
    return _handleResponse(resp);
  }

  Future<dynamic> post(
    String path, {
    dynamic body,
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final resp = await _client
        .post(uri, headers: _headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 60));
    return _handleResponse(resp);
  }

  Future<dynamic> put(String path, {dynamic body}) async {
    final uri = Uri.parse('$baseUrl$path');
    final resp = await _client
        .put(uri, headers: _headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 30));
    return _handleResponse(resp);
  }

  Future<dynamic> delete(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final resp = await _client
        .delete(uri, headers: _headers)
        .timeout(const Duration(seconds: 30));
    return _handleResponse(resp);
  }

  Map<String, String> get _headers => {
        HttpHeaders.contentTypeHeader: 'application/json',
        HttpHeaders.acceptHeader: 'application/json',
      };

  dynamic _handleResponse(http.Response resp) {
    final body =
        resp.body.trim().isEmpty ? <String, dynamic>{} : _decodeBody(resp.body);
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      return body;
    }
    final error = body['error'] as String? ??
        body['message'] as String? ??
        'Unknown error';
    throw ApiException(resp.statusCode, error);
  }

  Map<String, dynamic> _decodeBody(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return {'data': decoded};
    } catch (_) {
      return {'message': body};
    }
  }

  void dispose() => _client.close();
}
