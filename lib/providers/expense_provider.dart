import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../database/database_helper.dart';

/// 收支数据状态管理
class TransactionProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  List<Transaction> _transactions = [];
  List<Transaction> get transactions => _transactions;

  double _totalBalance = 0;
  double get totalBalance => _totalBalance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // ==================== 数据操作 ====================

  /// 添加一笔收支记录
  Future<int> addTransaction(Transaction tx) async {
    _isLoading = true;
    notifyListeners();

    final id = await _db.insert(tx);
    await _loadBalance();

    _isLoading = false;
    notifyListeners();
    return id;
  }

  /// 加载所有记录
  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    _transactions = await _db.getAll();
    await _loadBalance();

    _isLoading = false;
    notifyListeners();
  }

  /// 按月份加载
  Future<void> loadByMonth(int year, int month) async {
    _isLoading = true;
    notifyListeners();

    _transactions = await _db.getByMonth(year, month);
    await _loadBalance();

    _isLoading = false;
    notifyListeners();
  }

  /// 更新一条记录
  Future<void> updateTransaction(Transaction tx) async {
    await _db.update(tx);
    await loadAll();
  }

  /// 删除一条记录
  Future<void> deleteTransaction(int id) async {
    await _db.delete(id);
    _transactions.removeWhere((e) => e.id == id);
    await _loadBalance();
    notifyListeners();
  }

  /// 加载余额
  Future<void> _loadBalance() async {
    _totalBalance = await _db.getTotalBalance();
  }

  /// 获取某月总支出
  Future<double> getMonthlyExpense(int year, int month) async {
    return await _db.getMonthlyExpense(year, month);
  }

  /// 获取某月总收入
  Future<double> getMonthlyIncome(int year, int month) async {
    return await _db.getMonthlyIncome(year, month);
  }

  /// 获取某月分类汇总
  Future<Map<String, double>> getCategorySummary(
      int year, int month, TransactionType type) async {
    return await _db.getCategorySummary(year, month, type);
  }

  /// 获取某月每日汇总
  Future<Map<int, double>> getDailySummary(int year, int month,
      {TransactionType? type}) async {
    return await _db.getDailySummary(year, month, type: type);
  }
}

// 保留旧类名作为别名
typedef ExpenseProvider = TransactionProvider;
