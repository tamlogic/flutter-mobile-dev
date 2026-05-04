import 'package:dtos_noti_app/models/account_group_dto.dart';
import 'package:dtos_noti_app/services/account_api.dart';
import 'package:dtos_noti_app/services/account_group_api.dart';
import 'package:flutter/material.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _searchCtrl = TextEditingController();

  final _accountApi = AccountApi();
  final _groupApi = AccountGroupApi();

  List<AccountLookupDto> _accounts = [];
  List<AccountGroupDto> _groups = [];

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadGroups();
    _search();
  }

  Future<void> _loadGroups() async {
    final data = await _groupApi.getGroups();
    setState(() => _groups = data);
  }

  Future<void> _search() async {
    setState(() => _loading = true);
    try {
      final data = await _accountApi.search(keyword: _searchCtrl.text);
      setState(() => _accounts = data);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _openCreateDialog() {
    showDialog(
      context: context,
      builder: (_) => _CreateAccountDialog(groups: _groups, onSuccess: _search),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _openCreateDialog),
        ],
      ),
      body: Column(
        children: [
          _buildSearch(),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search username',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _search(),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(onPressed: _search, child: const Text('Search')),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_accounts.isEmpty) {
      return const Center(child: Text('No accounts'));
    }

    return ListView.separated(
      itemCount: _accounts.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final acc = _accounts[i];

        return ListTile(
          leading: const Icon(Icons.person),
          title: Text(
            acc.username,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text('ID: ${acc.id}', style: const TextStyle(fontSize: 12)),

              if (acc.groupCodes.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: -8,
                  children: acc.groupCodes.map((g) {
                    return Chip(
                      label: Text(
                        g,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      backgroundColor: Colors.blue.shade50,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }
}

/// =======================================================
/// CREATE ACCOUNT DIALOG (WITH GROUP DROPDOWN MULTI SELECT)
/// =======================================================
class _CreateAccountDialog extends StatefulWidget {
  final List<AccountGroupDto> groups;
  final VoidCallback onSuccess;

  const _CreateAccountDialog({required this.groups, required this.onSuccess});

  @override
  State<_CreateAccountDialog> createState() => _CreateAccountDialogState();
}

class _CreateAccountDialogState extends State<_CreateAccountDialog> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  final _accountApi = AccountApi();

  final Set<String> _selectedGroupCodes = {};

  bool _loading = false;

  Future<void> _submit() async {
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (username.isEmpty || password.isEmpty) {
      _toast('Username and password are required');
      return;
    }

    setState(() => _loading = true);

    try {
      await _accountApi.register(
        username: username,
        password: password,
        groupCodes: _selectedGroupCodes.toList(),
      );

      widget.onSuccess();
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
        width: 420,
        child: SingleChildScrollView(
          child: Column(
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
              const SizedBox(height: 12),
              _buildGroupDropdown(),
            ],
          ),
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

  Widget _buildGroupDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Groups', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          children: widget.groups.map((g) {
            final selected = _selectedGroupCodes.contains(g.code);
            return FilterChip(
              label: Text(g.code),
              selected: selected,
              onSelected: (v) {
                setState(() {
                  if (v) {
                    _selectedGroupCodes.add(g.code);
                  } else {
                    _selectedGroupCodes.remove(g.code);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }
}
