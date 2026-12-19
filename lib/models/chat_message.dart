class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.roomId,
    required this.senderUserId,
    required this.messageText,
    this.createdAt,
  });

  final String id;
  final String roomId;
  final String senderUserId;
  final String messageText;
  final DateTime? createdAt;

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String,
      roomId: map['room_id'] as String,
      senderUserId: map['sender_user_id'] as String,
      messageText: map['message_text'] as String? ?? '',
      createdAt: _parseDateTime(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'room_id': roomId,
      'sender_user_id': senderUserId,
      'message_text': messageText,
      'created_at': createdAt?.toUtc().toIso8601String(),
    }..removeWhere((_, value) => value == null);
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value.toUtc();
    if (value is String && value.isNotEmpty) {
      return DateTime.parse(value).toUtc();
    }
    return null;
  }
}
