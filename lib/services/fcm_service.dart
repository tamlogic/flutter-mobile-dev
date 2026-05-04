import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/notification_item.dart';

class FcmService {
  FcmService._();
  static final instance = FcmService._();

  final _controller = StreamController<NotificationItem>.broadcast();
  Stream<NotificationItem> get stream => _controller.stream;

  Future<void> init() async {
    final messaging = FirebaseMessaging.instance;

    await messaging.requestPermission();

    /// FOREGROUND
    FirebaseMessaging.onMessage.listen(_handleMessage);

    /// BACKGROUND → OPEN APP
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);

    /// TERMINATED
    final initial = await messaging.getInitialMessage();
    if (initial != null) {
      _handleMessage(initial);
    }
  }

  void _handleMessage(RemoteMessage msg) {
    final n = msg.notification;
    final data = msg.data;

    if (n == null) return;

    final props = data.isNotEmpty ? Map<String, String>.from(data) : null;

    final item = NotificationItem(
      id: DateTime.now().millisecondsSinceEpoch,
      title: n.title ?? '',
      body: n.body ?? '',
      status: 1, // unread
      topic: data['topic'],
      props: props,
      createdAt: DateTime.now(),
      isNew: true,
    );

    _controller.add(item);
  }

  void dispose() {
    _controller.close();
  }
}
