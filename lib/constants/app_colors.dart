import 'package:flutter/material.dart';

/// 周利驴记账本 — 暖色调色彩系统
class AppColors {
  AppColors._();

  // 主色调
  static const Color primary = Color(0xFFFF8F8F); // 暖珊瑚粉
  static const Color primaryLight = Color(0xFFFFB5B5);
  static const Color primaryDark = Color(0xFFE57373);

  // 辅助色
  static const Color cream = Color(0xFFFFF5E1); // 奶油黄
  static const Color warmOrange = Color(0xFFFFB088); // 柔橙
  static const Color piggyPink = Color(0xFFFFC0CB); // 粉红小猪色

  // 背景色
  static const Color background = Color(0xFFFFFAF5); // 暖白
  static const Color cardBackground = Color(0xFFFFFFFF); // 卡片白

  // 文字色
  static const Color textPrimary = Color(0xFF4A3728); // 深棕
  static const Color textSecondary = Color(0xFF8B7355); // 浅棕
  static const Color textHint = Color(0xFFBBA997); // 提示文字

  // 功能色
  static const Color success = Color(0xFF7EC8A0); // 薄荷绿
  static const Color error = Color(0xFFFF8A80); // 柔红
  static const Color divider = Color(0xFFFFE8D6); // 暖色分割线

  // 渐变
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8F8F), Color(0xFFFFB088)],
  );
}
