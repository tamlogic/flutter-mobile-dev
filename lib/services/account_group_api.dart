import 'dart:convert';
import 'package:dtos_noti_app/commons/api_config.dart';
import 'package:dtos_noti_app/models/account_group_dto.dart';
import 'package:dtos_noti_app/services/http_logging_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountGroupApi {
  AccountGroupApi();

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
  /// GET /api/account-groups
  /// Get list groups with members
  /// ==================================================
  Future<List<AccountGroupDto>> getGroups() async {
    final res = await httpClient.get(
      Uri.parse('${ApiConfig.baseUrl}/api/account-groups'),
      headers: await _authHeaders(),
    );

    if (res.statusCode != 200) {
      throw Exception('Get groups failed (${res.statusCode}): ${res.body}');
    }

    final List<dynamic> data = jsonDecode(res.body);
    return data.map((e) => AccountGroupDto.fromJson(e)).toList();
  }

  /// ================================
  /// POST /api/account-groups
  /// Create new group
  /// ================================
  Future<void> createGroup({
    required String code,
    required String name,
    String? description,
    isActive = true,
  }) async {
    final res = await httpClient.post(
      Uri.parse('${ApiConfig.baseUrl}/api/account-groups'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'code': code,
        'name': name,
        'description': description,
        'isActive': isActive,
      }),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Create group failed (${res.statusCode}): ${res.body}');
    }
  }

  /// ==================================================
  /// POST /api/account-groups/members
  /// Add account to group (by account name)
  /// ==================================================
  Future<void> addMember({
    required String accountName,
    required String groupCode,
  }) async {
    final res = await httpClient.post(
      Uri.parse('${ApiConfig.baseUrl}/api/account-groups/members'),
      headers: {...await _authHeaders(), 'Content-Type': 'application/json'},
      body: jsonEncode({'accountName': accountName, 'groupCode': groupCode}),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Add member failed (${res.statusCode}): ${res.body}');
    }
  }
}
