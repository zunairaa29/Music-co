import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/models/profile.dart';

void main() {
  group('Profile', () {
    test('fromMap parses expected fields', () {
      final profile = Profile.fromMap(<String, dynamic>{
        'id': 'user_123',
        'email': 'aayan@example.com',
        'display_name': 'Aayan',
        'username': 'aayax',
        'avatar_path': 'avatars/user_123.png',
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-01-02T00:00:00Z',
      });

      expect(profile.id, 'user_123');
      expect(profile.email, 'aayan@example.com');
      expect(profile.displayName, 'Aayan');
      expect(profile.username, 'aayax');
      expect(profile.avatarPath, 'avatars/user_123.png');
      expect(profile.createdAt, DateTime.parse('2026-01-01T00:00:00Z').toUtc());
      expect(profile.updatedAt, DateTime.parse('2026-01-02T00:00:00Z').toUtc());
    });

    test('fromMap handles null optional fields', () {
      final profile = Profile.fromMap(<String, dynamic>{
        'id': 'user_123',
        'email': null,
        'display_name': null,
        'username': null,
        'avatar_path': null,
        'created_at': null,
        'updated_at': null,
      });

      expect(profile.id, 'user_123');
      expect(profile.email, isNull);
      expect(profile.displayName, isNull);
      expect(profile.username, isNull);
      expect(profile.avatarPath, isNull);
      expect(profile.createdAt, isNull);
      expect(profile.updatedAt, isNull);
    });

    test('toMap omits nulls and uses db column names', () {
      const profile = Profile(id: 'user_123', displayName: 'Aayan');
      final map = profile.toMap();

      expect(map['id'], 'user_123');
      expect(map['display_name'], 'Aayan');
      expect(map.containsKey('email'), isFalse);
      expect(map.containsKey('username'), isFalse);
      expect(map.containsKey('avatar_path'), isFalse);
    });
  });
}
