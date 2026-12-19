import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/app_exception.dart';
import '../../../models/profile.dart';

class ProfileRepository {
  ProfileRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Returns the signed-in Clerk user's ID, or throws if unavailable.
  String requireCurrentUserId(BuildContext context) {
    final auth = ClerkAuth.of(context, listen: false);
    final user = auth.user;
    if (user == null || user.id.isEmpty) {
      throw const AuthRequiredException('No signed-in Clerk user found.');
    }
    return user.id;
  }

  /// Creates or updates the signed-in user's profile row and returns it.
  Future<Profile> upsertCurrentUserProfile({
    required String clerkUserId,
    String? email,
    String? displayName,
    String? username,
    String? avatarPath,
  }) async {
    if (clerkUserId.isEmpty) {
      throw const ValidationException('clerkUserId is required.');
    }

    final payload = <String, dynamic>{
      'id': clerkUserId,
      'email': ?email,
      'display_name': ?displayName,
      'username': ?username,
      'avatar_path': ?avatarPath,
    };

    try {
      final row = await _client
          .from('profiles')
          .upsert(payload, onConflict: 'id')
          .select()
          .single();
      return Profile.fromMap(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      throw AppException('Failed to save profile.', code: e.code, cause: e);
    }
  }

  Future<Profile?> getProfileById(String userId) async {
    if (userId.isEmpty) {
      throw const ValidationException('userId is required.');
    }

    try {
      final row = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (row == null) return null;
      return Profile.fromMap(Map<String, dynamic>.from(row));
    } on PostgrestException catch (e) {
      throw AppException('Failed to load profile.', code: e.code, cause: e);
    }
  }

  Future<Profile?> getCurrentUserProfile(BuildContext context) async {
    final userId = requireCurrentUserId(context);
    return getProfileById(userId);
  }
}
