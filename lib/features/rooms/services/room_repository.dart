import 'dart:math';

import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/app_exception.dart';
import '../../../models/queue_track.dart';
import '../../../models/room.dart';
import '../../../models/room_member.dart';

class RoomRepository {
  RoomRepository({SupabaseClient? client, Random? random})
    : _client = client ?? Supabase.instance.client,
      _random = random ?? Random();

  final SupabaseClient _client;
  final Random _random;
  static const String _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  String requireCurrentUserId(BuildContext context) {
    final auth = ClerkAuth.of(context, listen: false);
    final user = auth.user;
    if (user == null || user.id.isEmpty) {
      throw const AuthRequiredException('No signed-in Clerk user found.');
    }
    return user.id;
  }

  String generateRoomCode({int length = 6}) {
    if (length < 4 || length > 16) {
      throw const ValidationException(
        'Room code length must be between 4 and 16.',
      );
    }
    return List<String>.generate(
      length,
      (_) => _codeChars[_random.nextInt(_codeChars.length)],
    ).join();
  }

  Future<Room> createRoom({required String hostUserId, String? name}) async {
    if (hostUserId.isEmpty) {
      throw const ValidationException('hostUserId is required.');
    }

    // Try a few times to avoid rare code collisions.
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = generateRoomCode();
      try {
        final roomRow = await _client
            .from('rooms')
            .insert(<String, dynamic>{
              'code': code,
              'host_user_id': hostUserId,
              'name': name,
              'status': RoomStatus.waiting.name,
            })
            .select()
            .single();

        final room = Room.fromMap(Map<String, dynamic>.from(roomRow));

        // Best-effort host membership record (also enforced/allowed by RLS policy).
        await _client.from('room_members').insert(<String, dynamic>{
          'room_id': room.id,
          'user_id': hostUserId,
          'role': RoomMemberRole.host.name,
        });

        return room;
      } on PostgrestException catch (e) {
        // Unique violation: retry with a new code.
        if (e.code == '23505' && attempt < 4) {
          continue;
        }
        throw AppException('Failed to create room.', code: e.code, cause: e);
      }
    }

