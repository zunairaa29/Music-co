import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const clerkKey = String.fromEnvironment('CLERK_PUBLISHABLE_KEY');
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabasePublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ClerkAuth(
      config: ClerkAuthConfig(publishableKey: clerkKey),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: _SupabaseBridgeGate(),
      ),
    ),
  );
}

class _SupabaseBridgeGate extends StatefulWidget {
  const _SupabaseBridgeGate();

  @override
  State<_SupabaseBridgeGate> createState() => _SupabaseBridgeGateState();
}

class _SupabaseBridgeGateState extends State<_SupabaseBridgeGate> {
  Future<void>? _initFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initFuture != null) return;

    final auth = ClerkAuth.of(context, listen: false);
    _initFuture = Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabasePublishableKey,
      accessToken: () async {
        if (auth.user == null) return null;
        final token = await auth.sessionToken();
        return token.jwt;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Supabase init error: ${snapshot.error}'),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Music Co — Phase 3 POC')),
          body: ClerkErrorListener(
            child: ClerkAuthBuilder(
              signedOutBuilder: (_, __) => const ClerkAuthentication(),
              signedInBuilder: (context, authState) => _RlsTestView(
                clerkUserId: authState.user?.id ?? 'unknown',
                onSignOut: () => authState.signOut(),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RlsTestView extends StatefulWidget {
  const _RlsTestView({required this.clerkUserId, required this.onSignOut});

  final String clerkUserId;
  final VoidCallback onSignOut;

  @override
  State<_RlsTestView> createState() => _RlsTestViewState();
}

class _RlsTestViewState extends State<_RlsTestView> {
  String _status = 'Ready';

  Future<void> _insertAndRead() async {
    try {
      final client = Supabase.instance.client;
      await client.from('phase3_smoke_test').insert({
        'user_id': widget.clerkUserId,
        'note': 'hello from clerk',
      });
      final rows = await client.from('phase3_smoke_test').select();
      setState(() => _status = 'Visible rows: ${rows.length}');
    } catch (e) {
      setState(() => _status = 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Clerk User: ${widget.clerkUserId}'),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _insertAndRead,
            child: const Text('Insert & Read Row'),
          ),
          const SizedBox(height: 12),
          Text(_status),
          const SizedBox(height: 12),
          TextButton(
            onPressed: widget.onSignOut,
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
