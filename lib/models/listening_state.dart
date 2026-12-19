class ListeningState {
  const ListeningState({
    required this.roomId,
    this.currentQueueItemId,
    this.currentTrackId,
    required this.positionMs,
    required this.isPlaying,
    required this.updatedByUserId,
    this.updatedAt,
  });

  final String roomId;
  final String? currentQueueItemId;
  final String? currentTrackId;
  final int positionMs;
  final bool isPlaying;
  final String updatedByUserId;
  final DateTime? updatedAt;

  factory ListeningState.fromMap(Map<String, dynamic> map) {
    return ListeningState(
      roomId: map['room_id'] as String,
      currentQueueItemId: map['current_queue_item_id'] as String?,
      currentTrackId: map['current_track_id'] as String?,
      positionMs: _parseInt(map['position_ms']) ?? 0,
      isPlaying: map['is_playing'] as bool? ?? false,
      updatedByUserId: map['updated_by_user_id'] as String,
      updatedAt: _parseDateTime(map['updated_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'room_id': roomId,
      'current_queue_item_id': currentQueueItemId,
      'current_track_id': currentTrackId,
      'position_ms': positionMs,
      'is_playing': isPlaying,
      'updated_by_user_id': updatedByUserId,
      'updated_at': updatedAt?.toUtc().toIso8601String(),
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
