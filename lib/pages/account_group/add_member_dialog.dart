import 'package:dtos_noti_app/models/account_group_dto.dart';
import 'package:dtos_noti_app/services/account_group_api.dart';
import 'package:flutter/material.dart';

class AddMemberDialog extends StatefulWidget {
  final List<AccountGroupDto> groups;
  final String? presetCode;

  const AddMemberDialog({super.key, required this.groups, this.presetCode});

  @override
  State<AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<AddMemberDialog> {
  final _accountCtrl = TextEditingController();
  final _api = AccountGroupApi();
  String? _groupCode;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _groupCode =
        widget.presetCode ??
        (widget.groups.isNotEmpty ? widget.groups.first.code : null);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Member to Room'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _accountCtrl,
            decoration: const InputDecoration(labelText: 'Account Name'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _groupCode,
            items: widget.groups
                .map(
                  (g) => DropdownMenuItem(
                    value: g.code,
                    child: Text('${g.name} (${g.code})'),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _groupCode = v),
            decoration: const InputDecoration(labelText: 'Room'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _loading
              ? null
              : () async {
                  if (_groupCode == null || _accountCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Account name and group are required'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  try {
                    setState(() => _loading = true);

                    await _api.addMember(
                      accountName: _accountCtrl.text.trim(),
                      groupCode: _groupCode!,
                    );

                    if (!mounted) return;

                    Navigator.pop(context, true); // ✅ QUAN TRỌNG
                  } catch (e) {
                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: Colors.red,
                      ),
                    );
                  } finally {
                    if (mounted) {
                      setState(() => _loading = false);
                    }
                  }
                },
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Add'),
        ),
      ],
    );
  }
}
