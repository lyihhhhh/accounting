import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// 自定义金额输入键盘（模拟计算器风格）
class AmountKeyboard extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;

  const AmountKeyboard({
    super.key,
    required this.controller,
    required this.focusNode,
  });

  void _onKeyTap(String key) {
    final text = controller.text;
    final selection = controller.selection;

    switch (key) {
      case '⌫':
        if (text.isNotEmpty && selection.baseOffset > 0) {
          final newText = text.substring(0, selection.baseOffset - 1) +
              text.substring(selection.baseOffset);
          controller.text = newText;
          controller.selection = TextSelection.collapsed(
            offset: selection.baseOffset - 1,
          );
        }
        break;
      case 'C':
        controller.clear();
        break;
      case '.':
        // 不允许多个小数点
        if (!text.contains('.') && text.isNotEmpty) {
          _insertText('.');
        } else if (text.isEmpty) {
          _insertText('0.');
        }
        break;
      default:
        // 限制金额不能超过 10 位整数 + 2 位小数
        if (text.contains('.')) {
          final parts = text.split('.');
          if (parts.length == 2 && parts[1].length >= 2) return;
        }
        if (text.replaceAll('.', '').length >= 10) return;
        // 首字符不能是多个0
        if (text == '0' && key != '.') {
          controller.text = key;
          controller.selection = TextSelection.collapsed(offset: 1);
        } else {
          _insertText(key);
        }
        break;
    }
  }

  void _insertText(String key) {
    final text = controller.text;
    final selection = controller.selection;
    final newText = text.substring(0, selection.baseOffset) +
        key +
        text.substring(selection.baseOffset);
    controller.text = newText;
    controller.selection = TextSelection.collapsed(
      offset: selection.baseOffset + key.length,
    );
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
          final flex = (keys.length == 1) ? 1 : (isLastInRow ? 1 : 1);
          return Expanded(
            flex: flex,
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
        onTap: () => _onKeyTap(key),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: key == '0' ? 56 : 56,
          alignment: Alignment.center,
          child: Text(
            key,
            style: TextStyle(
              fontSize: key == '0' ? 24 : 22,
              fontWeight: FontWeight.w500,
              color: isFunctionKey
                  ? AppColors.primaryDark
                  : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
