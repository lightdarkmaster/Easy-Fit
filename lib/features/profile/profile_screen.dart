import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/db/app_database.dart';
import '../../models/app_user.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<AppUser?> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = AppDatabase.instance.getCurrentUser();
  }

  Future<void> _logout() async {
    await AppDatabase.instance.logout();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: FutureBuilder<AppUser?>(
        future: _userFuture,
        builder: (context, snapshot) {
          final user = snapshot.data;
          final name = user?.name ?? 'Member';
          final email = user?.email ?? '';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const CircleAvatar(radius: 36, child: Icon(Icons.person, size: 36)),
              const SizedBox(height: 12),
              Center(child: Text(name, style: Theme.of(context).textTheme.titleLarge)),
              if (email.isNotEmpty)
                Center(child: Text(email, style: Theme.of(context).textTheme.bodyMedium)),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Settings'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Log out'),
                onTap: _logout,
              ),
            ],
          );
        },
      ),
    );
  }
}
