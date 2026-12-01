import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ProfilePage shows the signed-in user's email and UID,
// and provides a logout button that signs out via FirebaseAuth.
class ProfilePage extends StatefulWidget {
  // The currently signed-in Firebase user.
  final User user;

  const ProfilePage({
    super.key,
    required this.user,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // True while a sign-out attempt is in progress.
  bool signingOut = false;

  // Signs the user out of FirebaseAuth.
  // AuthGate automatically displays LoginScreen afterward.
  Future<void> logout() async {
    setState(() {
      signingOut = true;
    });

    try {
      await FirebaseAuth.instance.signOut();
      // AuthGate automatically displays Login.
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to sign out. Please retry.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          signingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const CircleAvatar(
            radius: 50,
            child: Icon(Icons.person, size: 60),
          ),
          const SizedBox(height: 24),
          ListTile(
            title: const Text('Email'),
            subtitle: Text(widget.user.email ?? ''),
          ),
          ListTile(
            title: const Text('Firebase UID'),
            subtitle: SelectableText(widget.user.uid),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: signingOut ? null : logout,
            icon: const Icon(Icons.logout),
            label: Text(
              signingOut ? 'Signing out...' : 'Logout',
            ),
          ),
        ],
      ),
    );
  }
}
