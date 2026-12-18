import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/material.dart';

const clerkKey = String.fromEnvironment('CLERK_PUBLISHABLE_KEY');

void main() => runApp(const ClerkPocApp());

class ClerkPocApp extends StatelessWidget {
  const ClerkPocApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ClerkAuth(
      config: ClerkAuthConfig(publishableKey: clerkKey),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          appBar: AppBar(title: const Text('Music Co — Clerk POC')),
          body: ClerkErrorListener(
            child: ClerkAuthBuilder(
              signedOutBuilder: (_, __) => const ClerkAuthentication(),
              signedInBuilder: (context, authState) {
                final user = ClerkAuth.userOf(context) ?? authState.user;
                final session =
                    ClerkAuth.sessionOf(context) ?? authState.session;

                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('SIGNED IN'),
                      Text('User ID: ${user?.id ?? "none"}'),
                      Text('Session ID: ${session?.id ?? "none"}'),
                      Text('Status: ${session?.status.name ?? "none"}'),
                      const SizedBox(height: 16),
                      const ClerkUserButton(),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => authState.signOut(),
                        child: const Text('Sign Out'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
