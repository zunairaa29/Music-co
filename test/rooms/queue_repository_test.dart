import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/features/rooms/services/room_repository.dart';
import 'package:jugnu/models/queue_track.dart';

QueueTrack _track(String id, int position) => QueueTrack(
  id: id,
  roomId: 'room-1',
  addedByUserId: 'user-1',
  provider: 'youtube_music',
  providerTrackId: id,
  title: 'Track $id',
  position: position,
);

void main() {
  group('RoomRepository.nextPosition', () {
    test('empty queue starts at 0', () {
      expect(RoomRepository.nextPosition(<QueueTrack>[]), 0);
    });

    test('appends after the highest position', () {
      final tracks = <QueueTrack>[
        _track('a', 0),
        _track('b', 3),
        _track('c', 1),
      ];
      expect(RoomRepository.nextPosition(tracks), 4);
    });
  });
}
