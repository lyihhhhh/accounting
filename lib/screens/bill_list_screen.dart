import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_categories.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';

/// 账单列表页
class BillListScreen extends StatefulWidget {
  const BillListScreen({super.key});

  @override
  State<BillListScreen> createState() => BillListScreenState();
}

class BillListScreenState extends State<BillListScreen> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month);
    // 首次加载由 MainShell 触发
  }

  void _prevMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
    _loadData();
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    });
    _loadData();
  }

  void _loadData() {
    context.read<TransactionProvider>().loadByMonth(
          _currentMonth.year,
          _currentMonth.month,
        );
  }

  void _deleteTransaction(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('删除后不可恢复，确定要删除这条记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              context.read<TransactionProvider>().deleteTransaction(id);
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  void _editTransaction(Transaction tx) {
    _showEditSheet(tx);
  }

  void _showEditSheet(Transaction tx) {
    final amountCtrl = TextEditingController(text: tx.amount.toString());
    final noteCtrl = TextEditingController(text: tx.note ?? '');
    DateTime date = tx.date;
    String primary = tx.primaryCategory;
    String secondary = tx.secondaryCategory;
    bool isExpense = tx.isExpense;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          height: MediaQuery.of(ctx).size.height * 0.75,
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textHint,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text('✏️ 编辑记录',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('取消'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _buildMiniToggle(setSheetState, false, isExpense,
                              (v) => isExpense = v),
                          const SizedBox(width: 8),
                          _buildMiniToggle(setSheetState, true, !isExpense,
                              (v) => isExpense = !v),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: amountCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '金额 ¥',
                          prefixIcon: Icon(Icons.monetization_on_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: primary,
                        decoration: const InputDecoration(labelText: '一级分类'),
                        items: AppCategories.getCategories(isExpense)
                            .map((c) => DropdownMenuItem(
                                value: c['name'] as String,
                                child: Text('${c['icon']} ${c['name']}')))
                            .toList(),
                        onChanged: (v) {
                          setSheetState(() {
                            primary = v!;
                            secondary = AppCategories.getSubCategories(
                                    primary, isExpense)
                                .first;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: secondary,
                        decoration: const InputDecoration(labelText: '二级分类'),
                        items: AppCategories.getSubCategories(primary, isExpense)
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (v) {
                          setSheetState(() => secondary = v!);
                        },
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Text('📅', style: TextStyle(fontSize: 22)),
                        title: Text(DateFormat('yyyy年MM月dd日').format(date)),
                        trailing: const Icon(Icons.edit_calendar),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: date,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setSheetState(() => date = picked);
                          }
                        },
                      ),
                      TextField(
                        controller: noteCtrl,
                        decoration: const InputDecoration(
                          labelText: '备注',
                          prefixIcon: Icon(Icons.edit_note),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () async {
                            final amt = double.tryParse(amountCtrl.text.trim());
                            if (amt == null || amt <= 0) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(content: Text('请输入有效金额')),
                              );
                              return;
                            }
                            final updated = tx.copyWith(
                              amount: amt,
                              primaryCategory: primary,
                              secondaryCategory: secondary,
                              type: isExpense
                                  ? TransactionType.expense
                                  : TransactionType.income,
                              date: date,
                              note: noteCtrl.text.trim().isEmpty
                                  ? null
                                  : noteCtrl.text.trim(),
                            );
                            await context
                                .read<TransactionProvider>()
                                .updateTransaction(updated);
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: const Text('保存修改'),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniToggle(
      StateSetter setSheetState, bool value, bool selected, Function(bool) onChanged) {
    final label = value ? '💰 收入' : '💸 支出';
    return Expanded(
      child: GestureDetector(
        onTap: () => setSheetState(() => onChanged(!value)),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? (value ? AppColors.success : AppColors.primary)
                : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: selected ? Colors.transparent : AppColors.divider),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                  fontSize: 13,
                  color: selected ? Colors.white : AppColors.textHint,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final transactions = provider.transactions;

    final Map<String, List<Transaction>> grouped = {};
    for (final tx in transactions) {
      final key = DateFormat('MM月dd日 EEEE', 'zh_CN').format(tx.date);
      grouped.putIfAbsent(key, () => []).add(tx);
    }

    final monthLabel = DateFormat('yyyy年MM月', 'zh_CN').format(_currentMonth);

    double monthExpense = 0, monthIncome = 0;
    for (final tx in transactions) {
      if (tx.isExpense) {
        monthExpense += tx.amount;
      } else {
        monthIncome += tx.amount;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildMonthHeader(monthLabel, monthExpense, monthIncome),
            Expanded(
              child: transactions.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: grouped.length,
                      itemBuilder: (context, index) {
                        final key = grouped.keys.elementAt(index);
                        final list = grouped[key]!;
                        return _buildDateGroup(key, list);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthHeader(String label, double expense, double income) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: _prevMonth,
                icon: const Icon(Icons.chevron_left, color: Colors.white),
              ),
              Text(label,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              IconButton(
                onPressed: _currentMonth.isBefore(DateTime.now())
                    ? _nextMonth
                    : null,
                icon: Icon(Icons.chevron_right,
                    color: _currentMonth.isBefore(DateTime.now())
                        ? Colors.white
                        : Colors.white38),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildSummaryItem('支出', '¥${expense.toStringAsFixed(0)}', Colors.white70),
              Container(width: 1, height: 30, color: Colors.white24),
              _buildSummaryItem('收入', '¥${income.toStringAsFixed(0)}', const Color(0xFFB8F0C8)),
              Container(width: 1, height: 30, color: Colors.white24),
              _buildSummaryItem('结余', '¥${(income - expense).toStringAsFixed(0)}',
                  (income - expense) >= 0 ? const Color(0xFFB8F0C8) : Colors.white70),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildDateGroup(String dateLabel, List<Transaction> list) {
    final dayExpense = list.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);
    final dayIncome = list.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(dateLabel,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary)),
              const Spacer(),
              if (dayExpense > 0)
                Text('支 ¥${dayExpense.toStringAsFixed(0)}  ',
                    style: const TextStyle(fontSize: 12, color: AppColors.error)),
              if (dayIncome > 0)
                Text('收 ¥${dayIncome.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.success)),
            ],
          ),
          const SizedBox(height: 6),
          ...list.map((tx) => _buildTransactionCard(tx)),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(Transaction tx) {
    final icon = AppCategories.getIcon(tx.primaryCategory, tx.isExpense);
    final sign = tx.isExpense ? '-' : '+';
    final amountColor = tx.isExpense ? AppColors.error : AppColors.success;
    final typeLabel = tx.isExpense ? '支出' : '收入';

    return Dismissible(
      key: Key('bill_${tx.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        _deleteTransaction(tx.id!);
        return false;
      },
      child: GestureDetector(
        onTap: () => _editTransaction(tx),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tx.isExpense
                      ? AppColors.cream
                      : AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(icon, style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$typeLabel · ${tx.primaryCategory}',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textSecondary)),
                    if (tx.note != null && tx.note!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(tx.note!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textHint)),
                    ],
                  ],
                ),
              ),
              Text(
                '$sign¥${tx.amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: amountColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🐖', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 16),
          const Text('这个月还没有记录哦~',
              style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textHint,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
