/// 支出记录数据模型
class Expense {
  final int? id;
  final double amount;
  final String primaryCategory;
  final String secondaryCategory;
  final DateTime date;
  final String? note;
  final DateTime createdAt;

  Expense({
    this.id,
    required this.amount,
    required this.primaryCategory,
    required this.secondaryCategory,
    required this.date,
    this.note,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// 从数据库 Map 创建
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      primaryCategory: map['primary_category'] as String,
      secondaryCategory: map['secondary_category'] as String,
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
      'date': date.toIso8601String().split('T').first,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// 复制并修改部分字段
  Expense copyWith({
    int? id,
    double? amount,
    String? primaryCategory,
    String? secondaryCategory,
    DateTime? date,
    String? note,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      primaryCategory: primaryCategory ?? this.primaryCategory,
      secondaryCategory: secondaryCategory ?? this.secondaryCategory,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Expense(id: $id, amount: $amount, category: $primaryCategory/$secondaryCategory, date: $date)';
  }
}
