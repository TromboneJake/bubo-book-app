import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Profile',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          TextButton.icon(
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
            label: const Text('Log out'),
            icon: Icon(Icons.exit_to_app_rounded),
          ),
        ],
      ),
    );
  }
}
