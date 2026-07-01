import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../constants/app_categories.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/amount_keyboard.dart';
import '../widgets/category_picker.dart';
import '../widgets/particles.dart';

/// 记账页 — 收入暖色渐变 + 金币粒子 / 支出冷色渐变 + 雪花 + 抖动
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final TextEditingController _expenseAmountCtrl = TextEditingController();
  final TextEditingController _incomeAmountCtrl = TextEditingController();
  final FocusNode _amountFocusNode = FocusNode();
  final TextEditingController _noteController = TextEditingController();

  bool _isExpense = true;
  late String _selectedPrimary;
  late String _selectedSecondary;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  // 抖动控制器
  final GlobalKey<ShakeWidgetState> _shakeKey = GlobalKey();

  TextEditingController get _amountController =>
      _isExpense ? _expenseAmountCtrl : _incomeAmountCtrl;

  @override
  void initState() {
    super.initState();
    final cats = AppCategories.getCategories(true);
    _selectedPrimary = cats.first['name'] as String;
    _selectedSecondary =
        AppCategories.getSubCategories(_selectedPrimary, true).first;
    _expenseAmountCtrl.addListener(_onAmountChanged);
    _incomeAmountCtrl.addListener(_onAmountChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().loadAll();
    });
  }

  void _onAmountChanged() => setState(() {});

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
    // 切换到支出时触发抖动
    if (isExpense && !_isExpense) {
      _shakeKey.currentState?.shake();
    }
    final cats = AppCategories.getCategories(isExpense);
    final newPrimary = cats.first['name'] as String;
    setState(() {
      _isExpense = isExpense;
      _selectedPrimary = newPrimary;
      _selectedSecondary =
          AppCategories.getSubCategories(newPrimary, isExpense).first;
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

      _expenseAmountCtrl.clear();
      _incomeAmountCtrl.clear();
      _noteController.clear();
      setState(() {
        _selectedDate = DateTime.now();
        _isSaving = false;
      });

      final icon = _isExpense ? '💸' : '💰';
      final label = _isExpense ? '支出' : '收入';
      _showSnackBar('🐖 记下了！$icon $label $_selectedPrimary ¥${amount.toStringAsFixed(2)}');
    } catch (e) {
      setState(() => _isSaving = false);
      _showSnackBar('保存失败 😢', isError: true);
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
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  // 收入暖色渐变背景色
  Color get _bgColor1 =>
      _isExpense ? const Color(0xFFE8F0FE) : const Color(0xFFFFF5E1);
  Color get _bgColor2 =>
      _isExpense ? const Color(0xFFD4E4FC) : const Color(0xFFFFE0B2);
  Color get _bgColor3 =>
      _isExpense ? const Color(0xFFC5D9F8) : const Color(0xFFFFCC80);

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MM月dd日 EEEE', 'zh_CN').format(_selectedDate);
    final amountText =
        _amountController.text.isEmpty ? '0' : _amountController.text;
    final balance = context.watch<TransactionProvider>().totalBalance;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_bgColor1, _bgColor2, _bgColor3],
            ),
          ),
          child: Stack(
            children: [
              // 粒子特效层
              Positioned.fill(
                child: ParticleEffect(
                  isWarm: !_isExpense,
                  particleCount: _isExpense ? 20 : 35,
                ),
              ),
              // 主内容
              SafeArea(
                child: ShakeWidget(
                  key: _shakeKey,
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
                                  setState(() {
                                    _selectedPrimary = primary;
                                    _selectedSecondary =
                                        AppCategories.getSubCategories(
                                                primary, _isExpense)
                                            .first;
                                  });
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
    final titleStyle = TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
      fontFamily: 'SimSun',
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          const Text('🐖', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_isExpense ? '钱钱飞走了~ 😢' : '钱钱进来了~ 🎉',
                  style: titleStyle),
              Text('结余 $balanceStr',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: balanceColor)),
            ],
          ),
          const Spacer(),
          Text(DateFormat('HH:mm').format(DateTime.now()),
              style: const TextStyle(fontSize: 14, color: AppColors.textHint)),
        ],
      ),
    );
  }

  Widget _buildTypeToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: (_isExpense ? const Color(0xFF90CAF9) : AppColors.primary)
                  .withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, 3),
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
    final bgColor = selected
        ? (isIncome ? AppColors.success : const Color(0xFF5C8DD8))
        : Colors.transparent;

    return GestureDetector(
      onTap: () => _onTypeChanged(!isIncome),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: bgColor.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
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

    final signColor = _isExpense
        ? const Color(0xFF5C6BC0)
        : const Color(0xFFFF8F00);
    final sign = _isExpense ? '-' : '+';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Column(
        children: [
          const Text('¥',
              style: TextStyle(
                  fontSize: 18,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w300)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(sign,
                  style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w300,
                      color: signColor)),
              const SizedBox(width: 4),
              Text(displayAmount,
                  style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w300,
                      color: AppColors.textPrimary,
                      height: 1.1),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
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
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    const Text('📅', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(dateStr,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textPrimary),
                          overflow: TextOverflow.ellipsis),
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
              style:
                  const TextStyle(fontSize: 13, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: '备注（选填）',
                hintStyle:
                    const TextStyle(fontSize: 13, color: AppColors.textHint),
                prefixIcon:
                    const Text('✏️', style: TextStyle(fontSize: 14)),
                prefixIconConstraints:
                    const BoxConstraints(minWidth: 28, minHeight: 24),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.9),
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
    final color = _isExpense
        ? const Color(0xFF5C8DD8)
        : const Color(0xFFFF9800);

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
                    Text(label,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 4)),
                  ],
                ),
        ),
      ),
    );
  }
}
