import 'dart:io';

import 'package:dtos_noti_app/components/login.dart';
import 'package:dtos_noti_app/firebase_options.dart';
import 'package:dtos_noti_app/services/auth_guard.dart';
import 'package:dtos_noti_app/services/fcm_service.dart';
import 'package:dtos_noti_app/shell/home_shell.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

/// ===============================
/// FCM BACKGROUND HANDLER
/// ===============================
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// ===============================
/// HTTP OVERRIDE (DEV ONLY)
/// ===============================
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

/// ===============================
/// MAIN
/// ===============================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // DEV: allow self-signed cert
  HttpOverrides.global = MyHttpOverrides();

  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  debugPrint('now = ${DateTime.now()}');
  debugPrint('utc = ${DateTime.now().toUtc()}');

  await FcmService.instance.init();

  runApp(const MyApp());
}

/// ===============================
/// APP ROOT
/// ===============================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DTOS Notification',
      debugShowCheckedModeBanner: false,

      home: const AuthGate(),

      routes: {
        '/login': (_) => const LoginPage(),
        '/home': (_) => const HomeShell(),
      },
    );
  }
}
