import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/models/queue_track.dart';

void main() {
  group('QueueTrack', () {
    test('fromMap parses track fields', () {
      final track = QueueTrack.fromMap(<String, dynamic>{
        'id': 'q1',
        'room_id': 'room-1',
        'added_by_user_id': 'user_1',
        'provider': 'youtube',
        'provider_track_id': 'abc123',
        'title': 'Song',
        'artist': 'Artist',
        'artwork_url': 'https://img',
        'duration_ms': 180000,
        'position': 2,
        'added_at': '2026-01-01T00:00:00Z',
      });

      expect(track.id, 'q1');
      expect(track.roomId, 'room-1');
      expect(track.addedByUserId, 'user_1');
      expect(track.provider, 'youtube');
      expect(track.providerTrackId, 'abc123');
      expect(track.title, 'Song');
      expect(track.artist, 'Artist');
      expect(track.durationMs, 180000);
      expect(track.position, 2);
    });

    test('fromMap handles nulls and numeric parsing', () {
      final track = QueueTrack.fromMap(<String, dynamic>{
        'id': 'q2',
        'room_id': 'room-1',
        'added_by_user_id': 'user_1',
        'provider': null,
        'provider_track_id': 'p2',
        'title': 'Song 2',
        'artist': null,
        'artwork_url': null,
        'duration_ms': null,
        'position': '3',
        'added_at': null,
      });

      expect(track.provider, 'unknown');
      expect(track.artist, isNull);
      expect(track.durationMs, isNull);
      expect(track.position, 3);
      expect(track.addedAt, isNull);
    });
  });
}
