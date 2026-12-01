import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'main_screen.dart';

// AuthGate is the authentication gate that decides which screen to show:
// - LoginScreen when no user is signed in (or user is anonymous)
// - MainScreen when a real Firebase user is signed in
// It listens to FirebaseAuth.instance.authStateChanges() stream to react
// immediately when the auth state changes (login, logout, token refresh).
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Stream that emits User? whenever the authentication state changes.
  late final Stream<User?> authStream;

  @override
  void initState() {
    super.initState();
    // authStateChanges() emits on sign-in, sign-out, and token refresh.
    authStream = FirebaseAuth.instance.authStateChanges();
  }

  @override
  Widget build(BuildContext context) {
    // StreamBuilder listens to the auth stream and rebuilds when it emits.
    return StreamBuilder<User?>(
      stream: authStream,
      builder: (context, snapshot) {
        // If the stream has an error, show a friendly message.
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Unable to check your login session.'),
            ),
          );
        }
        // While waiting for the first emission, show a loading indicator.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        // snapshot.data is the current User or null if signed out.
        final user = snapshot.data;
        // Previous anonymous sessions must not open MainScreen.
        // Only real email/password users (non-anonymous) should proceed.
        if (user == null || user.isAnonymous) {
          return const LoginScreen();
        }
        // The UID key gives a different account a fresh MainScreen.
        // This ensures that when a different user logs in, MainScreen rebuilds.
        return MainScreen(
          key: ValueKey(user.uid),
          user: user,
        );
      },
    );
  }
}
