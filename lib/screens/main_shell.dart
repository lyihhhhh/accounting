import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../providers/expense_provider.dart';
import '../widgets/flying_pig.dart';
import 'add_expense_screen.dart';
import 'bill_list_screen.dart';
import 'statistics_screen.dart';
import 'profile_screen.dart';

/// 主框架 — 底部导航 + 飞猪切换动画
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  int _previousIndex = 0;

  static const _icons = ['📝', '📋', '📊', '👤'];
  static const _labels = ['记账', '账单', '统计', '我的'];

  final GlobalKey<BillListScreenState> _billKey = GlobalKey();
  final GlobalKey<StatisticsScreenState> _statsKey = GlobalKey();

  void switchToTab(int index) {
    if (_currentIndex == index) return;
    _previousIndex = _currentIndex;
    setState(() => _currentIndex = index);
    _onTabChanged(index);
  }

  void _onTabChanged(int index) {
    final provider = context.read<TransactionProvider>();
    final now = DateTime.now();
    if (index == 1) {
      provider.loadByMonth(now.year, now.month);
    } else if (index == 2) {
      _statsKey.currentState?.reload();
    } else if (index == 0) {
      provider.loadAll();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FlyingPigOverlay(
        currentIndex: _previousIndex,
        targetIndex: _currentIndex,
        child: IndexedStack(
          index: _currentIndex,
          children: [
            const AddExpenseScreen(),
            BillListScreen(key: _billKey),
            StatisticsScreen(key: _statsKey),
            const ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                for (int i = 0; i < 4; i++)
                  Expanded(child: _buildNavItem(i, _icons[i], _labels[i])),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, String icon, String label) {
    final isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () => switchToTab(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.primary : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
