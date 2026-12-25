import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/room_realtime_channel.dart';
import '../../../models/app_exception.dart';
import '../../../models/chat_message.dart';

class ChatRepository {
  ChatRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Phase 7 decision: load 15 messages per page.
  static const int pageSize = 15;
  static const int maxMessageLength = 1000;

  /// Pure validation so it can be unit-tested without a database.
  static String? validateMessageText(String text) {
    if (text.trim().isEmpty) return 'Message cannot be empty.';
    if (text.trim().length > maxMessageLength) {
      return 'Message cannot exceed $maxMessageLength characters.';
    }
    return null;
  }

  /// Sends a message. [senderUserId] must come from Clerk auth, never the UI.
  Future<ChatMessage> sendMessage({
    required String roomId,
    required String senderUserId,
    required String messageText,
  }) async {
    final validationError = validateMessageText(messageText);
    if (validationError != null) {
      throw ValidationException(validationError);
    }
    if (roomId.isEmpty) {
      throw const ValidationException('roomId is required.');
    }
    if (senderUserId.isEmpty) {
      throw const ValidationException('senderUserId is required.');
    }

    try {
      final row = await _client
          .from('messages')
          .insert(<String, dynamic>{
            'room_id': roomId,
            'sender_user_id': senderUserId,
            'message_text': messageText.trim(),
          })
          .select()
          .single();

      return ChatMessage.fromMap(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      throw AppException('Failed to send message.', code: e.code, cause: e);
    }
  }

  /// Most recent [limit] messages, returned oldest -> newest.
  Future<List<ChatMessage>> getRecentMessages(
    String roomId, {
    int limit = pageSize,
  }) async {
    return _load(roomId, limit: limit, before: null);
  }

  /// Older page: messages created strictly before [before], oldest -> newest.
  Future<List<ChatMessage>> getOlderMessages({
    required String roomId,
    required DateTime before,
    int limit = pageSize,
  }) async {
    return _load(roomId, limit: limit, before: before.toUtc());
  }

  Future<List<ChatMessage>> _load(
    String roomId, {
    required int limit,
    required DateTime? before,
  }) async {
    if (roomId.isEmpty) {
      throw const ValidationException('roomId is required.');
    }
    if (limit < 1) {
      throw const ValidationException('limit must be at least 1.');
    }

    try {
      // Filters must be applied before order()/limit() transforms.
      var query = _client.from('messages').select().eq('room_id', roomId);

      if (before != null) {
        query = query.lt('created_at', before.toUtc().toIso8601String());
      }

      final rows = await query
          .order('created_at', ascending: false)
          .limit(limit);
      final messages = (rows as List<dynamic>)
          .map(
            (row) => ChatMessage.fromMap(Map<String, dynamic>.from(row as Map)),
          )
          .toList();

      // DB returns newest-first; chat UI wants chronological order.
      return messages.reversed.toList();
    } on PostgrestException catch (e) {
      throw AppException('Failed to load messages.', code: e.code, cause: e);
    }
  }

  /// Subscribe to new messages in one room. Call close() on leave/dispose.
  RoomRealtimeChannel subscribeToMessages({
    required String roomId,
    required void Function(ChatMessage message) onMessage,
    void Function(RealtimeSubscribeStatus status, Object? error)? onStatus,
  }) {
    return RoomRealtimeChannel.connect(
      client: _client,
      roomId: roomId,
      channelName: 'room:$roomId:chat',
      onStatus: onStatus,
      bindings: [
        RoomRealtimeBinding(
          table: 'messages',
          event: PostgresChangeEvent.insert,
          onRow: (row) => onMessage(ChatMessage.fromMap(row)),
        ),
      ],
    );
  }
}
