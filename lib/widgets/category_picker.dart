import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_categories.dart';

/// 两级分类选择器 — 一级大类横向滑动 + 二级小类网格展示
class CategoryPicker extends StatefulWidget {
  final String? selectedPrimary;
  final String? selectedSecondary;
  final ValueChanged<String> onPrimaryChanged;
  final ValueChanged<String> onSecondaryChanged;

  const CategoryPicker({
    super.key,
    this.selectedPrimary,
    this.selectedSecondary,
    required this.onPrimaryChanged,
    required this.onSecondaryChanged,
  });

  @override
  State<CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<CategoryPicker> {
  late String _selectedPrimary;

  @override
  void initState() {
    super.initState();
    _selectedPrimary =
        widget.selectedPrimary ?? AppCategories.categories.first['name'] as String;
  }

  @override
  Widget build(BuildContext context) {
    final subCategories = AppCategories.getSubCategories(_selectedPrimary);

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
            itemCount: AppCategories.categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final cat = AppCategories.categories[index];
              final name = cat['name'] as String;
              final icon = cat['icon'] as String;
              final isSelected = name == _selectedPrimary;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedPrimary = name;
                  });
                  widget.onPrimaryChanged(name);
                  // 自动选择第一个二级分类
                  final subs = AppCategories.getSubCategories(name);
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
                          color: isSelected ? Colors.white : AppColors.textSecondary,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.cream,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    sub,
                    style: TextStyle(
                      fontSize: 13,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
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
