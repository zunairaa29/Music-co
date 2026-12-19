enum RoomStatus {
  waiting,
  active,
  ended;

  static RoomStatus fromString(String value) {
    return RoomStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => RoomStatus.waiting,
    );
  }
}

class Room {
  const Room({
    required this.id,
    required this.code,
    required this.hostUserId,
    this.name,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.endedAt,
  });

  final String id;
  final String code;
  final String hostUserId;
  final String? name;
  final RoomStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? endedAt;

  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      id: map['id'] as String,
      code: map['code'] as String,
      hostUserId: map['host_user_id'] as String,
      name: map['name'] as String?,
      status: RoomStatus.fromString(map['status'] as String? ?? 'waiting'),
      createdAt: _parseDateTime(map['created_at']),
      updatedAt: _parseDateTime(map['updated_at']),
      endedAt: _parseDateTime(map['ended_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'code': code,
      'host_user_id': hostUserId,
      'name': name,
      'status': status.name,
      'created_at': createdAt?.toUtc().toIso8601String(),
      'updated_at': updatedAt?.toUtc().toIso8601String(),
      'ended_at': endedAt?.toUtc().toIso8601String(),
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
