class NotificationItem {
  final int id;
  final String title;
  final String body;
  final int status;
  final String? topic;

  /// Khớp BE: Dictionary < string, string >
  final Map<String, String>? props;

  /// Luôn dùng local time trong UI
  final DateTime createdAt;

  bool isNew;

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.status,
    required this.createdAt,
    this.topic,
    this.props,
    this.isNew = false,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      status: json['status'] as int? ?? 0,
      topic: json['topic'] as String?,
      props: json['data'] != null
          ? Map<String, String>.from(json['data'])
          : null,
      createdAt: DateTime.parse(
        json['createdAtUtc'] + 'Z',
      ).toLocal(), // UTC → local
    );
  }
}
