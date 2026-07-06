class NotificationItem {
  final String id;
  final String? issueId;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool unread;

  const NotificationItem({
    required this.id,
    required this.issueId,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.unread,
  });

  NotificationItem copyWith({bool? unread}) {
    return NotificationItem(
      id: id,
      issueId: issueId,
      title: title,
      body: body,
      timestamp: timestamp,
      unread: unread ?? this.unread,
    );
  }

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as String,
      issueId: json['issueId'] as String?,
      title: json['title'] as String,
      body: json['body'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      unread: json['unread'] as bool,
    );
  }
}
