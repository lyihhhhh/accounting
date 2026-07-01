import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/expense.dart';

/// 数据库帮助类 — JSON 文件存储（跨平台，零依赖编译）
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  List<Transaction> _cache = [];
  bool _loaded = false;
  int _nextId = 0;

  Future<String> get _filePath async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/zhou_lilv_data.json';
  }

  /// 初始化：从文件加载数据
  Future<void> init() async {
    if (_loaded) return;
    try {
      final file = File(await _filePath);
      if (await file.exists()) {
        final content = await file.readAsString();
        final List<dynamic> jsonList = jsonDecode(content);
        _cache = jsonList
            .map((m) => Transaction.fromMap(Map<String, dynamic>.from(m)))
            .toList();
        // 计算下一个 ID
        if (_cache.isNotEmpty) {
          _nextId = _cache.map((t) => t.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
        }
      }
    } catch (_) {
      _cache = [];
    }
    _loaded = true;
  }

  /// 保存数据到文件
  Future<void> _saveToFile() async {
    final file = File(await _filePath);
    final jsonList = _cache.map((t) => t.toMap()).toList();
    await file.writeAsString(jsonEncode(jsonList));
  }

  // ==================== CRUD 操作 ====================

  /// 插入一条收支记录
  Future<int> insert(Transaction tx) async {
    await init();
    final newTx = tx.copyWith(id: _nextId++);
    _cache.add(newTx);
    await _saveToFile();
    return newTx.id!;
  }

  /// 获取所有记录（按日期降序）
  Future<List<Transaction>> getAll() async {
    await init();
    final list = List<Transaction>.from(_cache)
      ..sort((a, b) {
        final cmp = b.date.compareTo(a.date);
        return cmp != 0 ? cmp : b.createdAt.compareTo(a.createdAt);
      });
    return list;
  }

  /// 按月份获取记录
  Future<List<Transaction>> getByMonth(int year, int month) async {
    await init();
    final startDate = DateTime(year, month, 1);
    final endDate = month == 12
        ? DateTime(year + 1, 1, 1)
        : DateTime(year, month + 1, 1);

    final list = _cache.where((t) {
      return !t.date.isBefore(startDate) && t.date.isBefore(endDate);
    }).toList()
      ..sort((a, b) {
        final cmp = b.date.compareTo(a.date);
        return cmp != 0 ? cmp : b.createdAt.compareTo(a.createdAt);
      });
    return list;
  }

  /// 更新一条记录
  Future<void> update(Transaction tx) async {
    await init();
    final index = _cache.indexWhere((t) => t.id == tx.id);
    if (index >= 0) {
      _cache[index] = tx;
      await _saveToFile();
    }
  }

  /// 删除一条记录
  Future<void> delete(int id) async {
    await init();
    _cache.removeWhere((t) => t.id == id);
    await _saveToFile();
  }

  /// 获取某月总支出
  Future<double> getMonthlyExpense(int year, int month) async {
    final list = await getByMonth(year, month);
    double total = 0;
    for (final tx in list) {
      if (tx.isExpense) total += tx.amount;
    }
    return total;
  }

  /// 获取某月总收入
  Future<double> getMonthlyIncome(int year, int month) async {
    final list = await getByMonth(year, month);
    double total = 0;
    for (final tx in list) {
      if (tx.isIncome) total += tx.amount;
    }
    return total;
  }

  /// 获取总结余（所有时间）
  Future<double> getTotalBalance() async {
    final list = await getAll();
    double income = 0;
    double expense = 0;
    for (final tx in list) {
      if (tx.isIncome) {
        income += tx.amount;
      } else {
        expense += tx.amount;
      }
    }
    return income - expense;
  }

  /// 获取某月分类汇总
  Future<Map<String, double>> getCategorySummary(
      int year, int month, TransactionType type) async {
    final list = await getByMonth(year, month);
    final Map<String, double> summary = {};
    for (final tx in list) {
      if (tx.type == type) {
        summary[tx.primaryCategory] =
            (summary[tx.primaryCategory] ?? 0) + tx.amount;
      }
    }
    return summary;
  }

  /// 获取某月每日汇总
  Future<Map<int, double>> getDailySummary(int year, int month,
      {TransactionType? type}) async {
    final list = await getByMonth(year, month);
    final Map<int, double> summary = {};
    for (final tx in list) {
      if (type == null || tx.type == type) {
        final day = tx.date.day;
        final amount = type == null ? tx.signedAmount : tx.amount;
        summary[day] = (summary[day] ?? 0) + amount;
      }
    }
    return summary;
  }

  /// 清空所有数据
  Future<void> clearAll() async {
    _cache.clear();
    _nextId = 0;
    await _saveToFile();
  }
}
