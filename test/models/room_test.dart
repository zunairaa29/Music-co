import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/models/room.dart';

void main() {
  group('Room', () {
    test('fromMap parses room fields and status', () {
      final room = Room.fromMap(<String, dynamic>{
        'id': 'room-1',
        'code': 'ABCD12',
        'host_user_id': 'user_1',
        'name': 'Late Night',
        'status': 'active',
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-01-01T01:00:00Z',
        'ended_at': null,
      });

      expect(room.id, 'room-1');
      expect(room.code, 'ABCD12');
      expect(room.hostUserId, 'user_1');
      expect(room.name, 'Late Night');
      expect(room.status, RoomStatus.active);
      expect(room.endedAt, isNull);
    });

    test('unknown status falls back to waiting', () {
      final room = Room.fromMap(<String, dynamic>{
        'id': 'room-1',
        'code': 'ABCD12',
        'host_user_id': 'user_1',
        'status': 'weird',
      });

      expect(room.status, RoomStatus.waiting);
    });
  });
}
