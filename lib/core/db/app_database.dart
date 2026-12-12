import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../models/app_user.dart';
import '../../models/exercise.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const _dbName = 'easyfit.db';
  static const _dbVersion = 2;

  static const sessionUserIdKey = 'session_user_id';
  static const sessionUserNameKey = 'session_user_name';
  static const sessionUserEmailKey = 'session_user_email';

  Database? _db;
  static bool _ffiInitialized = false;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    _ensureInitialized();
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await _createExerciseTable(db);
        await _createUsersTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 1) {
          await _createExerciseTable(db);
        }
        if (oldVersion < 2) {
          await _createUsersTable(db);
        }
      },
    );
  }

  Future<void> _createExerciseTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        exercise_name TEXT NOT NULL,
        sets INTEGER NOT NULL,
        reps INTEGER NOT NULL,
        rest_time INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  void _ensureInitialized() {
    if (_ffiInitialized) return;
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    _ffiInitialized = true;
  }

  // --- Auth / users ---

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  String normalizeEmail(String email) => email.trim().toLowerCase();

  Future<AppUser> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await database;
    final normalizedEmail = normalizeEmail(email);
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw const AuthException('An account with this email already exists.');
    }

    final id = await db.insert('users', {
      'name': name.trim(),
      'email': normalizedEmail,
      'password_hash': _hashPassword(password),
      'created_at': DateTime.now().toIso8601String(),
    });

    final user = AppUser(id: id, name: name.trim(), email: normalizedEmail);
    await saveSession(user);
    return user;
  }

  Future<AppUser> loginUser({
    required String email,
    required String password,
  }) async {
    final db = await database;
    final normalizedEmail = normalizeEmail(email);
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const AuthException('No account found for this email.');
    }

    final row = rows.first;
    final storedHash = (row['password_hash'] ?? '') as String;
    if (storedHash != _hashPassword(password)) {
      throw const AuthException('Incorrect password.');
    }

    final user = AppUser.fromMap(row);
    await saveSession(user);
    return user;
  }

  Future<void> saveSession(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(sessionUserIdKey, user.id);
    await prefs.setString(sessionUserNameKey, user.name);
    await prefs.setString(sessionUserEmailKey, user.email);
  }

  Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(sessionUserIdKey);
    final name = prefs.getString(sessionUserNameKey);
    final email = prefs.getString(sessionUserEmailKey);
    if (id == null || name == null || email == null) return null;
    return AppUser(id: id, name: name, email: email);
  }

  Future<bool> isLoggedIn() async => (await getCurrentUser()) != null;

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(sessionUserIdKey);
    await prefs.remove(sessionUserNameKey);
    await prefs.remove(sessionUserEmailKey);
  }

  // --- Exercises ---

  Future<List<Exercise>> getExercisesByCategory(String category) async {
    final db = await database;
    final rows = await db.query(
      'exercises',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'id DESC',
    );
    return rows.map(Exercise.fromMap).toList();
  }

  Future<int> insertExercise(Exercise exercise) async {
    final db = await database;
    return db.insert('exercises', exercise.toMap());
  }

  Future<int> deleteExercise(int id) async {
    final db = await database;
    return db.delete('exercises', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = _db;
    _db = null;
    if (db != null) await db.close();
  }
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override
  String toString() => message;
}
