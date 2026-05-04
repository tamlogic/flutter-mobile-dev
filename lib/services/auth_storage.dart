import 'package:shared_preferences/shared_preferences.dart';

class AuthStorage {
  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('accessToken');
  }
}
