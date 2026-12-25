import 'package:supabase_flutter/supabase_flutter.dart';

/// One binding = one table's Postgres Changes feed for a single room.
class RoomRealtimeBinding {
  const RoomRealtimeBinding({
    required this.table,
    required this.event,
    required this.onRow,
  });

  final String table;
  final PostgresChangeEvent event;
  final void Function(Map<String, dynamic> row) onRow;
}

/// Manages a Supabase Realtime channel scoped to one room.
///
/// Responsibilities:
/// - subscribe only while the caller holds this object,
/// - drop duplicate/stale events (reconnects can replay events),
/// - provide a single close() that removes the channel cleanly.
class RoomRealtimeChannel {
  RoomRealtimeChannel._(this._client, this._channel);

  final SupabaseClient _client;
  final RealtimeChannel _channel;
  final Map<String, Set<String>> _seenIdsByTable = <String, Set<String>>{};
  bool _closed = false;

  static RoomRealtimeChannel connect({
    required SupabaseClient client,
    required String roomId,
    required String channelName,
    required List<RoomRealtimeBinding> bindings,
    void Function(RealtimeSubscribeStatus status, Object? error)? onStatus,
  }) {
    if (roomId.isEmpty) {
      throw ArgumentError.value(roomId, 'roomId', 'roomId is required.');
    }

    final instance = RoomRealtimeChannel._(
      client,
      client.channel(channelName.isEmpty ? 'room:$roomId' : channelName),
    );

    for (final binding in bindings) {
      final seenIds = <String>{};
      instance._seenIdsByTable[binding.table] = seenIds;

      instance._channel.onPostgresChanges(
        event: binding.event,
        schema: 'public',
        table: binding.table,
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'room_id',
          value: roomId,
        ),
        callback: (payload) {
          final row = Map<String, dynamic>.from(payload.newRecord);
          final id = row['id']?.toString() ?? row['room_id']?.toString();
          // Ignore replayed/duplicate rows after a reconnect.
          if (id != null && id.isNotEmpty && !seenIds.add(id)) {
            return;
          }
          binding.onRow(row);
        },
      );
    }

    instance._channel.subscribe(onStatus);
    return instance;
  }

  /// Unsubscribes and removes the channel. Safe to call multiple times.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _client.removeChannel(_channel);
  }
}
