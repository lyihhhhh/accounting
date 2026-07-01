import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../database/database_helper.dart';

/// 支出数据状态管理
class ExpenseProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  List<Expense> _expenses = [];
  List<Expense> get expenses => _expenses;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // ==================== 数据操作 ====================

  /// 添加一笔支出
  Future<int> addExpense(Expense expense) async {
    _isLoading = true;
    notifyListeners();

    final id = await _db.insertExpense(expense);

    _isLoading = false;
    notifyListeners();
    return id;
  }

  /// 加载所有支出
  Future<void> loadAllExpenses() async {
    _isLoading = true;
    notifyListeners();

    _expenses = await _db.getAllExpenses();

    _isLoading = false;
    notifyListeners();
  }

  /// 按月份加载支出
  Future<void> loadExpensesByMonth(int year, int month) async {
    _isLoading = true;
    notifyListeners();

    _expenses = await _db.getExpensesByMonth(year, month);

    _isLoading = false;
    notifyListeners();
  }

  /// 更新一笔支出
  Future<void> updateExpense(Expense expense) async {
    await _db.updateExpense(expense);
    await loadAllExpenses();
  }

  /// 删除一笔支出
  Future<void> deleteExpense(int id) async {
    await _db.deleteExpense(id);
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  /// 获取某月总支出
  Future<double> getMonthlyTotal(int year, int month) async {
    return await _db.getMonthlyTotal(year, month);
  }

  /// 获取某月分类汇总
  Future<Map<String, double>> getCategorySummary(int year, int month) async {
    return await _db.getCategorySummary(year, month);
  }

  /// 获取某月每日汇总
  Future<Map<int, double>> getDailySummary(int year, int month) async {
    return await _db.getDailySummary(year, month);
  }
}
