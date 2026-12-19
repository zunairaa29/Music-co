enum RoomMemberRole {
  host,
  member;

  static RoomMemberRole fromString(String value) {
    return RoomMemberRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => RoomMemberRole.member,
    );
  }
}

class RoomMember {
  const RoomMember({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.role,
    this.joinedAt,
    this.leftAt,
  });

  final String id;
  final String roomId;
  final String userId;
  final RoomMemberRole role;
  final DateTime? joinedAt;
  final DateTime? leftAt;

  bool get isActive => leftAt == null;

  factory RoomMember.fromMap(Map<String, dynamic> map) {
    return RoomMember(
      id: map['id'] as String,
      roomId: map['room_id'] as String,
      userId: map['user_id'] as String,
      role: RoomMemberRole.fromString(map['role'] as String? ?? 'member'),
      joinedAt: _parseDateTime(map['joined_at']),
      leftAt: _parseDateTime(map['left_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'room_id': roomId,
      'user_id': userId,
      'role': role.name,
      'joined_at': joinedAt?.toUtc().toIso8601String(),
      'left_at': leftAt?.toUtc().toIso8601String(),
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
}
