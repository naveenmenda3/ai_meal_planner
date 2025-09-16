import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../common/models/meal_analysis.dart';
import '../../common/models/nutrition_summary.dart';

class MealAnalysisRepository {
  static const _tableName = 'meal_analyses';
  static Database? _database;

  /// Initialize the database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Create and open the database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'meal_analyses.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            calories REAL NOT NULL,
            protein REAL NOT NULL,
            carbs REAL NOT NULL,
            fat REAL NOT NULL,
            fiber REAL NOT NULL,
            ingredients TEXT NOT NULL,
            analyzed_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// Save a meal analysis to the database
  Future<int> saveMealAnalysis(MealAnalysis analysis) async {
    final db = await database;

    return await db.insert(
      _tableName,
      {
        'name': analysis.name,
        'description': analysis.description,
        'calories': analysis.nutrition.calories,
        'protein': analysis.nutrition.protein,
        'carbs': analysis.nutrition.carbs,
        'fat': analysis.nutrition.fat,
        'fiber': analysis.nutrition.fiber,
        'ingredients': analysis.ingredients.join(','),
        'analyzed_at': analysis.analyzedAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get all meal analyses from the database
  Future<List<MealAnalysis>> getAllAnalyses() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(_tableName);

    return maps.map((map) {
      return MealAnalysis(
        name: map['name'] as String,
        description: map['description'] as String,
        nutrition: NutritionSummary(
          calories: map['calories'] as double,
          protein: map['protein'] as double,
          carbs: map['carbs'] as double,
          fat: map['fat'] as double,
          fiber: map['fiber'] as double,
        ),
        ingredients: (map['ingredients'] as String).split(','),
        analyzedAt: DateTime.parse(map['analyzed_at'] as String),
      );
    }).toList();
  }
}
