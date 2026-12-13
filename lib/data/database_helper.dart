import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/quiz.dart';
import '../models/quiz_result.dart';
import '../models/user.dart';

class DatabaseHelper {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

    Future<Database> _initDb() async {
    // 1. Get the directory path
    final path = join(await getDatabasesPath(), 'sdg_quiz.db');
    
    // 2. FORCE DELETE THE OLD BROKEN DATABASE
    await deleteDatabase(path); 

    // 3. Create a brand new one
    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        // 1. QUIZZES TABLE 
        await db.execute('''
          CREATE TABLE quizzes (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            sdg_name TEXT NOT NULL,
            difficulty TEXT NOT NULL,
            description TEXT
          )
        ''');
        
        // 2. RESULTS TABLE
        await db.execute('''
          CREATE TABLE quiz_results (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            quiz_id TEXT NOT NULL,
            score INTEGER NOT NULL,
            total_questions INTEGER NOT NULL,
            completed_at TEXT NOT NULL,
            FOREIGN KEY (quiz_id) REFERENCES quizzes(id) ON DELETE CASCADE
          )
        ''');

        // 3. USERS TABLE
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL,
            password TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // ---------------- QUIZZES ----------------
  Future<void> insertQuiz(Quiz quiz) async {
    final db = await database;
    await db.insert('quizzes', quiz.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Quiz>> getAllQuizzes() async {
    final db = await database;
    final maps = await db.query('quizzes');
    return maps.map((m) => Quiz.fromMap(m)).toList();
  }

  Future<void> updateQuiz(Quiz quiz) async {
    final db = await database;
    await db.update('quizzes', quiz.toMap(), where: 'id = ?', whereArgs: [quiz.id]);
  }

  Future<void> deleteQuiz(String id) async {
    final db = await database;
    await db.delete('quizzes', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- RESULTS ----------------
  Future<void> insertResult(QuizResult result) async {
    final db = await database;
    await db.insert('quiz_results', result.toMap());
  }

  Future<List<QuizResult>> getAllResultsWithQuizInfo() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT r.*, q.title, q.sdg_name
      FROM quiz_results r
      JOIN quizzes q ON r.quiz_id = q.id
      ORDER BY r.completed_at DESC
    ''');
    return maps.map((m) => QuizResult.fromMap(m)).toList();
  }

  Future<int> getCompletedCountBySdg(String sdgName) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT COUNT(*) AS cnt
      FROM quiz_results r
      JOIN quizzes q ON r.quiz_id = q.id
      WHERE q.sdg_name = ?
    ''', [sdgName]);
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ---------------- USERS ----------------
  Future<void> insertUser(User user) async {
    final db = await database;
    await db.insert('users', user.toMap());
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final maps = await db.query('users');
    return maps.map((m) => User.fromMap(m)).toList();
  }

  Future<void> updateUser(User user) async {
    final db = await database;
    await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<void> deleteUser(int id) async {
    final db = await database;
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }
}