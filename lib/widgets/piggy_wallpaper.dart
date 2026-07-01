import 'dart:math';
import 'package:flutter/material.dart';

/// 带翅膀俏皮小猪壁纸 — 自定义 Canvas 绘制
class PiggyWallpaper extends StatelessWidget {
  final double opacity;

  const PiggyWallpaper({super.key, this.opacity = 0.08});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _PiggyWallpaperPainter(opacity: opacity),
    );
  }
}

class _PiggyWallpaperPainter extends CustomPainter {
  final double opacity;

  _PiggyWallpaperPainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    // 网格排列小猪
    const spacingX = 160.0;
    const spacingY = 180.0;
    final cols = (size.width / spacingX).ceil() + 1;
    final rows = (size.height / spacingY).ceil() + 1;

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        // 交错偏移
        final offsetX = (row % 2 == 0) ? 0.0 : spacingX / 2;
        final x = col * spacingX + offsetX + 40;
        final y = row * spacingY + 60;
        // 小幅度随机旋转
        final rng = Random(row * 100 + col);
        final rotation = (rng.nextDouble() - 0.5) * 0.2;
        final scale = 0.6 + rng.nextDouble() * 0.2;

        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(rotation);
        canvas.scale(scale);
        _drawWingedPig(canvas, opacity);
        canvas.restore();
      }
    }
  }

  void _drawWingedPig(Canvas canvas, double opacity) {
    final bodyColor = const Color(0xFFFFC0CB).withValues(alpha: opacity);
    final darkColor = const Color(0xFFE896A8).withValues(alpha: opacity);
    final wingColor = const Color(0xFFFFF5EE).withValues(alpha: opacity * 1.2);
    final eyeColor = const Color(0xFF4A3728).withValues(alpha: opacity);

    // === 翅膀（身体后面，左右各一） ===
    _drawWing(canvas, const Offset(-22, -8), true, wingColor);
    _drawWing(canvas, const Offset(22, -8), false, wingColor);

    // === 身体（椭圆） ===
    final bodyPaint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill;
    canvas.drawOval(const Rect.fromLTRB(-30, -15, 30, 20), bodyPaint);

    // 肚皮（浅色椭圆）
    final bellyPaint = Paint()
      ..color = const Color(0xFFFFE4E9).withValues(alpha: opacity)
      ..style = PaintingStyle.fill;
    canvas.drawOval(const Rect.fromLTRB(-14, -5, 14, 14), bellyPaint);

    // === 耳朵（两个小三角/椭圆） ===
    final earPaint = Paint()
      ..color = darkColor
      ..style = PaintingStyle.fill;
    canvas.drawOval(const Rect.fromLTRB(-24, -22, -10, -8), earPaint);
    canvas.drawOval(const Rect.fromLTRB(10, -22, 24, -8), earPaint);

    // 耳朵内部
    final earInner = Paint()
      ..color = const Color(0xFFFFD0D8).withValues(alpha: opacity)
      ..style = PaintingStyle.fill;
    canvas.drawOval(const Rect.fromLTRB(-21, -19, -13, -11), earInner);
    canvas.drawOval(const Rect.fromLTRB(13, -19, 21, -11), earInner);

    // === 眼睛（大圆眼 + 高光） ===
    // 左眼
    canvas.drawCircle(const Offset(-10, -6), 5, Paint()..color = Colors.white.withValues(alpha: opacity));
    canvas.drawCircle(const Offset(-10, -6), 3.5, Paint()..color = eyeColor);
    canvas.drawCircle(const Offset(-11.5, -7.5), 1.5, Paint()..color = Colors.white.withValues(alpha: opacity));

    // 右眼
    canvas.drawCircle(const Offset(10, -6), 5, Paint()..color = Colors.white.withValues(alpha: opacity));
    canvas.drawCircle(const Offset(10, -6), 3.5, Paint()..color = eyeColor);
    canvas.drawCircle(const Offset(8.5, -7.5), 1.5, Paint()..color = Colors.white.withValues(alpha: opacity));

    // === 鼻子（椭圆猪鼻 + 两个鼻孔） ===
    final snoutPaint = Paint()
      ..color = darkColor
      ..style = PaintingStyle.fill;
    canvas.drawOval(const Rect.fromLTRB(-7, -1, 7, 7), snoutPaint);

    final nostrilPaint = Paint()
      ..color = const Color(0xFFB07080).withValues(alpha: opacity)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(-2.5, 3), 1.2, nostrilPaint);
    canvas.drawCircle(const Offset(2.5, 3), 1.2, nostrilPaint);

    // === 腮红 ===
    final blushPaint = Paint()
      ..color = const Color(0xFFFF9999).withValues(alpha: opacity * 0.7)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(-18, 4), 4, blushPaint);
    canvas.drawCircle(const Offset(18, 4), 4, blushPaint);

    // === 微笑 ===
    final smilePaint = Paint()
      ..color = darkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final smilePath = Path()
      ..moveTo(-4, 6)
      ..quadraticBezierTo(0, 10, 4, 6);
    canvas.drawPath(smilePath, smilePaint);

    // === 小脚（底部两个小椭圆） ===
    final footPaint = Paint()
      ..color = darkColor
      ..style = PaintingStyle.fill;
    canvas.drawOval(const Rect.fromLTRB(-18, 14, -6, 22), footPaint);
    canvas.drawOval(const Rect.fromLTRB(6, 14, 18, 22), footPaint);

    // === 卷卷尾巴 ===
    final tailPaint = Paint()
      ..color = darkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final tailPath = Path()
      ..moveTo(28, 0)
      ..cubicTo(38, -5, 40, -15, 34, -18)
      ..cubicTo(30, -20, 28, -14, 32, -10);
    canvas.drawPath(tailPath, tailPaint);

    // === 头顶小花装饰 ===
    final flowerPaint = Paint()
      ..color = const Color(0xFFFF8F8F).withValues(alpha: opacity * 1.5)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(0, -24), 4, flowerPaint);
    canvas.drawCircle(const Offset(-3.5, -21), 2.5, flowerPaint);
    canvas.drawCircle(const Offset(3.5, -21), 2.5, flowerPaint);
    canvas.drawCircle(const Offset(0, -19), 2, flowerPaint);
    // 花心
    canvas.drawCircle(const Offset(0, -22), 2,
        Paint()..color = const Color(0xFFFFF44F).withValues(alpha: opacity * 1.5));
  }

  void _drawWing(Canvas canvas, Offset base, bool isLeft, Color color) {
    final wingPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final sign = isLeft ? -1.0 : 1.0;
    final wingPath = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx + sign * 20,
        base.dy - 25,
        base.dx + sign * 30,
        base.dy - 15,
      )
      ..quadraticBezierTo(
        base.dx + sign * 25,
        base.dy - 5,
        base.dx + sign * 15,
        base.dy + 5,
      )
      ..quadraticBezierTo(
        base.dx + sign * 8,
        base.dy + 2,
        base.dx,
        base.dy + 8,
      )
      ..close();

    canvas.drawPath(wingPath, wingPaint);

    // 翅膀纹理（羽线）
    final featherPaint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    for (int i = 0; i < 3; i++) {
      final fy = base.dy - 10 + i * 8;
      canvas.drawLine(
        Offset(base.dx + sign * 5, fy),
        Offset(base.dx + sign * 22, fy - 3),
        featherPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PiggyWallpaperPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}
