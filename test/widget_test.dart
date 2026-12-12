import 'package:easyfit/core/theme/app_theme.dart';
import 'package:easyfit/features/auth/login_screen.dart';
import 'package:easyfit/features/dashboard/dashboard_screen.dart';
import 'package:easyfit/features/workouts/workouts_home_screen.dart';
import 'package:easyfit/models/exercise.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AppTheme.useGoogleFonts = false;
  });

  group('Exercise model', () {
    test('toMap/fromMap round trip', () {
      const exercise = Exercise(
        id: 1,
        category: 'Chest',
        name: 'Bench Press',
        sets: 4,
        reps: 8,
        restSeconds: 90,
      );

      final map = exercise.toMap();
      final restored = Exercise.fromMap(map);

      expect(restored.id, 1);
      expect(restored.category, 'Chest');
      expect(restored.name, 'Bench Press');
      expect(restored.sets, 4);
      expect(restored.reps, 8);
      expect(restored.restSeconds, 90);
    });

    test('fromMap handles missing values safely', () {
      final restored = Exercise.fromMap(const <String, dynamic>{});
      expect(restored.id, isNull);
      expect(restored.category, '');
      expect(restored.name, '');
      expect(restored.sets, 0);
      expect(restored.reps, 0);
      expect(restored.restSeconds, 0);
    });
  });

  group('AppTheme', () {
    test('light and dark themes use expected brightness', () {
      expect(AppTheme.lightTheme().brightness, Brightness.light);
      expect(AppTheme.darkTheme().brightness, Brightness.dark);
    });

    test('themes use Material 3', () {
      expect(AppTheme.lightTheme().useMaterial3, isTrue);
      expect(AppTheme.darkTheme().useMaterial3, isTrue);
    });
  });

  group('UI smoke', () {
    testWidgets('login screen renders core actions', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: LoginScreen()),
        ),
      );

      expect(find.text('Sign In'), findsWidgets);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Create an account'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
    });

    testWidgets('dashboard renders summary content', (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'session_user_name': 'Chris',
        'session_user_email': 'chris@example.com',
        'session_user_id': 1,
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: DashboardScreen()),
        ),
      );
      await tester.pump();

      expect(find.text('EasyFit'), findsOneWidget);
      expect(find.text('Good morning, Chris'), findsOneWidget);
      expect(find.text('Membership'), findsOneWidget);
      expect(find.text("Today's Workout"), findsOneWidget);
    });

    testWidgets('workouts screen lists categories', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: WorkoutsHomeScreen()),
        ),
      );

      expect(find.text('Workouts'), findsOneWidget);
      expect(find.text('Chest'), findsOneWidget);
      expect(find.text('Back'), findsOneWidget);
      expect(find.text('Legs'), findsOneWidget);
      expect(find.text('Core'), findsOneWidget);
    });
  });
}
