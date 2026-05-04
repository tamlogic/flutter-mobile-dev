import 'dart:convert';
import 'package:dtos_noti_app/commons/api_config.dart';
import 'package:http/http.dart' as http;
import 'auth_storage.dart';

class ApiClient {
  static Future<http.Response> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final token = await AuthStorage.getAccessToken();
    return http.post(
      Uri.parse(ApiConfig.baseUrl + path),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': ApiConfig.apiKey,
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
  }
}
