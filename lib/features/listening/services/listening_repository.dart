import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/room_realtime_channel.dart';
import '../../../models/app_exception.dart';
import '../../../models/listening_state.dart';

/// Shared playback state for a room.
///
/// Decision (Phase 7): ALL active room members may update playback.
/// To avoid clients overwriting each other, writes are last-write-wins using
/// updated_at; clients should re-read state before applying local changes.
class ListeningRepository {
  ListeningRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static String? validatePositionMs(int positionMs) {
    if (positionMs < 0) return 'Position cannot be negative.';
    return null;
  }

  Future<ListeningState?> getState(String roomId) async {
    if (roomId.isEmpty) {
      throw const ValidationException('roomId is required.');
    }
    try {
      final row = await _client
          .from('listening_state')
          .select()
          .eq('room_id', roomId)
          .maybeSingle();
      if (row == null) return null;
      return ListeningState.fromMap(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      throw AppException(
        'Failed to load listening state.',
        code: e.code,
        cause: e,
      );
    }
  }

  /// Creates or replaces the single listening-state row for a room.
  Future<ListeningState> updateState({
    required String roomId,
    required String updatedByUserId,
    required int positionMs,
    required bool isPlaying,
    String? currentQueueItemId,
    String? currentTrackId,
  }) async {
    final positionError = validatePositionMs(positionMs);
    if (positionError != null) throw ValidationException(positionError);
    if (roomId.isEmpty) {
      throw const ValidationException('roomId is required.');
    }
    if (updatedByUserId.isEmpty) {
      throw const ValidationException('updatedByUserId is required.');
    }

    final payload = <String, dynamic>{
      'room_id': roomId,
      'updated_by_user_id': updatedByUserId,
      'position_ms': positionMs,
      'is_playing': isPlaying,
      'current_queue_item_id': currentQueueItemId,
      'current_track_id': currentTrackId,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }..removeWhere((_, value) => value == null);

    try {
      final row = await _client
          .from('listening_state')
          .upsert(payload, onConflict: 'room_id')
          .select()
          .single();
      return ListeningState.fromMap(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      throw AppException(
        'Failed to update listening state.',
        code: e.code,
        cause: e,
      );
    }
  }

  /// Subscribe to the shared state. Call close() on leave/dispose.
  RoomRealtimeChannel subscribeToState({
    required String roomId,
    required void Function(ListeningState state) onState,
    void Function(RealtimeSubscribeStatus status, Object? error)? onStatus,
  }) {
    return RoomRealtimeChannel.connect(
      client: _client,
      roomId: roomId,
      channelName: 'room:$roomId:listening',
      onStatus: onStatus,
      bindings: [
        RoomRealtimeBinding(
          table: 'listening_state',
          event: PostgresChangeEvent.all,
          onRow: (row) => onState(ListeningState.fromMap(row)),
        ),
      ],
    );
  }
}
