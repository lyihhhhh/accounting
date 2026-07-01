import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_categories.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/amount_keyboard.dart';
import '../widgets/category_picker.dart';

/// 记账页 — 记录支出和收入
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  // 支出和收入使用独立的数字输入
  final TextEditingController _expenseAmountCtrl = TextEditingController();
  final TextEditingController _incomeAmountCtrl = TextEditingController();
  final FocusNode _amountFocusNode = FocusNode();
  final TextEditingController _noteController = TextEditingController();

  bool _isExpense = true;
  late String _selectedPrimary;
  late String _selectedSecondary;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  TextEditingController get _amountController =>
      _isExpense ? _expenseAmountCtrl : _incomeAmountCtrl;

  @override
  void initState() {
    super.initState();
    final cats = AppCategories.getCategories(true);
    _selectedPrimary = cats.first['name'] as String;
    _selectedSecondary =
        AppCategories.getSubCategories(_selectedPrimary, true).first;

    // 监听输入变化，立即刷新 UI
    _expenseAmountCtrl.addListener(_onAmountChanged);
    _incomeAmountCtrl.addListener(_onAmountChanged);

    // 启动时加载数据以获取余额
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().loadAll();
    });
  }

  void _onAmountChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _expenseAmountCtrl.removeListener(_onAmountChanged);
    _incomeAmountCtrl.removeListener(_onAmountChanged);
    _expenseAmountCtrl.dispose();
    _incomeAmountCtrl.dispose();
    _amountFocusNode.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onTypeChanged(bool isExpense) {
    if (_isExpense == isExpense) return;
    setState(() {
      _isExpense = isExpense;
    });
  }

  Future<void> _save() async {
    final ctrl = _amountController;
    final amountText = ctrl.text.trim();
    if (amountText.isEmpty || double.tryParse(amountText) == null) {
      _showSnackBar('请输入有效的金额 💰', isError: true);
      return;
    }

    final amount = double.parse(amountText);
    if (amount <= 0) {
      _showSnackBar('金额必须大于 0 哦~', isError: true);
      return;
    }

    if (amount > 99999999.99) {
      _showSnackBar('金额太大啦，请检查一下~', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final tx = Transaction(
        amount: amount,
        primaryCategory: _selectedPrimary,
        secondaryCategory: _selectedSecondary,
        type: _isExpense ? TransactionType.expense : TransactionType.income,
        date: _selectedDate,
        note:
            _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      );

      await context.read<TransactionProvider>().addTransaction(tx);

      if (!mounted) return;

      // 清空当前输入
      _expenseAmountCtrl.clear();
      _incomeAmountCtrl.clear();
      _noteController.clear();
      setState(() {
        _selectedDate = DateTime.now();
        _isSaving = false;
      });

      final icon = _isExpense ? '💸' : '💰';
      final label = _isExpense ? '支出' : '收入';
      _showSnackBar('🐷 记下了！$icon $label $_selectedPrimary ¥${amount.toStringAsFixed(2)}');
    } catch (e) {
      setState(() => _isSaving = false);
      _showSnackBar('保存失败: $e 😢', isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: '选择日期',
      cancelText: '取消',
      confirmText: '确定',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MM月dd日 EEEE', 'zh_CN').format(_selectedDate);
    final amountText = _amountController.text.isEmpty ? '0' : _amountController.text;
    final balance = context.watch<TransactionProvider>().totalBalance;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildHeader(balance),
                      _buildTypeToggle(),
                      const SizedBox(height: 8),
                      _buildAmountDisplay(amountText),
                      CategoryPicker(
                        selectedPrimary: _selectedPrimary,
                        selectedSecondary: _selectedSecondary,
                        isExpense: _isExpense,
                        onPrimaryChanged: (primary) {
                          setState(() => _selectedPrimary = primary);
                          _selectedSecondary = AppCategories.getSubCategories(
                              primary, _isExpense).first;
                        },
                        onSecondaryChanged: (sub) {
                          setState(() => _selectedSecondary = sub);
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildDateAndNote(dateStr),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              AmountKeyboard(
                controller: _amountController,
                focusNode: _amountFocusNode,
                onKeyTap: () => setState(() {}),
              ),
              const SizedBox(height: 8),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(double balance) {
    final balanceStr = balance >= 0
        ? '¥${balance.toStringAsFixed(2)}'
        : '-¥${(-balance).toStringAsFixed(2)}';
    final balanceColor = balance >= 0 ? AppColors.success : AppColors.error;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          const Text('🐷', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '今天花了什么钱？',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '结余 $balanceStr',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: balanceColor,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            DateFormat('HH:mm').format(DateTime.now()),
            style: const TextStyle(fontSize: 14, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(child: _buildToggleItem(false, '💸 支出')),
            Expanded(child: _buildToggleItem(true, '💰 收入')),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleItem(bool isIncome, String label) {
    final selected = isIncome ? !_isExpense : _isExpense;
    return GestureDetector(
      onTap: () => _onTypeChanged(!isIncome),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? (isIncome ? AppColors.success : AppColors.primary)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            color: selected ? Colors.white : AppColors.textHint,
          ),
        ),
      ),
    );
  }

  Widget _buildAmountDisplay(String amount) {
    String displayAmount;
    try {
      final value = double.parse(amount);
      if (amount.contains('.')) {
        final dotIndex = amount.indexOf('.');
        final decimals = amount.length - dotIndex - 1;
        displayAmount = value.toStringAsFixed(decimals.clamp(0, 2));
        if (displayAmount.endsWith('0') && amount.endsWith('0') && decimals <= 2) {
          displayAmount = displayAmount.replaceAll(RegExp(r'0+$'), '');
          if (displayAmount.endsWith('.')) {
            displayAmount = displayAmount.substring(0, displayAmount.length - 1);
          }
        }
      } else {
        displayAmount = value.toStringAsFixed(0);
      }
    } catch (_) {
      displayAmount = amount;
    }

    final signColor = _isExpense ? AppColors.error : AppColors.success;
    final sign = _isExpense ? '-' : '+';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Column(
        children: [
          const Text(
            '¥',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w300,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                sign,
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w300,
                  color: signColor,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                displayAmount,
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w300,
                  color: AppColors.textPrimary,
                  height: 1.1,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateAndNote(String dateStr) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: _selectDate,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    const Text('📅', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        dateStr,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 4,
            child: TextField(
              controller: _noteController,
              style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: '备注（选填）',
                hintStyle: const TextStyle(fontSize: 13, color: AppColors.textHint),
                prefixIcon:
                    const Text('✏️', style: TextStyle(fontSize: 14)),
                prefixIconConstraints:
                    const BoxConstraints(minWidth: 28, minHeight: 24),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    final label = _isExpense ? '记支出' : '记收入';
    final color = _isExpense ? AppColors.primary : AppColors.success;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: _isSaving ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            disabledBackgroundColor: color.withValues(alpha: 0.6),
            elevation: 4,
            shadowColor: color.withValues(alpha: 0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
            ),
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🐽', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