    throw const AppException(
      'Failed to create room: could not generate a unique code.',
    );
  }

  Future<Room?> getRoomByCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      throw const ValidationException('Room code is required.');
    }

    try {
      final row = await _client
          .from('rooms')
          .select()
          .eq('code', normalized)
          .maybeSingle();
      if (row == null) return null;
      return Room.fromMap(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      throw AppException('Failed to look up room.', code: e.code, cause: e);
    }
  }

  Future<Room> joinRoomByCode({
    required String code,
    required String userId,
  }) async {
    if (userId.isEmpty) {
      throw const ValidationException('userId is required.');
    }

    final room = await getRoomByCode(code);
    if (room == null) {
      throw const NotFoundException('Room not found for that code.');
    }
    if (room.status == RoomStatus.ended) {
      throw const ValidationException('This room has ended.');
    }

    try {
      // If the user already has an active membership, this is a no-op success.
      final existing = await _client
          .from('room_members')
          .select()
          .eq('room_id', room.id)
          .eq('user_id', userId)
          .isFilter('left_at', null)
          .maybeSingle();

      if (existing == null) {
        await _client.from('room_members').insert(<String, dynamic>{
          'room_id': room.id,
          'user_id': userId,
          'role': RoomMemberRole.member.name,
        });
      }

      return room;
    } on PostgrestException catch (e) {
      throw AppException('Failed to join room.', code: e.code, cause: e);
    }
  }

  Future<List<RoomMember>> getRoomMembers(String roomId) async {
    if (roomId.isEmpty) {
      throw const ValidationException('roomId is required.');
    }

    try {
      final rows = await _client
          .from('room_members')
          .select()
          .eq('room_id', roomId)
          .isFilter('left_at', null)
          .order('joined_at', ascending: true);

      return (rows as List<dynamic>)
          .map(
            (row) => RoomMember.fromMap(Map<String, dynamic>.from(row as Map)),
          )
          .toList();
    } on PostgrestException catch (e) {
      throw AppException(
        'Failed to load room members.',
        code: e.code,
        cause: e,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Phase 7 - shared queue (decision: ALL active members may control it)
  // ---------------------------------------------------------------------------

  /// Next append position. Pure helper so ordering logic is testable.
  static int nextPosition(Iterable<QueueTrack> tracks) {
    var maxPosition = -1;
    for (final track in tracks) {
      if (track.position > maxPosition) maxPosition = track.position;
    }
    return maxPosition + 1;
  }

  /// Queue for a room, ordered by position then added_at (oldest first).
  Future<List<QueueTrack>> getQueue(String roomId) async {
    if (roomId.isEmpty) {
      throw const ValidationException('roomId is required.');
    }
    try {
      final rows = await _client
          .from('room_queue')
          .select()
          .eq('room_id', roomId)
          .order('position', ascending: true)
          .order('added_at', ascending: true);

      return (rows as List<dynamic>)
          .map(
            (row) => QueueTrack.fromMap(Map<String, dynamic>.from(row as Map)),
          )
          .toList();
    } on PostgrestException catch (e) {
      throw AppException('Failed to load queue.', code: e.code, cause: e);
    }
  }

  /// Adds a track to the end of the queue. Metadata comes from the
  /// ytmusicapi Python service (see backend/ytmusic), never from a hardcoded UI.
  Future<QueueTrack> addTrack({
    required String roomId,
    required String addedByUserId,
    required String provider,
    required String providerTrackId,
    required String title,
    String? artist,
    String? artworkUrl,
    int? durationMs,
  }) async {
    if (roomId.isEmpty || addedByUserId.isEmpty || providerTrackId.isEmpty) {
      throw const ValidationException(
        'roomId, addedByUserId and providerTrackId are required.',
      );
    }
    if (title.trim().isEmpty) {
      throw const ValidationException('Track title is required.');
    }
    if (durationMs != null && durationMs < 0) {
      throw const ValidationException('Duration cannot be negative.');
    }

    try {
      final existing = await getQueue(roomId);
      final row = await _client
          .from('room_queue')
          .insert(<String, dynamic>{
            'room_id': roomId,
            'added_by_user_id': addedByUserId,
            'provider': provider,
            'provider_track_id': providerTrackId,
            'title': title.trim(),
            'artist': artist,
            'artwork_url': artworkUrl,
            'duration_ms': durationMs,
            'position': nextPosition(existing),
          })
          .select()
          .single();

      return QueueTrack.fromMap(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      throw AppException('Failed to add track.', code: e.code, cause: e);
    }
  }

  /// Removes a track. RLS allows any active room member.
  Future<void> removeTrack({
    required String roomId,
    required String trackId,
  }) async {
    if (roomId.isEmpty || trackId.isEmpty) {
      throw const ValidationException('roomId and trackId are required.');
    }
    try {
      await _client
          .from('room_queue')
          .delete()
          .eq('room_id', roomId)
          .eq('id', trackId);
    } on PostgrestException catch (e) {
      throw AppException('Failed to remove track.', code: e.code, cause: e);
    }
  }

  /// Rewrites positions to match the given ordered list of track IDs.
  Future<void> reorderTracks({
    required String roomId,
    required List<String> orderedTrackIds,
  }) async {
    if (roomId.isEmpty) {
      throw const ValidationException('roomId is required.');
    }
    final seen = <String>{};
    for (final id in orderedTrackIds) {
      if (!seen.add(id)) {
        throw const ValidationException('Duplicate track id in reorder list.');
      }
    }

    try {
      for (var position = 0; position < orderedTrackIds.length; position++) {
        await _client
            .from('room_queue')
            .update(<String, dynamic>{'position': position})
            .eq('room_id', roomId)
            .eq('id', orderedTrackIds[position]);
      }
    } on PostgrestException catch (e) {
      throw AppException('Failed to reorder queue.', code: e.code, cause: e);
    }
  }

  Future<void> leaveRoom({
    required String roomId,
    required String userId,
  }) async {
    if (roomId.isEmpty || userId.isEmpty) {
      throw const ValidationException('roomId and userId are required.');
    }

    try {
      await _client
          .from('room_members')
          .update(<String, dynamic>{
            'left_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('room_id', roomId)
          .eq('user_id', userId)
          .isFilter('left_at', null);
    } on PostgrestException catch (e) {
      throw AppException('Failed to leave room.', code: e.code, cause: e);
    }
  }
}
