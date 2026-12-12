import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WorkoutsHomeScreen extends StatelessWidget {
  const WorkoutsHomeScreen({super.key});

  static const categories = <_WorkoutCategory>[
    _WorkoutCategory('Chest', Icons.fitness_center),
    _WorkoutCategory('Back', Icons.accessibility_new),
    _WorkoutCategory('Legs', Icons.directions_run),
    _WorkoutCategory('Arms', Icons.sports_martial_arts),
    _WorkoutCategory('Core', Icons.self_improvement),
    _WorkoutCategory('Cardio', Icons.favorite_border),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workouts')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final cat = categories[i];
          return ListTile(
            tileColor: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
              child: Icon(cat.icon, color: Theme.of(context).colorScheme.primary),
            ),
            title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${cat.name} exercises'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/workouts/${Uri.encodeComponent(cat.name)}'),
          );
        },
      ),
    );
  }
}

class _WorkoutCategory {
  final String name;
  final IconData icon;
  const _WorkoutCategory(this.name, this.icon);
}
