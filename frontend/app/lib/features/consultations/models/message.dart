/// Author of a chat message within a consultation. Mirrors the backend
/// `MessageRole` enum (`USER` / `ASSISTANT`).
enum MessageRole {
  user,
  assistant;

  /// Maps the API's uppercase string; defaults to [assistant] for any
  /// unknown/absent value rather than throwing.
  static MessageRole fromApi(String? s) {
    switch (s) {
      case 'USER':
        return MessageRole.user;
      default:
        return MessageRole.assistant;
    }
  }
}

/// A single chat message belonging to a consultation. Immutable; built either
/// from the API ([Message.fromJson]) or locally as an optimistic bubble
/// ([Message.local]) while the assistant reply is in flight.
class Message {
  final String id;
  final MessageRole role;
  final String content;
  final DateTime createdAt;

  const Message({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String? ?? '',
      role: MessageRole.fromApi(json['role'] as String?),
      content: json['content'] as String? ?? '',
      createdAt: _parseDate(json['createdAt']),
    );
  }

  /// A client-only message shown immediately after the tutor taps send, before
  /// the server round-trip persists it. Carries no real id.
  factory Message.local({
    required MessageRole role,
    required String content,
    required DateTime createdAt,
  }) {
    return Message(id: '', role: role, content: content, createdAt: createdAt);
  }

  bool get isUser => role == MessageRole.user;

  static DateTime _parseDate(dynamic raw) {
    if (raw is String) {
      return DateTime.tryParse(raw) ?? DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
