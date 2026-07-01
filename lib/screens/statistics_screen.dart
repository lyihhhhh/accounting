import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../constants/app_colors.dart';
import '../database/database_helper.dart';
import '../models/expense.dart';
import '../widgets/piggy_wallpaper.dart';

/// 统计页 — 冷暖色调饼图 + 小猪小驴环绕
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => StatisticsScreenState();
}

class StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  final DatabaseHelper _db = DatabaseHelper();
  late DateTime _currentMonth;
  bool _loading = true;

  double _totalExpense = 0;
  double _totalIncome = 0;
  Map<String, double> _expenseCategory = {};
  Map<String, double> _incomeCategory = {};
  Map<int, double> _dailySummary = {};
  int _recordCount = 0;
  String _piggyComment = '';

  late AnimationController _spinCtrl;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month);
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _loadData();
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    super.dispose();
  }

  Future<void> reload() async => _loadData();

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final year = _currentMonth.year;
    final month = _currentMonth.month;

    _totalExpense = await _db.getMonthlyExpense(year, month);
    _totalIncome = await _db.getMonthlyIncome(year, month);
    _expenseCategory =
        await _db.getCategorySummary(year, month, TransactionType.expense);
    _incomeCategory =
        await _db.getCategorySummary(year, month, TransactionType.income);
    _dailySummary = await _db.getDailySummary(year, month);
    final all = await _db.getByMonth(year, month);
    _recordCount = all.length;

    if (_recordCount == 0) {
      _piggyComment = '这个月还没有记账哦~ 🐖';
    } else if (_totalExpense > _totalIncome && _totalIncome > 0) {
      _piggyComment = '花得有点多，要省着点啦~ 🐖💦';
    } else if (_totalIncome > _totalExpense && _totalExpense > 0) {
      _piggyComment = '真棒！这个月存下钱啦~ 🐖✨';
    } else if (_totalExpense == 0) {
      _piggyComment = '只进不出，理财达人！🐖💰';
    } else {
      _piggyComment = '继续加油记账吧~ 🐖';
    }

    setState(() => _loading = false);
  }

  void _prevMonth() {
    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    _loadData();
  }

  void _nextMonth() {
    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('yyyy年MM月', 'zh_CN').format(_currentMonth);

    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // 小猪壁纸背景
          const Positioned.fill(child: PiggyWallpaper(opacity: 0.12)),
          // 主内容
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMonthNav(monthLabel),
                  const SizedBox(height: 16),
                  _buildSummaryCard(),
                  const SizedBox(height: 16),
                  _buildPiggyComment(),
                  const SizedBox(height: 20),
                  if (_totalExpense > 0) ...[
                    Center(child: _buildSectionTitle('💸 支出分析', isWarm: false)),
                    const SizedBox(height: 12),
                    Center(child: _buildPieChart(isExpense: true)),
                    const SizedBox(height: 24),
                  ],
                  if (_totalIncome > 0) ...[
                    Center(child: _buildSectionTitle('💰 收入分析', isWarm: true)),
                    const SizedBox(height: 12),
                    Center(child: _buildPieChart(isExpense: false)),
                    const SizedBox(height: 24),
                  ],
                  if (_dailySummary.isNotEmpty) ...[
                    Center(child: _buildSectionTitle('📈 每日消费趋势', isWarm: null)),
                    const SizedBox(height: 12),
                    _buildLineChart(),
                    const SizedBox(height: 24),
                  ],
                  if (_recordCount == 0) _buildEmptyPiggy(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthNav(String label) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: _prevMonth,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.chevron_left,
                color: AppColors.textPrimary, size: 22),
          ),
        ),
        Text(label,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                fontFamily: 'SimSun')),
        GestureDetector(
          onTap: _currentMonth.isBefore(DateTime.now()) ? _nextMonth : null,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Icon(Icons.chevron_right,
                size: 22,
                color: _currentMonth.isBefore(DateTime.now())
                    ? AppColors.textPrimary
                    : AppColors.textHint),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    final balance = _totalIncome - _totalExpense;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _summaryItem('支出', '¥${_totalExpense.toStringAsFixed(0)}', Colors.white70),
          _summaryItem('收入', '¥${_totalIncome.toStringAsFixed(0)}', const Color(0xFFB8F0C8)),
          _summaryItem('结余', '¥${balance.toStringAsFixed(0)}',
              balance >= 0 ? const Color(0xFFB8F0C8) : Colors.white70),
          _summaryItem('笔数', '$_recordCount', Colors.white70),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildPiggyComment() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cream),
      ),
      child: Row(
        children: [
          const Text('🐖', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(_piggyComment,
                style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {bool? isWarm}) {
    final icon = isWarm == null
        ? ''
        : (isWarm ? ' 🔥' : ' ❄️');
    return Text('$title$icon',
        style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            fontFamily: 'SimSun'));
  }

  // ==================== 3D 饼图（带环绕装饰） ====================

  Widget _buildPieChart({required bool isExpense}) {
    final data = isExpense ? _expenseCategory : _incomeCategory;
    final total = isExpense ? _totalExpense : _totalIncome;
    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // 支出冷色调（每个大类不同蓝紫色系）
    final colors = isExpense
        ? const [
            Color(0xFF3D5A99), // 深蓝
            Color(0xFF5C7EC9), // 中蓝
            Color(0xFF84A0DC), // 浅蓝紫
            Color(0xFF2E4A8A), // 靛蓝
            Color(0xFF6B8ED4), // 天蓝
            Color(0xFF4B6DB3), // 灰蓝
            Color(0xFF8EADD8), // 淡蓝
            Color(0xFF5674A8), // 蓝灰
            Color(0xFF7A9FD0), // 湖水蓝
            Color(0xFF9DC0E8), // 冰蓝
          ]
        : const [
            Color(0xFFE8593A), // 朱红
            Color(0xFFFF7B4A), // 暖橘
            Color(0xFFFFA066), // 杏橙
            Color(0xFFD44A2E), // 深红
            Color(0xFFFF8C5A), // 珊瑚橙
            Color(0xFFFFB380), // 蜜瓜橙
            Color(0xFFF06B45), // 砖红暖
            Color(0xFFFF9E70), // 三文鱼粉
            Color(0xFFFFC489), // 金黄橙
            Color(0xFFF5A623), // 暖金色
          ];

    final shadowColor = isExpense
        ? const Color(0xFF2E4A8A)
        : const Color(0xFFB8381E);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isExpense
              ? [const Color(0xFFF0F4FF), const Color(0xFFDCE6F5)]
              : [const Color(0xFFFFF5EE), const Color(0xFFFFEBDA)],
        ),
        boxShadow: [
          // 底部3D阴影
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 6),
          ),
          // 柔和光晕
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 290,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 环绕装饰
                AnimatedBuilder(
                  animation: _spinCtrl,
                  builder: (context, _) {
                    return CustomPaint(
                      size: const Size(290, 290),
                      painter: _OrbitPainter(
                        progress: _spinCtrl.value,
                        isWarm: !isExpense,
                        count: isExpense ? 6 : 5,
                        icon: isExpense ? '🫏' : '🐖',
                      ),
                    );
                  },
                ),
                // 3D 挤出底层（深色偏移）
                Transform.translate(
                  offset: const Offset(0, 5),
                  child: SizedBox(
                    width: 180,
                    height: 180,
                    child: PieChart(
                      PieChartData(
                        sections: List.generate(entries.length, (i) {
                          final entry = entries[i];
                          return PieChartSectionData(
                            value: entry.value,
                            color: colors[i % colors.length]
                                .withValues(alpha: 0.4),
                            showTitle: false,
                            radius: 52,
                          );
                        }),
                        centerSpaceRadius: 28,
                        sectionsSpace: 0,
                      ),
                    ),
                  ),
                ),
                // 顶层3D饼图
                SizedBox(
                  width: 190,
                  height: 190,
                  child: PieChart(
                    PieChartData(
                      sections: List.generate(entries.length, (i) {
                        final entry = entries[i];
                        final pct = entry.value / total * 100;
                        final baseColor = colors[i % colors.length];
                        return PieChartSectionData(
                          value: entry.value,
                          color: baseColor,
                          // 渐变效果通过边框深度体现
                          borderSide: BorderSide(
                            color: baseColor.withValues(alpha: 0.7),
                            width: 3,
                          ),
                          title: pct > 5
                              ? '${pct.toStringAsFixed(0)}%'
                              : '',
                          titleStyle: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          radius: 55,
                          badgeWidget: i == 0
                              ? null
                              : null,
                        );
                      }),
                      centerSpaceRadius: 30,
                      sectionsSpace: 3,
                      // 饼图整体阴影
                      pieTouchData: PieTouchData(enabled: false),
                    ),
                  ),
                ),
                // 高光/中心
                Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.9),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Text(isExpense ? '💸' : '💰',
                        style: const TextStyle(fontSize: 24)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // 图例
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: List.generate(
                entries.length.clamp(0, 5), (i) {
              final entry = entries[i];
              final pct = (entry.value / total * 100).toStringAsFixed(1);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: colors[i % colors.length],
                        shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 4),
                  Text('${entry.key} $pct%',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary)),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  // ==================== 折线图 ====================

  Widget _buildLineChart() {
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final maxY = _dailySummary.values.isEmpty
        ? 100.0
        : _dailySummary.values.reduce((a, b) => a > b ? a : b) * 1.3;

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: AppColors.divider, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) => Text('¥${value.toInt()}',
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textHint)),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: (daysInMonth / 5).ceilToDouble(),
                getTitlesWidget: (value, meta) {
                  final day = value.toInt();
                  if (day < 1 || day > daysInMonth) return const SizedBox();
                  return Text('$day日',
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textHint));
                },
              ),
            ),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: _dailySummary.entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value))
                  .toList()
                ..sort((a, b) => a.x.compareTo(b.x)),
              isCurved: true,
              gradient: const LinearGradient(colors: [
                AppColors.primary,
                AppColors.warmOrange,
              ]),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                    radius: 3,
                    color: AppColors.primary,
                    strokeWidth: 0),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.3),
                    AppColors.primary.withValues(alpha: 0.02),
                  ],
                ),
              ),
            ),
          ],
          minX: 0.5,
          maxX: daysInMonth + 0.5,
          minY: 0.0,
          maxY: maxY,
        ),
      ),
    );
  }

  Widget _buildEmptyPiggy() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            const Text('🐖', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 12),
            const Text('快来记第一笔吧~',
                style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textHint,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

/// 环绕轨道绘制器
class _OrbitPainter extends CustomPainter {
  final double progress;
  final bool isWarm;
  final int count;
  final String icon;

  _OrbitPainter({
    required this.progress,
    required this.isWarm,
    required this.count,
    required this.icon,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    for (int i = 0; i < count; i++) {
      final angle = (i / count) * 2 * pi + progress * 2 * pi;
      final x = center.dx + cos(angle) * radius;
      final y = center.dy + sin(angle) * radius;

      final textPainter = TextPainter(
        text: TextSpan(
          text: icon,
          style: TextStyle(fontSize: isWarm ? 26 : 22),
        ),
        textDirection: ui.TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
          canvas, Offset(x - textPainter.width / 2, y - textPainter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
