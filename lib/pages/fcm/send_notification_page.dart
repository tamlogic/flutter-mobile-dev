import 'dart:convert';
import 'package:dtos_noti_app/commons/api_config.dart';
import 'package:dtos_noti_app/services/http_logging_client.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SendTargetType { topic, group, account }

class SendNotificationPage extends StatefulWidget {
  const SendNotificationPage({super.key});

  @override
  State<SendNotificationPage> createState() => _SendNotificationPageState();
}

class _SendNotificationPageState extends State<SendNotificationPage> {
  // ================= Controllers =================
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _topicCtrl = TextEditingController();
  final _accountCtrl = TextEditingController();
  final _maxAttemptCtrl = TextEditingController(text: '3');

  // ================= State =================
  SendTargetType _targetType = SendTargetType.topic;

  List<String> _groups = [];
  String? _selectedGroup;

  List<String> _accountSuggestions = [];
  String? _selectedAccount;
  bool _accountSelected = false;

  bool _sending = false;

  // ================= Init =================
  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  // ================= Helpers =================
  Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');
    if (token == null) throw Exception('Not authenticated');

    return {
      'Content-Type': 'application/json',
      'x-api-key': ApiConfig.apiKey,
      'Authorization': 'Bearer $token',
    };
  }

  // ================= Load groups =================
  Future<void> _loadGroups() async {
    final res = await httpClient.get(
      Uri.parse('${ApiConfig.baseUrl}/api/account-groups'),
      headers: await _authHeaders(),
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      setState(() {
        _groups = data.map<String>((e) => e['code'] as String).toList();
      });
    }
  }

  // ================= Autocomplete accounts =================
  Future<void> _searchAccounts(String keyword) async {
    if (keyword.length < 2) return;

    final res = await httpClient.get(
      Uri.parse('${ApiConfig.baseUrl}/api/accounts?keyword=$keyword'),
      headers: await _authHeaders(),
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      setState(() {
        _accountSuggestions = data
            .map<String>((e) => e['username'] as String)
            .toList();
      });
    }
  }

  // ================= Submit =================
  Future<void> _submit() async {
    setState(() => _sending = true);

    final Map<String, dynamic> payload = {
      "title": _titleCtrl.text,
      "body": _bodyCtrl.text,
      "data": {},
      "maxAttempt": int.tryParse(_maxAttemptCtrl.text) ?? 3,
    };

    switch (_targetType) {
      case SendTargetType.topic:
        payload["topic"] = _topicCtrl.text.trim();
        break;

      case SendTargetType.group:
        payload["groupCodes"] = [_selectedGroup];
        break;

      case SendTargetType.account:
        payload["accountNames"] = [_selectedAccount];
        break;
    }

    final res = await httpClient.post(
      Uri.parse('${ApiConfig.baseUrl}/api/notification/jobs/enqueue'),
      headers: await _authHeaders(),
      body: jsonEncode(payload),
    );

    setState(() => _sending = false);

    if (res.statusCode >= 200 && res.statusCode < 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification job enqueued')),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(res.body)));
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _input('Title', _titleCtrl),
          _input('Body', _bodyCtrl, maxLines: 3),

          const SizedBox(height: 16),
          const Text(
            'Send Target',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          RadioListTile(
            title: const Text('Topic'),
            value: SendTargetType.topic,
            groupValue: _targetType,
            onChanged: (v) => setState(() => _targetType = v!),
          ),
          RadioListTile(
            title: const Text('Room'),
            value: SendTargetType.group,
            groupValue: _targetType,
            onChanged: (v) => setState(() => _targetType = v!),
          ),
          RadioListTile(
            title: const Text('Account'),
            value: SendTargetType.account,
            groupValue: _targetType,
            onChanged: (v) => setState(() => _targetType = v!),
          ),

          const SizedBox(height: 12),

          if (_targetType == SendTargetType.topic) _input('Topic', _topicCtrl),

          if (_targetType == SendTargetType.group)
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Room',
                border: OutlineInputBorder(),
              ),
              value: _selectedGroup,
              items: _groups
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedGroup = v),
            ),

          if (_targetType == SendTargetType.account)
            Autocomplete<String>(
              optionsBuilder: (text) {
                if (_accountSelected) {
                  return const Iterable<String>.empty();
                }
                return _accountSuggestions;
              },

              onSelected: (value) {
                _accountSelected = true;
                _selectedAccount = value;
                _accountCtrl.text = value;
                FocusScope.of(context).unfocus();
              },

              fieldViewBuilder: (context, controller, focusNode, _) {
                _accountCtrl.text = controller.text;

                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    labelText: 'Account Name',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) {
                    _accountSelected = false;
                    if (v.length >= 2) {
                      _searchAccounts(v);
                    }
                  },
                );
              },
            ),

          const SizedBox(height: 16),
          _input(
            'Max attempt',
            _maxAttemptCtrl,
            keyboardType: TextInputType.number,
          ),

          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _sending ? null : _submit,
              child: const Text('Enqueue Notification'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _input(
    String label,
    TextEditingController ctrl, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
