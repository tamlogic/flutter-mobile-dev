import 'package:flutter/material.dart';
import '../shell/home_shell.dart';

class AppDrawer extends StatelessWidget {
  final AppMenu current;
  final ValueChanged<AppMenu> onSelect;

  const AppDrawer({super.key, required this.current, required this.onSelect});

  Widget _item(BuildContext ctx, IconData icon, String label, AppMenu menu) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: current == menu,
      onTap: () => onSelect(menu),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text(
              'DTOS Notification',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
          _item(context, Icons.dashboard, 'Dashboard', AppMenu.dashboard),
          _item(context, Icons.send, 'Send Notification', AppMenu.send),
          // _item(context, Icons.list, 'Jobs', AppMenu.jobs),
          _item(context, Icons.person, 'Accounts', AppMenu.accounts),
          _item(context, Icons.group, 'Groups', AppMenu.groups),
        ],
      ),
    );
  }
}
