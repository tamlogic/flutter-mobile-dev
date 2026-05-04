import 'dart:convert';
import 'package:dtos_noti_app/commons/api_config.dart';
import 'package:dtos_noti_app/models/notification_item.dart';
import 'package:dtos_noti_app/services/http_logging_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationApi {
  /// ================================
  /// AUTH HEADER
  /// ================================
  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');

    if (token == null) {
      throw Exception('Not authenticated');
    }

    return {
      'x-api-key': ApiConfig.apiKey,
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };
  }

  /// ==================================================
  /// GET /api/notification/messages
  /// Paging history
  /// ==================================================
  Future<List<NotificationItem>> getPage(int page, int size) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/api/notification/messages'
      '?page=$page&size=$size',
    );

    final res = await httpClient.get(uri, headers: await _headers());

    if (res.statusCode != 200) {
      throw Exception('Get messages failed (${res.statusCode}): ${res.body}');
    }

    final json = jsonDecode(res.body);
    final List items = json['items'];

    return items.map((e) => NotificationItem.fromJson(e)).toList();
  }

  /// ==================================================
  /// GET /api/notification/latest
  /// Get newest messages after lastId
  /// ==================================================
  Future<List<NotificationItem>> getLatest(int afterId) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/api/notification/latest'
      '?afterId=$afterId',
    );

    final res = await httpClient.get(uri, headers: await _headers());

    if (res.statusCode != 200) {
      throw Exception('Get latest failed (${res.statusCode}): ${res.body}');
    }

    final List data = jsonDecode(res.body);

    return data.map((e) => NotificationItem.fromJson(e)).toList();
  }
}
