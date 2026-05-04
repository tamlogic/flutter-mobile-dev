import 'dart:convert';
import 'package:dtos_noti_app/commons/api_config.dart';
import 'package:dtos_noti_app/services/http_logging_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountApi {
  /// ================================
  /// Internal helper
  /// ================================
  Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');

    if (token == null) {
      throw Exception('Not authenticated');
    }

    return {
      'Content-Type': 'application/json',
      'x-api-key': ApiConfig.apiKey,
      'Authorization': 'Bearer $token',
    };
  }

  /// ==================================================
  /// POST /api/accounts/register
  /// ==================================================
  Future<void> register({
    required String username,
    required String password,
    List<String> groupCodes = const [],
  }) async {
    final res = await httpClient.post(
      Uri.parse('${ApiConfig.baseUrl}/api/accounts'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'username': username,
        'password': password,
        'groupCodes': groupCodes,
      }),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Register failed (${res.statusCode}): ${res.body}');
    }
  }

  /// ==================================================
  /// GET /api/accounts/search
  /// ==================================================
  Future<List<AccountLookupDto>> search({
    String? keyword,
    int limit = 10,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/api/accounts'
      '?keyword=${keyword ?? ''}&limit=$limit',
    );

    final res = await httpClient.get(uri, headers: await _authHeaders());

    if (res.statusCode != 200) {
      throw Exception('Search failed (${res.statusCode}): ${res.body}');
    }

    final List data = jsonDecode(res.body);
    return data.map((e) => AccountLookupDto.fromJson(e)).toList();
  }
}

/// ================================
/// DTO
/// ================================
class AccountLookupDto {
  final int id;
  final String username;
  final List<String> groupCodes;

  AccountLookupDto({
    required this.id,
    required this.username,
    required this.groupCodes,
  });

  factory AccountLookupDto.fromJson(Map<String, dynamic> json) {
    return AccountLookupDto(
      id: json['id'],
      username: json['username'],
      groupCodes: List<String>.from(json['groupCodes']),
    );
  }
}
