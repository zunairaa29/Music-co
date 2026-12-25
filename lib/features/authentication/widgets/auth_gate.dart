import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/material.dart';

import '../../home/screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/verification_code_screen.dart';
import '../services/auth_helpers.dart';
import '../services/supabase_auth_bridge.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  // Suppress every Clerk error that bubbles up through the error stream.
  // Each auth screen already displays errors inline — we never want a raw
  // backend error shown as a SnackBar at the bottom of the screen.
  void _handleClerkError(BuildContext context, clerk.ClerkError error) {
    debugPrint('CLERK ERROR (suppressed from UI): $error');
  }

  @override
  Widget build(BuildContext context) {
    return ClerkErrorListener(
      handler: _handleClerkError,
      child: ClerkAuthBuilder(
        signedOutBuilder: (context, authState) {
          return const LoginScreen();
        },
        signedInBuilder: (context, authState) {
          final user = authState.user;

          if (user == null) {
            return const LoginScreen();
          }

          // Block access to HomeScreen until the user's primary email is verified.
          if (!isPrimaryEmailVerified(user)) {
            return VerificationCodeScreen(
              email: user.email ?? '',
              sendCodeOnInit: true,
              isSignedInVerification: true,
            );
          }

          return _SignedInShell(
            userId: user.id,
            email: user.email,
            firstName: user.firstName,
            displayName: user.username,
            isDarkMode: isDarkMode,
            onThemeChanged: onThemeChanged,
            onSignOut: () async {
              VerificationSessionTracker.clear();
              await authState.signOut();
            },
          );
        },
      ),
    );
  }
}

class _SignedInShell extends StatefulWidget {
  const _SignedInShell({
    required this.userId,
    this.email,
    this.firstName,
    this.displayName,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.onSignOut,
  });

  final String userId;
  final String? email;
  final String? firstName;
  final String? displayName;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final Future<void> Function() onSignOut;

  @override
  State<_SignedInShell> createState() => _SignedInShellState();
}

class _SignedInShellState extends State<_SignedInShell> {
  bool _syncing = true;
  String? _syncError;

  @override
  void initState() {
    super.initState();
    _initializeSession();
  }

  Future<void> _initializeSession() async {
    try {
      await SupabaseAuthBridge.instance.bindClerkSession(context);

      await SupabaseAuthBridge.instance.ensureUserProfile(
        clerkUserId: widget.userId,
        email: widget.email,
        displayName: widget.displayName,
      );

      if (mounted) {
        setState(() {
          _syncing = false;
          _syncError = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _syncing = false;
          _syncError = error.toString();
        });
      }
    }
  }

  @override
  void dispose() {
    SupabaseAuthBridge.instance.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_syncing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_syncError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Profile sync warning: $_syncError'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _syncing = true;
                    });
                    _initializeSession();
                  },
                  child: const Text('Retry sync'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: HomeScreen(
        firstName: widget.firstName,
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: MediaQuery.of(context).viewInsets.bottom > 0
          ? null // hide while the keyboard is open
          : Padding(
              padding: const EdgeInsets.only(bottom: 100),
              child: FloatingActionButton(
                tooltip: 'Sign out',
                onPressed: widget.onSignOut,
                child: const Icon(Icons.logout),
              ),
            ),
    );
  }
}