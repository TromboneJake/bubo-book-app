import 'package:book_app/providers/user_provider.dart';
import 'package:book_app/widgets/theme_settings_widget.dart';
import 'package:book_app/widgets/goals.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProvider);

    if (userState.isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    if (userState.error != null) {
      return Scaffold(
        body: Center(child: Text('Error loading profile. Try again later.')),
      );
    }

    final username = userState.username ?? 'User';
    final email = userState.email ?? 'No email';

    return SingleChildScrollView(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 20),
            Column(
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  width: 150,
                  height: 150,
                  child: CircleAvatar(
                    child: Text(
                      username[0].toUpperCase(),
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 48,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
                Text(
                  username,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Text(
                  email,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                // TextButton.icon(
                //   onPressed: () {},
                //   label: const Text('Edit User Info'),
                //   icon: Icon(Icons.edit),
                //   style: ButtonStyle(iconAlignment: IconAlignment.end),
                // ),
              ],
            ),

            // Padding(
            //   padding: const EdgeInsets.all(16.0),
            //   child: const Divider(),
            // ),
            // GoalsCard(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: const Divider(),
            ),
            Text(
              'Settings',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            ThemeSettingsWidget(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: const Divider(),
            ),
            TextButton.icon(
              onPressed: () {
                FirebaseAuth.instance.signOut();
              },
              label: const Text('Log out'),
              icon: Icon(Icons.exit_to_app_rounded),
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
