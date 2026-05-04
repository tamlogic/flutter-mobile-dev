import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

final httpClient = HttpLoggingClient();

class HttpLoggingClient extends http.BaseClient {
  HttpLoggingClient([http.Client? inner]) : _inner = inner ?? http.Client();

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final startedAt = DateTime.now();

    String requestBody = '';
    if (request is http.Request) {
      requestBody = _sanitizeBody(request.body);
    }

    _log('➡️ [HTTP] ${request.method} ${request.url}');
    _log('➡️ [HEADERS] ${_sanitizeHeaders(request.headers)}');
    if (requestBody.isNotEmpty) {
      _log('➡️ [BODY] $requestBody');
    }

    try {
      final response = await _inner.send(request);
      final bytes = await response.stream.toBytes();
      final responseBody = _sanitizeBody(utf8.decode(bytes, allowMalformed: true));
      final elapsedMs = DateTime.now().difference(startedAt).inMilliseconds;

      _log(
        '⬅️ [HTTP] ${response.statusCode} ${request.method} ${request.url} (${elapsedMs}ms)',
      );
      if (responseBody.isNotEmpty) {
        _log('⬅️ [BODY] $responseBody');
      }

      return http.StreamedResponse(
        Stream<List<int>>.fromIterable(<List<int>>[bytes]),
        response.statusCode,
        contentLength: response.contentLength,
        request: response.request,
        headers: response.headers,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
        reasonPhrase: response.reasonPhrase,
      );
    } catch (e, st) {
      _log('⛔ [HTTP ERROR] ${request.method} ${request.url}: $e');
      _log(st.toString());
      rethrow;
    }
  }

  @override
  void close() {
    _inner.close();
  }

  Map<String, String> _sanitizeHeaders(Map<String, String> headers) {
    final sanitized = Map<String, String>.from(headers);

    for (final key in sanitized.keys.toList()) {
      final lower = key.toLowerCase();
      if (lower == 'authorization' || lower == 'x-api-key') {
        sanitized[key] = '***';
      }
    }

    return sanitized;
  }

  String _sanitizeBody(String body) {
    if (body.isEmpty) return body;

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final copied = Map<String, dynamic>.from(decoded);
        for (final key in copied.keys.toList()) {
          final lower = key.toLowerCase();
          if (lower.contains('password') || lower.contains('token')) {
            copied[key] = '***';
          }
        }
        return _truncate(jsonEncode(copied));
      }
    } catch (_) {
      // Body is not JSON, keep original content.
    }

    return _truncate(body);
  }

  String _truncate(String value) {
    const maxLength = 2000;
    if (value.length <= maxLength) return value;
    return '${value.substring(0, maxLength)}...<truncated>';
  }

  void _log(String message) {
    if (kDebugMode) {
      debugPrint(message);
    }
  }
}

