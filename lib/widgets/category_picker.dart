import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_categories.dart';

/// 两级分类选择器 — 支持支出和收入分类切换
class CategoryPicker extends StatefulWidget {
  final String? selectedPrimary;
  final String? selectedSecondary;
  final bool isExpense;
  final ValueChanged<String> onPrimaryChanged;
  final ValueChanged<String> onSecondaryChanged;

  const CategoryPicker({
    super.key,
    this.selectedPrimary,
    this.selectedSecondary,
    required this.isExpense,
    required this.onPrimaryChanged,
    required this.onSecondaryChanged,
  });

  @override
  State<CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<CategoryPicker> {
  late String _selectedPrimary;
  late List<Map<String, dynamic>> _categories;

  @override
  void initState() {
    super.initState();
    _categories = AppCategories.getCategories(widget.isExpense);
    _selectedPrimary = widget.selectedPrimary ?? _categories.first['name'] as String;
  }

  @override
  void didUpdateWidget(CategoryPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isExpense != widget.isExpense) {
      _categories = AppCategories.getCategories(widget.isExpense);
      final newPrimary = _categories.first['name'] as String;
      _selectedPrimary = newPrimary;
      // 延迟到下一帧通知父组件，避免 build 期间 setState
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onPrimaryChanged(newPrimary);
          final subs =
              AppCategories.getSubCategories(newPrimary, widget.isExpense);
          widget.onSecondaryChanged(subs.first);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final subCategories =
        AppCategories.getSubCategories(_selectedPrimary, widget.isExpense);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 一级分类横向滑动
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final name = cat['name'] as String;
              final icon = cat['icon'] as String;
              final isSelected = name == _selectedPrimary;

              return GestureDetector(
                onTap: () {
                  setState(() => _selectedPrimary = name);
                  widget.onPrimaryChanged(name);
                  final subs =
                      AppCategories.getSubCategories(name, widget.isExpense);
                  widget.onSecondaryChanged(subs.first);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 64,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.4)
                            : AppColors.primary.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(icon, style: const TextStyle(fontSize: 24)),
                      const SizedBox(height: 4),
                      Text(
                        name.length > 3 ? '${name.substring(0, 3)}..' : name,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // 二级分类标签流式布局
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: subCategories.map((sub) {
              final isSelected = sub == widget.selectedSecondary;
              return GestureDetector(
                onTap: () => widget.onSecondaryChanged(sub),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.cream,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    sub,
                    style: TextStyle(
                      fontSize: 13,
                      color:
                          isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
