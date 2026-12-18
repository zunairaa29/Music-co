import 'dart:async';

import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/material.dart';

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
    );
  }
}
