import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../constants/app_colors.dart';
import '../database/database_helper.dart';

/// 我的页 — 设置与数据管理
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  int _totalCount = 0;
  double _totalBalance = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final all = await _db.getAll();
    final balance = await _db.getTotalBalance();
    setState(() {
      _totalCount = all.length;
      _totalBalance = balance;
      _loading = false;
    });
  }

  Future<void> _exportCSV() async {
    try {
      final all = await _db.getAll();
      if (all.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('没有数据可导出~ 🐖')),
          );
        }
        return;
      }

      // 生成 CSV
      final buffer = StringBuffer();
      buffer.writeln('类型,金额,一级分类,二级分类,日期,备注');
      for (final tx in all) {
        final type = tx.isExpense ? '支出' : '收入';
        final sign = tx.isExpense ? '-' : '';
        final date = '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}-${tx.date.day.toString().padLeft(2, '0')}';
        final note = tx.note ?? '';
        buffer.writeln('$type,$sign${tx.amount},${tx.primaryCategory},${tx.secondaryCategory},$date,$note');
      }

      // 保存到下载目录
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/周利驴记账本_导出.csv');
      // 使用 UTF-8 BOM 确保 Excel 正确识别中文
      await file.writeAsBytes(utf8.encode('﻿${buffer.toString()}'));
      final path = file.path;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ 已导出到: $path'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导出失败: $e')),
        );
      }
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('⚠️ 清除所有数据'),
        content: const Text('此操作不可恢复！确定要删除所有记账记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('确认清除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _db.clearAll();
      await _loadStats();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🐖 数据已清空~'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: '周利驴记账本',
      applicationVersion: 'v1.0.0',
      applicationIcon: const Text('🐖', style: TextStyle(fontSize: 48)),
      children: [
        const Text('一款暖色调、带有粉红小猪元素的个人记账应用。'),
        const SizedBox(height: 8),
        const Text('📝 记录每一笔收支'),
        const Text('📊 可视化消费分析'),
        const Text('💾 数据本地存储，安全可靠'),
        const SizedBox(height: 8),
        const Text('Made with ❤️ + Flutter',
            style: TextStyle(color: AppColors.primary)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Logo + 名称
              const Text('🐖', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 8),
              const Text('周利驴记账本',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              const Text('记录生活，掌控消费',
                  style: TextStyle(fontSize: 13, color: AppColors.textHint)),
              const SizedBox(height: 24),

              // 数据概览
              Row(
                children: [
                  Expanded(child: _buildStatCard('📝 总记录', '$_totalCount 笔',
                      AppColors.primaryGradient)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _buildStatCard(
                          '💰 总结余',
                          '¥${_totalBalance.toStringAsFixed(0)}',
                          LinearGradient(
                            colors: [
                              _totalBalance >= 0
                                  ? AppColors.success
                                  : AppColors.error,
                              _totalBalance >= 0
                                  ? AppColors.success.withValues(alpha: 0.7)
                                  : AppColors.error.withValues(alpha: 0.7),
                            ],
                          ))),
                ],
              ),
              const SizedBox(height: 24),

              // 功能列表
              _buildMenuItem('📤', '导出 CSV', '将所有数据导出为 CSV 文件',
                  onTap: _exportCSV),
              _buildMenuItem('🗑️', '清除所有数据', '不可恢复，请谨慎操作',
                  onTap: _clearAllData, isDestructive: true),
              _buildMenuItem('ℹ️', '关于应用', '周利驴记账本 v1.0.0',
                  onTap: _showAbout),

              const SizedBox(height: 40),
              const Text('🐖 每天都来记账哦~',
                  style: TextStyle(fontSize: 13, color: AppColors.textHint)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, LinearGradient gradient) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 13, color: Colors.white70)),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildMenuItem(String icon, String title, String subtitle,
      {VoidCallback? onTap, bool isDestructive = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Text(icon, style: const TextStyle(fontSize: 22)),
        title: Text(title,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isDestructive ? AppColors.error : AppColors.textPrimary)),
        subtitle: Text(subtitle,
            style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
