/// 交易类型枚举
enum TransactionType {
  expense, // 支出
  income,  // 收入
}

/// 收支记录数据模型（统一管理支出和收入）
class Transaction {
  final int? id;
  final double amount;
  final String primaryCategory;
  final String secondaryCategory;
  final TransactionType type;
  final DateTime date;
  final String? note;
  final DateTime createdAt;

  Transaction({
    this.id,
    required this.amount,
    required this.primaryCategory,
    required this.secondaryCategory,
    required this.type,
    required this.date,
    this.note,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// 是否是支出
  bool get isExpense => type == TransactionType.expense;

  /// 是否是收入
  bool get isIncome => type == TransactionType.income;

  /// 带符号的金额（支出为负数，收入为正数）
  double get signedAmount => isExpense ? -amount : amount;

  /// 从数据库 Map 创建
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      primaryCategory: map['primary_category'] as String,
      secondaryCategory: map['secondary_category'] as String,
      type: map['type'] as String == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// 转为数据库 Map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'amount': amount,
      'primary_category': primaryCategory,
      'secondary_category': secondaryCategory,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'date': date.toIso8601String().split('T').first,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// 复制并修改部分字段
  Transaction copyWith({
    int? id,
    double? amount,
    String? primaryCategory,
    String? secondaryCategory,
    TransactionType? type,
    DateTime? date,
    String? note,
    DateTime? createdAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      primaryCategory: primaryCategory ?? this.primaryCategory,
      secondaryCategory: secondaryCategory ?? this.secondaryCategory,
      type: type ?? this.type,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    final sign = isExpense ? '-' : '+';
    return 'Transaction(id: $id, $sign¥$amount, ${isExpense ? "支出" : "收入"}: $primaryCategory/$secondaryCategory, date: $date)';
  }
}

// 保留旧类名作为别名，兼容已有代码
typedef Expense = Transaction;
