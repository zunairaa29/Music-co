import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/models/listening_state.dart';

void main() {
  group('ListeningState', () {
    test('fromMap parses listening state fields', () {
      final state = ListeningState.fromMap(<String, dynamic>{
        'room_id': 'room-1',
        'current_queue_item_id': 'q1',
        'current_track_id': 'track-1',
        'position_ms': 1200,
        'is_playing': true,
        'updated_by_user_id': 'user_1',
        'updated_at': '2026-01-01T00:00:00Z',
      });

      expect(state.roomId, 'room-1');
      expect(state.currentQueueItemId, 'q1');
      expect(state.currentTrackId, 'track-1');
      expect(state.positionMs, 1200);
      expect(state.isPlaying, isTrue);
      expect(state.updatedByUserId, 'user_1');
    });

    test('fromMap handles null/num fields', () {
      final state = ListeningState.fromMap(<String, dynamic>{
        'room_id': 'room-1',
        'current_queue_item_id': null,
        'current_track_id': null,
        'position_ms': 0.0,
        'is_playing': null,
        'updated_by_user_id': 'user_1',
        'updated_at': null,
      });

      expect(state.currentQueueItemId, isNull);
      expect(state.currentTrackId, isNull);
      expect(state.positionMs, 0);
      expect(state.isPlaying, isFalse);
      expect(state.updatedAt, isNull);
    });
  });
}
