import 'dart:async';

import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthBridge {
  SupabaseAuthBridge._();

  static final SupabaseAuthBridge instance = SupabaseAuthBridge._();

  String? _latestJwt;
  StreamSubscription<dynamic>? _tokenSub;

  /// Passed directly into Supabase.initialize(accessToken: ...).
  Future<String?> getAccessToken() async => _latestJwt;

  /// Attaches to ClerkAuth so the latest JWT stays cached as Clerk refreshes it.
  Future<void> bindClerkSession(BuildContext context) async {
    final auth = ClerkAuth.of(context, listen: false);

    try {
      final initialToken = await auth.sessionToken();
      _latestJwt = initialToken.jwt;
    } catch (_) {
      _latestJwt = null;
    }

    await _tokenSub?.cancel();
    _tokenSub = auth.sessionTokenStream.listen(
      (token) {
        _latestJwt = token.jwt;
      },
      onError: (_) {
        _latestJwt = null;
      },
    );
  }

  /// Ensures a row exists for the signed-in Clerk user (matched to RLS `sub`).
  /// Update `profiles` and column names to match your Supabase table schema.
  Future<void> ensureUserProfile({
    required String clerkUserId,
    String? email,
    String? displayName,
  }) async {
    if (_latestJwt == null) return;

    await Supabase.instance.client.from('profiles').upsert(
      {
        'id': clerkUserId,
        'email': ?email,
        'display_name': ?displayName,
      },
      onConflict: 'id',
    );
  }

  /// Clears cached token and stops listening when the user signs out.
  Future<void> clear() async {
    _latestJwt = null;
    await _tokenSub?.cancel();
    _tokenSub = null;
  }
}