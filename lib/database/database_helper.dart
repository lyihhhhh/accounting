import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';

/// 数据库帮助类 — 管理 SQLite 数据库的创建、升级和访问
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'zhou_lilv_accounting.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        primary_category TEXT NOT NULL,
        secondary_category TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // ==================== CRUD 操作 ====================

  /// 插入一条支出记录
  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    return await db.insert('expenses', expense.toMap());
  }

  /// 获取所有支出记录（按日期降序）
  Future<List<Expense>> getAllExpenses() async {
    final db = await database;
    final maps = await db.query('expenses', orderBy: 'date DESC, created_at DESC');
    return maps.map((map) => Expense.fromMap(map)).toList();
  }

  /// 按月份获取支出记录
  Future<List<Expense>> getExpensesByMonth(int year, int month) async {
    final db = await database;
    final startDate = '$year-${month.toString().padLeft(2, '0')}-01';
    // 计算下个月第一天
    final endMonth = month == 12 ? 1 : month + 1;
    final endYear = month == 12 ? year + 1 : year;
    final endDate = '$endYear-${endMonth.toString().padLeft(2, '0')}-01';

    final maps = await db.query(
      'expenses',
      where: 'date >= ? AND date < ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date DESC, created_at DESC',
    );
    return maps.map((map) => Expense.fromMap(map)).toList();
  }

  /// 更新一条支出记录
  Future<int> updateExpense(Expense expense) async {
    final db = await database;
    return await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  /// 删除一条支出记录
  Future<int> deleteExpense(int id) async {
    final db = await database;
    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 获取某月总支出
  Future<double> getMonthlyTotal(int year, int month) async {
    final expenses = await getExpensesByMonth(year, month);
    double total = 0;
    for (final e in expenses) {
      total += e.amount;
    }
    return total;
  }

  /// 获取某月分类汇总（用于饼图）
  Future<Map<String, double>> getCategorySummary(int year, int month) async {
    final expenses = await getExpensesByMonth(year, month);
    final Map<String, double> summary = {};
    for (final e in expenses) {
      final current = summary[e.primaryCategory] ?? 0.0;
      summary[e.primaryCategory] = current + e.amount;
    }
    return summary;
  }

  /// 获取某月每日支出汇总（用于折线图）
  Future<Map<int, double>> getDailySummary(int year, int month) async {
    final expenses = await getExpensesByMonth(year, month);
    final Map<int, double> summary = {};
    for (final e in expenses) {
      final current = summary[e.date.day] ?? 0.0;
      summary[e.date.day] = current + e.amount;
    }
    return summary;
  }
}
