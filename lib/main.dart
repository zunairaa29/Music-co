import 'package:clerk_auth/clerk_auth.dart' show Persistor;
import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/authentication/services/supabase_auth_bridge.dart';
import 'features/authentication/widgets/auth_gate.dart';

const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String _supabasePublishableKey =
    String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
const String _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const String _clerkPublishableKey =
    String.fromEnvironment('CLERK_PUBLISHABLE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final supabaseKey = _supabasePublishableKey.isNotEmpty
      ? _supabasePublishableKey
      : _supabaseAnonKey;

  assert(_supabaseUrl.isNotEmpty, 'Missing SUPABASE_URL in .env');
  assert(
    supabaseKey.isNotEmpty,
    'Missing SUPABASE_PUBLISHABLE_KEY or SUPABASE_ANON_KEY in .env',
  );
  assert(
    _clerkPublishableKey.isNotEmpty,
    'Missing CLERK_PUBLISHABLE_KEY in .env',
  );

  await Supabase.initialize(
    url: _supabaseUrl,
    publishableKey: supabaseKey,
    accessToken: SupabaseAuthBridge.instance.getAccessToken,
  );

  runApp(
    ClerkAuth(
      config: ClerkAuthConfig(publishableKey: _clerkPublishableKey),
      persistor: kIsWeb ? const _WebNoOpPersistor() : null,
      child: const MusicCoApp(),
    ),
  );
}

class _WebNoOpPersistor implements Persistor {
  const _WebNoOpPersistor();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> terminate() async {}

  @override
  Future<T?> read<T>(String key) async => null;

  @override
  Future<void> write<T>(String key, T value) async {}

  @override
  Future<void> delete(String key) async {}
}

class MusicCoApp extends StatelessWidget {
  const MusicCoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Music Co',
      home: AuthGate(),
    );
  }
}