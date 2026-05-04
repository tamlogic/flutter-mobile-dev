import 'dart:async';
import 'package:dtos_noti_app/commons/app_helpers.dart';
import 'package:dtos_noti_app/models/notification_item.dart';
import 'package:dtos_noti_app/services/fcm_service.dart';
import 'package:dtos_noti_app/services/notification_api.dart';
import 'package:flutter/material.dart';

class NotificationHistoryPage extends StatefulWidget {
  const NotificationHistoryPage({super.key});

  @override
  State<NotificationHistoryPage> createState() =>
      _NotificationHistoryPageState();
}

class _NotificationHistoryPageState extends State<NotificationHistoryPage> {
  final _api = NotificationApi();
  final _listKey = GlobalKey<AnimatedListState>();

  final List<NotificationItem> _items = [];
  final Set<int> _ids = {};

  bool _loading = true;
  StreamSubscription<NotificationItem>? _fcmSub;

  @override
  void initState() {
    super.initState();
    _init();

    /// Listen realtime FCM
    _fcmSub = FcmService.instance.stream.listen(_onRealtimeMessage);
  }

  @override
  void dispose() {
    _fcmSub?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    await _loadInitial();
    await _loadLatest();
  }

  /// ===============================
  /// LOAD FIRST PAGE
  /// ===============================
  Future<void> _loadInitial() async {
    final data = await _api.getPage(1, 20);

    setState(() {
      _items.addAll(data);
      for (final x in data) {
        _ids.add(x.id);
      }
      _loading = false;
    });
  }

  /// ===============================
  /// LOAD LATEST (APP BACKGROUND)
  /// ===============================
  Future<void> _loadLatest() async {
    if (_items.isEmpty) return;

    final afterId = _items.first.id;
    final data = await _api.getLatest(afterId);

    for (final item in data.reversed) {
      _insertTop(item, markNew: true);
    }
  }

  /// ===============================
  /// FCM FOREGROUND
  /// ===============================
  void _onRealtimeMessage(NotificationItem item) {
    if (_ids.contains(item.id)) return;
    _insertTop(item, markNew: true);
  }

  /// ===============================
  /// INSERT TOP + ANIMATION
  /// ===============================
  void _insertTop(NotificationItem item, {bool markNew = false}) {
    if (_ids.contains(item.id)) return;

    item.isNew = markNew;

    _items.insert(0, item);
    _ids.add(item.id);

    _listKey.currentState?.insertItem(
      0,
      duration: const Duration(milliseconds: 300),
    );

    if (markNew) {
      Future.delayed(const Duration(seconds: 60), () {
        if (!mounted) return;
        final idx = _items.indexWhere((x) => x.id == item.id);
        if (idx != -1) {
          setState(() => _items[idx].isNew = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification History')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : AnimatedList(
              key: _listKey,
              initialItemCount: _items.length,
              itemBuilder: (context, index, animation) {
                final item = _items[index];
                return SizeTransition(
                  sizeFactor: animation,
                  child: _NotificationTile(key: ValueKey(item.id), item: item),
                );
              },
            ),
    );
  }
}

/// =======================================================
/// ITEM TILE
/// =======================================================

class _NotificationTile extends StatelessWidget {
  final NotificationItem item;
  const _NotificationTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// TITLE + NEW
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (item.isNew) _badge('NEW', Colors.red),
              ],
            ),

            const SizedBox(height: 6),
            Text(item.body),

            const SizedBox(height: 8),

            /// BADGES: TOPIC + PROPS
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                /// TOPIC
                if (item.topic != null) _badge(item.topic!, Colors.blueGrey),

                /// PROPS (each key/value = one badge)
                if (item.props != null)
                  ...item.props!.entries.map(
                    (e) => _badge('${e.key}: ${e.value}', _propColor(e.key)),
                  ),
              ],
            ),

            const SizedBox(height: 6),
            Text(
              AppHelper.formatDate(item.createdAt),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  /// Color per prop key (optional but very readable)
  Color _propColor(String key) {
    switch (key) {
      case 'orderId':
        return Colors.teal;
      case 'action':
        return Colors.orange;
      case 'priority':
        return Colors.red;
      default:
        return Colors.deepPurple;
    }
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
