import 'package:dtos_noti_app/services/account_api.dart';
import 'package:flutter/material.dart';

class AddAccountDialog extends StatefulWidget {
  final VoidCallback? onSuccess;

  const AddAccountDialog({super.key, this.onSuccess});

  @override
  State<AddAccountDialog> createState() => _AddAccountDialogState();
}

class _AddAccountDialogState extends State<AddAccountDialog> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _groupsCtrl = TextEditingController();

  bool _loading = false;

  Future<void> _submit() async {
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text;
    final groupCodes = _groupsCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (username.isEmpty || password.isEmpty) {
      _toast('Username & password are required');
      return;
    }

    setState(() => _loading = true);

    try {
      await AccountApi().register(
        username: username,
        password: password,
        groupCodes: groupCodes,
      );

      widget.onSuccess?.call();

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _toast(e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create account'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _usernameCtrl,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _groupsCtrl,
              decoration: const InputDecoration(
                labelText: 'Group codes',
                hintText: 'ADMIN,SALE,OPS',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _groupsCtrl.dispose();
    super.dispose();
  }
}
