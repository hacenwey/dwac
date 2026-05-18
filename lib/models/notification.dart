enum NotifKind { requestCreated, responseReceived, responseValidated, info }

extension NotifKindX on NotifKind {
  String get value => name;
  static NotifKind fromString(String? v) {
    switch (v) {
      case 'requestCreated': return NotifKind.requestCreated;
      case 'responseReceived': return NotifKind.responseReceived;
      case 'responseValidated': return NotifKind.responseValidated;
      case 'info':
      default: return NotifKind.info;
    }
  }
}

class AppNotification {
  final String id;
  final String userId;
  final NotifKind kind;
  final String title;
  final String body;
  final String? linkRequestId;
  final bool read;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.kind,
    required this.title,
    required this.body,
    this.linkRequestId,
    this.read = false,
    required this.createdAt,
  });

  AppNotification markRead() => AppNotification(
        id: id,
        userId: userId,
        kind: kind,
        title: title,
        body: body,
        linkRequestId: linkRequestId,
        read: true,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'kind': kind.value,
        'title': title,
        'body': body,
        'linkRequestId': linkRequestId,
        'read': read,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as String,
        userId: j['userId'] as String,
        kind: NotifKindX.fromString(j['kind'] as String?),
        title: j['title'] as String,
        body: j['body'] as String,
        linkRequestId: j['linkRequestId'] as String?,
        read: j['read'] as bool? ?? false,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
