import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jugnu/features/search/services/yt_music_metadata_service.dart';
import 'package:jugnu/models/app_exception.dart';

void main() {
  group('YtMusicMetadataService', () {
    test('parses /search JSON into tracks', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/search');
        expect(request.url.queryParameters['q'], 'neon');
        expect(request.url.queryParameters['limit'], '5');
        return http.Response(
          jsonEncode({
            'query': 'neon',
            'count': 1,
            'tracks': [
              {
                'provider': 'youtube_music',
                'provider_track_id': 'vid1',
                'title': 'Neon Song',
                'artist': 'Artist',
                'duration_ms': 200000,
              },
            ],
          }),
          200,
        );
      });

      final service = YtMusicMetadataService(
        client: client,
        baseUrl: 'http://localhost:8000',
      );
      final tracks = await service.searchTracks('neon', limit: 5);

      expect(tracks, hasLength(1));
      expect(tracks.first.providerTrackId, 'vid1');
      expect(tracks.first.title, 'Neon Song');
      service.dispose();
    });

    test('rejects empty query', () async {
      final service = YtMusicMetadataService(
        client: MockClient((_) async => http.Response('{}', 200)),
        baseUrl: 'http://localhost:8000',
      );
      expect(
        () => service.searchTracks('  '),
        throwsA(isA<ValidationException>()),
      );
      service.dispose();
    });

    test('maps non-200 to AppException', () async {
      final service = YtMusicMetadataService(
        client: MockClient((_) async => http.Response('oops', 503)),
        baseUrl: 'http://localhost:8000',
      );
      expect(service.searchTracks('song'), throwsA(isA<AppException>()));
      service.dispose();
    });
  });
}
