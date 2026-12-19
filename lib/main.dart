<<<<<<< HEAD
import 'package:clerk_auth/clerk_auth.dart' show Persistor;
import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/foundation.dart';
=======
import 'dart:async';

import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:clerk_flutter/clerk_flutter.dart';
>>>>>>> origin/main
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

<<<<<<< HEAD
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
=======
import 'core/app_theme.dart';
import 'features/authentication/screens/splash_screen.dart';
import 'features/authentication/screens/login_screen.dart';
import 'features/home/screens/home_screen.dart';

const clerkKey = String.fromEnvironment('CLERK_PUBLISHABLE_KEY');

void main() {
  runApp(const MusicCoApp());
}

class MusicCoApp extends StatefulWidget {
  const MusicCoApp({super.key});
s
  @override
  State<MusicCoApp> createState() => _MusicCoAppState();
}

class _MusicCoAppState extends State<MusicCoApp> {
  ThemeMode currentTheme = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return ClerkAuth(
      config: ClerkAuthConfig(
        publishableKey: clerkKey,
        persistor: clerk.Persistor.none,
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Music Co',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: currentTheme,
        home: const StartupGate(),
      ),
    );
  }
}

class StartupGate extends StatefulWidget {
  const StartupGate({super.key});

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  bool showSplash = true;

  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          showSplash = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (showSplash) {
      return const SplashScreen();
    }

    return ClerkErrorListener(
      child: ClerkAuthBuilder(
        signedOutBuilder: (context, authState) {
          return const LoginScreen();
        },
        signedInBuilder: (context, authState) {
          return const HomeScreen();
        },
      ),
>>>>>>> origin/main
    );
  }
}