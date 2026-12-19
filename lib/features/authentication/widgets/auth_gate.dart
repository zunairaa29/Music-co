import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/material.dart';

import '../screens/login_screen.dart';
import '../services/supabase_auth_bridge.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  void _openClerkAuthSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: ClerkAuthentication(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClerkErrorListener(
      child: ClerkAuthBuilder(
        signedOutBuilder: (context, authState) {
          return Stack(
            children: [
              const LoginScreen(),
              Positioned(
                right: 16,
                bottom: 16,
                child: SafeArea(
                  child: FloatingActionButton.extended(
                    onPressed: () => _openClerkAuthSheet(context),
                    icon: const Icon(Icons.lock_open),
                    label: const Text('Clerk Sign In'),
                  ),
                ),
              ),
            ],
          );
        },
        signedInBuilder: (context, authState) {
          final user = authState.user;
          if (user == null) {
            return const LoginScreen();
          }

          return _SignedInShell(
            userId: user.id,
            email: user.email,
            displayName: user.username,
            onSignOut: () async => authState.signOut(),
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
    this.displayName,
    required this.onSignOut,
  });

  final String userId;
  final String? email;
  final String? displayName;
  final Future<void> Function() onSignOut;

  @override
  State<_SignedInShell> createState() => _SignedInShellState();
}

class _SignedInShellState extends State<_SignedInShell> {
  int _selectedIndex = 0;
  bool _syncing = true;
  String? _syncError;

  static const List<String> _tabLabels = <String>[
    'Home',
    'Listening',
    'Compatibility',
    'Chat',
  ];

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
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Music Co - ${_tabLabels[_selectedIndex]}'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await widget.onSignOut();
            },
            icon: const Icon(Icons.logout),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: ClerkUserButton(),
          ),
        ],
      ),
      body: _syncError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Profile sync warning: $_syncError'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _syncing = true);
                        _initializeSession();
                      },
                      child: const Text('Retry sync'),
                    ),
                  ],
                ),
              ),
            )
          : Center(
              child: Text('${_tabLabels[_selectedIndex]} view (${widget.userId})'),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.headphones_outlined), label: 'Listening'),
          NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Compatibility'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
        ],
      ),
    );
  }
}