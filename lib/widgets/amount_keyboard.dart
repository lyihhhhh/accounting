import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// 自定义金额输入键盘（模拟计算器风格）
class AmountKeyboard extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onKeyTap;

  const AmountKeyboard({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onKeyTap,
  });

  void _handleKey(String key) {
    final text = controller.text;

    switch (key) {
      case '⌫':
        // 退格：删除最后一个字符
        if (text.isNotEmpty) {
          final newText = text.substring(0, text.length - 1);
          controller.text = newText;
          controller.selection = TextSelection.collapsed(offset: newText.length);
        }
        break;
      case 'C':
        // 清空
        controller.clear();
        break;
      case '.':
        // 小数点
        if (!text.contains('.') && text.isNotEmpty) {
          controller.text = '$text.';
          controller.selection = TextSelection.collapsed(offset: controller.text.length);
        } else if (text.isEmpty) {
          controller.text = '0.';
          controller.selection = TextSelection.collapsed(offset: 3);
        }
        break;
      default:
        // 数字键
        if (text.isEmpty || text == '0') {
          // 首位
          controller.text = key;
        } else {
          // 限制长度
          if (text.contains('.')) {
            final parts = text.split('.');
            if (parts.length == 2 && parts[1].length >= 2) return; // 最多2位小数
            if (text.replaceAll('.', '').length >= 10) return;
          } else {
            if (text.length >= 10) return; // 最多10位整数
          }
          controller.text = text + key;
        }
        controller.selection = TextSelection.collapsed(offset: controller.text.length);
        break;
    }

    // 通知父组件刷新
    onKeyTap();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildRow(['1', '2', '3', '⌫']),
        _buildRow(['4', '5', '6', 'C']),
        _buildRow(['7', '8', '9', '.']),
        _buildRow(['0']),
      ],
    );
  }

  Widget _buildRow(List<String> keys) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: keys.map((key) {
          final isLastInRow = keys.indexOf(key) == keys.length - 1;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: keys.length == 1 ? 0 : (isLastInRow ? 0 : 8),
              ),
              child: _buildKey(key),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildKey(String key) {
    final isFunctionKey = key == '⌫' || key == 'C' || key == '.';

    return Material(
      color: isFunctionKey
          ? AppColors.primary.withValues(alpha: 0.15)
          : Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 1,
      shadowColor: AppColors.primary.withValues(alpha: 0.2),
      child: InkWell(
        onTap: () => _handleKey(key),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 56,
          alignment: Alignment.center,
          child: Text(
            key,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: isFunctionKey ? AppColors.primaryDark : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
