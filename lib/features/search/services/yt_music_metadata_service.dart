import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../models/app_exception.dart';
import '../../../models/track_metadata.dart';

/// Calls the small Python ytmusicapi prototype service for track metadata.
///
/// This is metadata ONLY - no audio streaming and no YouTube Music API key.
/// Override the address for your device with:
///   --dart-define=YTMUSIC_API_BASE_URL=http://192.168.1.10:8000
/// (Android emulator default: http://10.0.2.2:8000)
class YtMusicMetadataService {
  YtMusicMetadataService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? _defaultBaseUrl;

  static const String _defaultBaseUrl = String.fromEnvironment(
    'YTMUSIC_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  final http.Client _client;
  final String _baseUrl;

  static const Duration timeout = Duration(seconds: 15);
  static const int maxLimit = 25;

  Future<List<TrackMetadata>> searchTracks(
    String query, {
    int limit = 10,
  }) async {
    if (query.trim().isEmpty) {
      throw const ValidationException('Search query is required.');
    }
    if (limit < 1 || limit > maxLimit) {
      throw ValidationException('Limit must be between 1 and $maxLimit.');
    }

    final uri = Uri.parse('$_baseUrl/search').replace(
      queryParameters: <String, String>{'q': query.trim(), 'limit': '$limit'},
    );

    late final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on Exception catch (e) {
      throw AppException(
        'Cannot reach the metadata service. Is the Python backend running?',
        cause: e,
      );
    }

    if (response.statusCode != 200) {
      throw AppException(
        'Metadata service returned ${response.statusCode}.',
        code: '${response.statusCode}',
      );
    }

    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final tracks = (body['tracks'] as List<dynamic>? ?? <dynamic>[])
          .map(
            (item) =>
                TrackMetadata.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .where((track) => track.providerTrackId.isNotEmpty)
          .toList();
      return tracks;
    } on FormatException catch (e) {
      throw AppException('Invalid response from metadata service.', cause: e);
    }
  }

  Future<bool> isServiceAvailable() async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } on Exception {
      return false;
    }
  }

  void dispose() => _client.close();
}
