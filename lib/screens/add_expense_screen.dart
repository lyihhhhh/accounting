import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_categories.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/amount_keyboard.dart';
import '../widgets/category_picker.dart';

/// 记账页 — 快速录入支出
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final TextEditingController _amountController = TextEditingController();
  final FocusNode _amountFocusNode = FocusNode();
  final TextEditingController _noteController = TextEditingController();

  String _selectedPrimary = AppCategories.categories[0]['name'] as String;
  String _selectedSecondary =
      AppCategories.getSubCategories(AppCategories.categories[0]['name'] as String).first;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _amountFocusNode.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveExpense() async {
    final amountText = _amountController.text.trim();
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
      final expense = Expense(
        amount: amount,
        primaryCategory: _selectedPrimary,
        secondaryCategory: _selectedSecondary,
        date: _selectedDate,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );

      await context.read<ExpenseProvider>().addExpense(expense);

      if (!mounted) return;

      // 保存成功，重置表单
      _amountController.clear();
      _noteController.clear();
      setState(() {
        _selectedDate = DateTime.now();
        _isSaving = false;
      });

      _showSnackBar('🐷 记下了！$_selectedPrimary - ¥${amount.toStringAsFixed(2)}');
    } catch (e) {
      setState(() => _isSaving = false);
      _showSnackBar('保存失败，请重试 😢', isError: true);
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
    final amountText = _amountController.text.isEmpty
        ? '0'
        : _amountController.text;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // ===== 顶栏：小猪标题 =====
              _buildHeader(),

              // ===== 金额显示区 =====
              _buildAmountDisplay(amountText),

              // ===== 分类选择区 =====
              CategoryPicker(
                selectedPrimary: _selectedPrimary,
                selectedSecondary: _selectedSecondary,
                onPrimaryChanged: (primary) {
                  setState(() {
                    _selectedPrimary = primary;
                    _selectedSecondary =
                        AppCategories.getSubCategories(primary).first;
                  });
                },
                onSecondaryChanged: (sub) {
                  setState(() => _selectedSecondary = sub);
                },
              ),

              const SizedBox(height: 12),

              // ===== 日期和备注 =====
              _buildDateAndNote(dateStr),

              const Spacer(),

              // ===== 金额键盘 =====
              AmountKeyboard(
                controller: _amountController,
                focusNode: _amountFocusNode,
              ),

              const SizedBox(height: 8),

              // ===== 保存按钮 =====
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text('🐷', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 8),
          const Text(
            '今天花了什么钱？',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          // 当前时间
          Text(
            DateFormat('HH:mm').format(DateTime.now()),
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountDisplay(String amount) {
    // 格式化显示金额
    String displayAmount;
    try {
      final value = double.parse(amount);
      if (amount.contains('.')) {
        displayAmount = value.toStringAsFixed(
          amount.endsWith('.') ? 1 : amount.split('.').last.length.clamp(0, 2),
        );
        // 去掉末尾多余的0
        if (displayAmount.endsWith('0') && amount.endsWith('0')) {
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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          const Text(
            '¥',
            style: TextStyle(
              fontSize: 20,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            displayAmount,
            style: const TextStyle(
              fontSize: 52,
              fontWeight: FontWeight.w300,
              color: AppColors.textPrimary,
              height: 1.1,
              letterSpacing: -2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
          // 日期选择
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: _selectDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
          // 备注输入
          Expanded(
            flex: 4,
            child: TextField(
              controller: _noteController,
              style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: '备注（选填）',
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textHint,
                ),
                prefixIcon: const Text('✏️', style: TextStyle(fontSize: 14)),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 28,
                  minHeight: 24,
                ),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: _isSaving ? null : _saveExpense,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
            elevation: 4,
            shadowColor: AppColors.primary.withValues(alpha: 0.4),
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
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('🐽', style: TextStyle(fontSize: 22)),
                    SizedBox(width: 8),
                    Text(
                      '记 一 笔',
                      style: TextStyle(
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
