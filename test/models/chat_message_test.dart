import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/models/chat_message.dart';

void main() {
  group('ChatMessage', () {
    test('fromMap parses message fields', () {
      final message = ChatMessage.fromMap(<String, dynamic>{
        'id': 'msg1',
        'room_id': 'room-1',
        'sender_user_id': 'user_1',
        'message_text': 'hello',
        'created_at': '2026-01-01T00:00:00Z',
      });

      expect(message.id, 'msg1');
      expect(message.roomId, 'room-1');
      expect(message.senderUserId, 'user_1');
      expect(message.messageText, 'hello');
      expect(message.createdAt, DateTime.parse('2026-01-01T00:00:00Z').toUtc());
    });

    test('fromMap handles missing text and null date', () {
      final message = ChatMessage.fromMap(<String, dynamic>{
        'id': 'msg2',
        'room_id': 'room-1',
        'sender_user_id': 'user_2',
        'message_text': null,
        'created_at': null,
      });

      expect(message.messageText, '');
      expect(message.createdAt, isNull);
    });
  });
}
