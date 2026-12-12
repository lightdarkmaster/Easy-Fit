import '../../models/exercise.dart';
import 'app_database.dart';

class ExerciseDb {
  ExerciseDb._();
  static final ExerciseDb instance = ExerciseDb._();

  Future<List<Exercise>> getByCategory(String category) {
    return AppDatabase.instance.getExercisesByCategory(category);
  }

  Future<int> insert(Exercise exercise) {
    return AppDatabase.instance.insertExercise(exercise);
  }

  Future<int> delete(int id) {
    return AppDatabase.instance.deleteExercise(id);
  }
}
