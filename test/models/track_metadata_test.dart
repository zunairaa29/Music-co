import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/models/track_metadata.dart';

void main() {
  group('TrackMetadata', () {
    test('fromMap reads backend fields', () {
      final track = TrackMetadata.fromMap(<String, dynamic>{
        'provider': 'youtube_music',
        'provider_track_id': 'abc123',
        'title': 'Song',
        'artist': 'Artist',
        'artwork_url': 'https://img',
        'duration_ms': 222000,
      });

      expect(track.provider, 'youtube_music');
      expect(track.providerTrackId, 'abc123');
      expect(track.title, 'Song');
      expect(track.artist, 'Artist');
      expect(track.artworkUrl, 'https://img');
      expect(track.durationMs, 222000);
    });

    test('fromMap falls back to id and handles missing values', () {
      final track = TrackMetadata.fromMap(<String, dynamic>{
        'id': 'xyz',
        'title': 'Song 2',
      });

      expect(track.providerTrackId, 'xyz');
      expect(track.artist, 'Unknown artist');
      expect(track.artworkUrl, isNull);
      expect(track.durationMs, isNull);
      expect(track.provider, 'youtube_music');
    });

    test('toQueuePayload maps to room_queue columns', () {
      const track = TrackMetadata(
        providerTrackId: 'abc123',
        title: 'Song',
        artist: 'Artist',
      );
      final payload = track.toQueuePayload(
        roomId: 'room-1',
        addedByUserId: 'user-1',
        position: 2,
      );

      expect(payload['room_id'], 'room-1');
      expect(payload['added_by_user_id'], 'user-1');
      expect(payload['provider'], 'youtube_music');
      expect(payload['provider_track_id'], 'abc123');
      expect(payload['position'], 2);
    });
  });
}
