import 'dart:convert';
import 'package:dtos_noti_app/commons/api_config.dart';
import 'package:dtos_noti_app/services/http_logging_client.dart';
import 'package:http/http.dart' as http;
import 'auth_storage.dart';

class ApiClient {
  static Future<http.Response> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final token = await AuthStorage.getAccessToken();
    return httpClient.post(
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
