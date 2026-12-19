class QueueTrack {
  const QueueTrack({
    required this.id,
    required this.roomId,
    required this.addedByUserId,
    required this.provider,
    required this.providerTrackId,
    required this.title,
    this.artist,
    this.artworkUrl,
    this.durationMs,
    required this.position,
    this.addedAt,
  });

  final String id;
  final String roomId;
  final String addedByUserId;
  final String provider;
  final String providerTrackId;
  final String title;
  final String? artist;
  final String? artworkUrl;
  final int? durationMs;
  final int position;
  final DateTime? addedAt;

  factory QueueTrack.fromMap(Map<String, dynamic> map) {
    return QueueTrack(
      id: map['id'] as String,
      roomId: map['room_id'] as String,
      addedByUserId: map['added_by_user_id'] as String,
      provider: map['provider'] as String? ?? 'unknown',
      providerTrackId: map['provider_track_id'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String?,
      artworkUrl: map['artwork_url'] as String?,
      durationMs: _parseInt(map['duration_ms']),
      position: _parseInt(map['position']) ?? 0,
      addedAt: _parseDateTime(map['added_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'room_id': roomId,
      'added_by_user_id': addedByUserId,
      'provider': provider,
      'provider_track_id': providerTrackId,
      'title': title,
      'artist': artist,
      'artwork_url': artworkUrl,
      'duration_ms': durationMs,
      'position': position,
      'added_at': addedAt?.toUtc().toIso8601String(),
    }..removeWhere((_, value) => value == null);
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value.toUtc();
    if (value is String && value.isNotEmpty) {
      return DateTime.parse(value).toUtc();
    }
    return null;
  }

  static int? _parseInt(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String && value.isNotEmpty) return int.parse(value);
    return null;
  }
}
