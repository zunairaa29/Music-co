/// Track metadata returned by the ytmusicapi Python prototype backend.
/// No audio URL / no commercial streaming - metadata only.
class TrackMetadata {
  const TrackMetadata({
    required this.providerTrackId,
    required this.title,
    required this.artist,
    this.artworkUrl,
    this.durationMs,
    this.provider = 'youtube_music',
  });

  final String providerTrackId;
  final String title;
  final String artist;
  final String? artworkUrl;
  final int? durationMs;
  final String provider;

  factory TrackMetadata.fromMap(Map<String, dynamic> map) {
    final id = (map['provider_track_id'] ?? map['id'] ?? '').toString();
    return TrackMetadata(
      providerTrackId: id,
      title: (map['title'] ?? '').toString(),
      artist: (map['artist'] ?? 'Unknown artist').toString(),
      artworkUrl: map['artwork_url'] as String?,
      durationMs: _parseInt(map['duration_ms']),
      provider: (map['provider'] ?? 'youtube_music').toString(),
    );
  }

  Map<String, dynamic> toQueuePayload({
    required String roomId,
    required String addedByUserId,
    required int position,
  }) {
    return <String, dynamic>{
      'room_id': roomId,
      'added_by_user_id': addedByUserId,
      'provider': provider,
      'provider_track_id': providerTrackId,
      'title': title,
      'artist': artist,
      'artwork_url': artworkUrl,
      'duration_ms': durationMs,
      'position': position,
    }..removeWhere((_, value) => value == null);
  }

  static int? _parseInt(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String && value.isNotEmpty) return int.tryParse(value);
    return null;
  }
}
