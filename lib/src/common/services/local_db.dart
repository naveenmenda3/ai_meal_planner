import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/meal_analysis.dart';
import '../models/meal_plan_response.dart';
import '../../features/planner/models/meal_plan_preferences.dart';

class LocalDbService {
  static const _dbName = 'meal_planner.db';
  static const _analysesTable = 'meal_analyses';
  static const _plansTable = 'meal_plans';
  static const _dbVersion = 2;

  static Database? _database;

  /// Get the database instance, creating it if necessary
  Future<Database> get database async {
    _database ??= await _initDb();
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_analysesTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            data TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE $_plansTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            preferences TEXT NOT NULL,
            plan_data TEXT NOT NULL,
            is_accepted INTEGER DEFAULT 0,
            created_at INTEGER NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE $_plansTable (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              preferences TEXT NOT NULL,
              plan_data TEXT NOT NULL,
              is_accepted INTEGER DEFAULT 0,
              created_at INTEGER NOT NULL
            )
          ''');
        }
      },
    );
  }

  /// Insert a new meal analysis
  Future<int> insertMealAnalysis(MealAnalysis analysis) async {
    final db = await database;

    return await db.insert(
      _analysesTable,
      {
        'data': jsonEncode(analysis.toJson()),
        'created_at': analysis.analyzedAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get all meal analyses
  Future<List<MealAnalysis>> getAllAnalyses() async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      _analysesTable,
      orderBy: 'created_at DESC',
    );

    return maps.map((map) {
      final data = jsonDecode(map['data'] as String) as Map<String, dynamic>;
      final analysis = MealAnalysis.fromJson(data);
      return analysis.copyWith(id: map['id'] as int?);
    }).toList();
  }

  /// Delete a meal analysis by id
  Future<int> deleteAnalysis(int id) async {
    final db = await database;

    return await db.delete(
      _analysesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Insert a meal plan with preferences
  Future<int> insertMealPlan(MealPlanResponse plan, MealPlanPreferences preferences) async {
    final db = await database;

    return await db.insert(
      _plansTable,
      {
        'preferences': jsonEncode(preferences.toJson()),
        'plan_data': jsonEncode(plan.toJson()),
        'is_accepted': 0,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Mark a meal plan as accepted
  Future<int> markPlanAsAccepted(int id) async {
    final db = await database;

    return await db.update(
      _plansTable,
      {'is_accepted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get all meal plans
  Future<List<MealPlanResponse>> getAllMealPlans() async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      _plansTable,
      orderBy: 'created_at DESC',
    );

    return maps.map((map) {
      final planData = jsonDecode(map['plan_data'] as String) as Map<String, dynamic>;
      return MealPlanResponse.fromJson(planData);
    }).toList();
  }

  /// Close the database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
