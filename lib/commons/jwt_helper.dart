import 'dart:convert';

class JwtHelper {
  static String? getUsername(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );

      final json = jsonDecode(payload);

      // ASP.NET standard claims
      return json['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name'] ??
          json['name'] ??
          json['preferred_username'] ??
          json['username'] ??
          json['sub'];
    } catch (e) {
      return null;
    }
  }
}
