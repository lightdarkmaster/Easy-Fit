import 'package:flutter/material.dart';

import '../../core/db/app_database.dart';
import '../../models/app_user.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<AppUser?> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = AppDatabase.instance.getCurrentUser();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('EasyFit'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_outlined)),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: CircleAvatar(child: Icon(Icons.person)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FutureBuilder<AppUser?>(
            future: _userFuture,
            builder: (context, snapshot) {
              final name = snapshot.data?.name.trim();
              final greetingName = (name == null || name.isEmpty) ? 'Member' : name.split(' ').first;
              return Text(
                'Good morning, $greetingName',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              );
            },
          ),
          const SizedBox(height: 4),
          Text("Let's crush today's goals.", style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          _card(context, 'Membership', 'Monthly • Active • 18 days left', Icons.card_membership, cs.primary),
          const SizedBox(height: 12),
          _card(context, "Today's Workout", 'Full Body • 45 min', Icons.fitness_center, cs.secondary),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _statTile(context, 'Steps', '6,240', Icons.directions_walk)),
              const SizedBox(width: 12),
              Expanded(child: _statTile(context, 'Calories', '320 kcal', Icons.local_fire_department)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, String title, String subtitle, IconData icon, Color accent) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: accent.withValues(alpha: 0.2), child: Icon(icon, color: accent)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  Widget _statTile(BuildContext context, String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
