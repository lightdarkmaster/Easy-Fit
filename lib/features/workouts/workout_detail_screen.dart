import 'package:flutter/material.dart';

import '../../core/db/exercise_db.dart';
import '../../models/exercise.dart';
import 'add_exercise_screen.dart';

class WorkoutDetailScreen extends StatefulWidget {
  final String category;
  const WorkoutDetailScreen({super.key, required this.category});

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  late Future<List<Exercise>> _exercisesFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _exercisesFuture = ExerciseDb.instance.getByCategory(widget.category);
  }

  Future<void> _openAdd() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddExerciseScreen(category: widget.category),
      ),
    );
    if (added == true && mounted) {
      setState(_reload);
    }
  }

  Future<void> _delete(Exercise exercise) async {
    final id = exercise.id;
    if (id == null) return;
    await ExerciseDb.instance.delete(id);
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: FutureBuilder<List<Exercise>>(
        future: _exercisesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Failed to load exercises.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final exercises = snapshot.data ?? const <Exercise>[];
          if (exercises.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(height: 12),
                  Text('No ${widget.category.toLowerCase()} exercises yet'),
                  const SizedBox(height: 8),
                  const Text('Tap "Add" to create your first one.'),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: exercises.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final ex = exercises[index];
              return Dismissible(
                key: ValueKey(ex.id ?? '${ex.name}-$index'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) => _delete(ex),
                child: Card(
                  child: ListTile(
                    title: Text(ex.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${ex.sets} sets • ${ex.reps} reps • ${ex.restSeconds}s rest'),
                    leading: CircleAvatar(
                      child: Text('${index + 1}'),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
