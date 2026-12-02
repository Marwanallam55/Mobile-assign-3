import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import '../models/order_plan.dart';
import 'seed_data.dart';

/// Opens the local SQLite database and holds all the SQL for the app.
/// It is a singleton so the whole app shares one open connection.
class DatabaseHelper {
  static const String _databaseName = 'subway_planner.db';
  static const int _databaseVersion = 1;

  static const String foodItemsTable = 'food_items';
  static const String orderPlansTable = 'order_plans';
  static const String orderPlanItemsTable = 'order_plan_items';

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
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  /// Foreign keys are off by default in SQLite, so turn them on to make
  /// ON DELETE CASCADE work for order_plan_items.
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Runs only the first time the database is created (right after install).
  /// Creates the three tables and seeds the menu items.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $foodItemsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        cost REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $orderPlansTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_date TEXT NOT NULL UNIQUE,
        target_cost REAL NOT NULL,
        total_cost REAL NOT NULL
      )
    ''');

    // Each row is one item inside a plan. The name and cost are copied in, so
    // an old plan still shows correctly if the menu item is edited or deleted.
    await db.execute('''
      CREATE TABLE $orderPlanItemsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL,
        food_item_id INTEGER,
        item_name TEXT NOT NULL,
        item_cost REAL NOT NULL,
        FOREIGN KEY (plan_id) REFERENCES $orderPlansTable (id)
          ON DELETE CASCADE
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

  /// Adds a new menu item and returns its new id.
  Future<int> insertFoodItem(FoodItem item) async {
    final db = await database;
    return db.insert(foodItemsTable, item.toMap());
  }

  /// Updates an existing menu item. Returns how many rows changed.
  Future<int> updateFoodItem(FoodItem item) async {
    final db = await database;
    return db.update(
      foodItemsTable,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Deletes a menu item by id. Saved plans keep their own copy of the item.
  Future<int> deleteFoodItem(int id) async {
    final db = await database;
    return db.delete(foodItemsTable, where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // Order plans
  // ---------------------------------------------------------------------------

  /// Saves a plan and its items inside one transaction so we never end up
  /// with a plan that has only some of its items. Returns the new plan id.
  Future<int> insertOrderPlan(OrderPlan plan) async {
    final db = await database;
    return db.transaction((txn) async {
      final planId = await txn.insert(orderPlansTable, plan.toMap());
      await _insertPlanItems(txn, planId, plan.items);
      return planId;
    });
  }

  /// Finds the plan saved for one date (yyyy-MM-dd), or null if there isn't one.
  Future<OrderPlan?> getOrderPlanByDate(String planDate) async {
    final db = await database;
    final rows = await db.query(
      orderPlansTable,
      where: 'plan_date = ?',
      whereArgs: [planDate],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    final items = await _getPlanItems(db, rows.first['id'] as int);
    return OrderPlan.fromMap(rows.first, items);
  }

  /// Finds one plan by its id, or null if it was deleted.
  Future<OrderPlan?> getOrderPlanById(int id) async {
    final db = await database;
    final rows = await db.query(
      orderPlansTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    final items = await _getPlanItems(db, id);
    return OrderPlan.fromMap(rows.first, items);
  }

  /// Gets every saved plan, newest date first.
  Future<List<OrderPlan>> getAllOrderPlans() async {
    final db = await database;
    final rows = await db.query(orderPlansTable, orderBy: 'plan_date DESC');
    final plans = <OrderPlan>[];
    for (final row in rows) {
      final items = await _getPlanItems(db, row['id'] as int);
      plans.add(OrderPlan.fromMap(row, items));
    }
    return plans;
  }

  /// Updates a plan's date/target and replaces its items with the new list.
  Future<void> updateOrderPlan(OrderPlan plan) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        orderPlansTable,
        plan.toMap(),
        where: 'id = ?',
        whereArgs: [plan.id],
      );
      await txn.delete(
        orderPlanItemsTable,
        where: 'plan_id = ?',
        whereArgs: [plan.id],
      );
      await _insertPlanItems(txn, plan.id!, plan.items);
    });
  }

  /// Deletes a plan. Its items are removed by ON DELETE CASCADE.
  Future<int> deleteOrderPlan(int id) async {
    final db = await database;
    return db.delete(orderPlansTable, where: 'id = ?', whereArgs: [id]);
  }

  /// Writes the item rows for one plan.
  Future<void> _insertPlanItems(
      Transaction txn, int planId, List<FoodItem> items) async {
    for (final item in items) {
      await txn.insert(orderPlanItemsTable, {
        'plan_id': planId,
        'food_item_id': item.id,
        'item_name': item.name,
        'item_cost': item.cost,
      });
    }
  }

  /// Reads the items for one plan and turns them back into FoodItems.
  Future<List<FoodItem>> _getPlanItems(Database db, int planId) async {
    final rows = await db.query(
      orderPlanItemsTable,
      where: 'plan_id = ?',
      whereArgs: [planId],
      orderBy: 'id',
    );
    return rows
        .map((row) => FoodItem(
              id: row['food_item_id'] as int?,
              name: row['item_name'] as String,
              category: '',
              cost: (row['item_cost'] as num).toDouble(),
            ))
        .toList();
  }
}
