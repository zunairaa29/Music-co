import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/models/room_member.dart';

void main() {
  group('RoomMember', () {
    test('fromMap parses fields and active state', () {
      final member = RoomMember.fromMap(<String, dynamic>{
        'id': 'm1',
        'room_id': 'room-1',
        'user_id': 'user_1',
        'role': 'host',
        'joined_at': '2026-01-01T00:00:00Z',
        'left_at': null,
      });

      expect(member.id, 'm1');
      expect(member.roomId, 'room-1');
      expect(member.userId, 'user_1');
      expect(member.role, RoomMemberRole.host);
      expect(member.isActive, isTrue);
    });

    test('leftAt marks member inactive', () {
      final member = RoomMember.fromMap(<String, dynamic>{
        'id': 'm2',
        'room_id': 'room-1',
        'user_id': 'user_2',
        'role': 'member',
        'joined_at': '2026-01-01T00:00:00Z',
        'left_at': '2026-01-01T02:00:00Z',
      });

      expect(member.isActive, isFalse);
      expect(member.role, RoomMemberRole.member);
    });
  });
}
