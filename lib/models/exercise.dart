class Exercise {
  final int? id;
  final String category;
  final String name;
  final int sets;
  final int reps;
  final int restSeconds;

  const Exercise({
    this.id,
    required this.category,
    required this.name,
    required this.sets,
    required this.reps,
    required this.restSeconds,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'exercise_name': name,
      'sets': sets,
      'reps': reps,
      'rest_time': restSeconds,
    };
  }

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] as int?,
      category: (map['category'] ?? '') as String,
      name: (map['exercise_name'] ?? '') as String,
      sets: (map['sets'] ?? 0) as int,
      reps: (map['reps'] ?? 0) as int,
      restSeconds: (map['rest_time'] ?? 0) as int,
    );
  }
}
