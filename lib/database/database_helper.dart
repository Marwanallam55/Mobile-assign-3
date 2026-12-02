import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import 'seed_data.dart';

/// Opens the local SQLite database and holds all the SQL for the app.
/// It is a singleton so the whole app shares one open connection.
class DatabaseHelper {
  static const String _databaseName = 'subway_planner.db';
  static const int _databaseVersion = 1;

  static const String foodItemsTable = 'food_items';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  /// Returns the open database, opening (and creating) it on first use.
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), _databaseName);
    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  /// Runs only the first time the database is created (right after install).
  /// Creates the food_items table and seeds the menu items.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $foodItemsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        cost REAL NOT NULL
      )
    ''');

    await _seedFoodItems(db);
  }

  /// Inserts the starting menu in one batch so it is fast and all-or-nothing.
  Future<void> _seedFoodItems(Database db) async {
    final batch = db.batch();
    for (final item in seedFoodItems) {
      batch.insert(foodItemsTable, item.toMap());
    }
    await batch.commit(noResult: true);
  }

  // ---------------------------------------------------------------------------
  // Food items
  // ---------------------------------------------------------------------------

  /// Gets every menu item, grouped by category and then sorted by name.
  Future<List<FoodItem>> getAllFoodItems() async {
    final db = await database;
    final rows = await db.query(foodItemsTable, orderBy: 'category, name');
    return rows.map((row) => FoodItem.fromMap(row)).toList();
  }
}
