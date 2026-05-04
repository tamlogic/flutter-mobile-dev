import 'package:dtos_noti_app/models/account_group_dto.dart';
import 'package:dtos_noti_app/services/account_group_api.dart';
import 'package:flutter/material.dart';
import 'create_group_dialog.dart';
import 'add_member_dialog.dart';

class AccountGroupPage extends StatefulWidget {
  const AccountGroupPage({super.key});

  @override
  State<AccountGroupPage> createState() => _AccountGroupPageState();
}

class _AccountGroupPageState extends State<AccountGroupPage> {
  final _api = AccountGroupApi();
  List<AccountGroupDto> _groups = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    setState(() => _loading = true);

    try {
      _groups = await _api.getGroups();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Load groups failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Group Management'),
        actions: [
          /// ===============================
          /// Create group → (optional) add member
          /// ===============================
          IconButton(
            icon: const Icon(Icons.group_add),
            onPressed: () async {
              final createdCode = await showDialog<String>(
                context: context,
                builder: (_) => const CreateGroupDialog(),
              );

              if (createdCode == null) return;

              await _loadGroups();

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Group $createdCode created'),
                  backgroundColor: Colors.green,
                  action: SnackBarAction(
                    label: 'Add member',
                    onPressed: () async {
                      final added = await showDialog<bool>(
                        context: context,
                        builder: (_) => AddMemberDialog(
                          groups: _groups,
                          presetCode: createdCode,
                        ),
                      );

                      if (added == true) {
                        await _loadGroups();
                      }
                    },
                  ),
                ),
              );
            },
          ),

          /// ===============================
          /// Add member to existing group
          /// ===============================
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () async {
              final added = await showDialog<bool>(
                context: context,
                builder: (_) => AddMemberDialog(groups: _groups),
              );

              if (added == true) {
                await _loadGroups();
              }
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _groups.length,
              itemBuilder: (_, i) {
                final g = _groups[i];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ExpansionTile(
                    title: Text('${g.name} (${g.code})'),
                    children: g.members.isEmpty
                        ? const [
                            Padding(
                              padding: EdgeInsets.all(12),
                              child: Text('No members'),
                            ),
                          ]
                        : g.members
                              .map(
                                (m) => ListTile(
                                  leading: const Icon(Icons.person),
                                  title: Text(m.username),
                                  subtitle: Text('ID: ${m.accountId}'),
                                ),
                              )
                              .toList(),
                  ),
                );
              },
            ),
    );
  }
}
