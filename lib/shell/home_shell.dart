import 'package:dtos_noti_app/commons/jwt_helper.dart';
import 'package:dtos_noti_app/components/login.dart';
import 'package:dtos_noti_app/pages/account/account_page.dart';
import 'package:dtos_noti_app/pages/account_group/account_group_page.dart';
import 'package:dtos_noti_app/pages/home/home_page.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../components/app_drawer.dart';
import '../pages/fcm/send_notification_page.dart';

enum AppMenu { dashboard, send, jobs, accounts, groups }

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  AppMenu _menu = AppMenu.dashboard;

  String? _username;

  Widget _buildBody() {
    switch (_menu) {
      case AppMenu.dashboard:
        return const NotificationHistoryPage();

      case AppMenu.send:
        return const SendNotificationPage();

      case AppMenu.groups:
        return const AccountGroupPage();
      case AppMenu.accounts:
        return const AccountPage();
      default:
        return const Center(child: Text('DTOS notification (Coming soon)'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DTOS Notification'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle),
            onSelected: (value) {
              if (value == 'logout') {
                _logout();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem<String>(
                enabled: false,
                child: Text(
                  _username != null ? 'Hello, $_username' : 'Hello',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: AppDrawer(
        current: _menu,
        onSelect: (m) {
          setState(() => _menu = m);
          Navigator.pop(context);
        },
      ),
      body: _buildBody(),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');

    if (token != null) {
      setState(() {
        _username = JwtHelper.getUsername(token)?.toUpperCase();
      });
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accessToken');

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }
}
