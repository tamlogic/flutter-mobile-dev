import 'dart:convert';
import 'package:dtos_noti_app/commons/api_config.dart';
import 'package:dtos_noti_app/commons/app_assets.dart';
import 'package:dtos_noti_app/services/http_logging_client.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameCtrl = TextEditingController();
  // final _passwordCtrl = TextEditingController();

  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    const url = '${ApiConfig.baseUrl}/auth/login';

    try {
      // ✅ LẤY FCM TOKEN NGAY TẠI ĐÂY
      final fcmToken = await FirebaseMessaging.instance.getToken();

      final res = await httpClient.post(
        Uri.parse(url),
        headers: {
          'x-api-key': ApiConfig.apiKey,
          'Content-Type': 'application/json',
          'accept': '*/*',
        },
        body: jsonEncode({
          "username": _usernameCtrl.text.trim(),
          "password": ApiConfig.passwordUrl,
          "ipAddress": "",
          "userAgent": "",
          "device": "mobile",
          "fcmToken": fcmToken, // ✅ luôn có hoặc null hợp lệ
        }),
      );

      if (res.statusCode != 200) {
        setState(() => _error = res.statusCode.toString());
        throw Exception('Login failed (${res.statusCode})');
      }

      final json = jsonDecode(res.body);
      final accessToken = json['accessToken'];

      if (accessToken == null) {
        throw Exception('Missing accessToken');
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('accessToken', accessToken);

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    // _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // ===== LOGO =====
              Image.asset(AppAssets.logo, width: 80),

              const Text(
                'DTOS Notification',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 32),

              // ===== USERNAME =====
              TextField(
                controller: _usernameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              // // ===== PASSWORD =====
              // TextField(
              //   controller: _passwordCtrl,
              //   obscureText: true,
              //   decoration: const InputDecoration(
              //     labelText: 'Password',
              //     border: OutlineInputBorder(),
              //   ),
              // ),

              // const SizedBox(height: 24),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),

              // ===== LOGIN BUTTON =====
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Đăng nhập'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
