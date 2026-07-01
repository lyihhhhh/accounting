import 'dart:math';
import 'package:flutter/material.dart';

/// 金币粒子 / 雪花粒子特效组件
class ParticleEffect extends StatefulWidget {
  final bool isWarm; // true=金币(暖), false=雪花(冷)
  final int particleCount;

  const ParticleEffect({
    super.key,
    required this.isWarm,
    this.particleCount = 30,
  });

  @override
  State<ParticleEffect> createState() => _ParticleEffectState();
}

class _ParticleEffectState extends State<ParticleEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          size: Size.infinite,
          painter: _ParticlePainter(
            progress: _controller.value,
            isWarm: widget.isWarm,
            count: widget.particleCount,
            random: _random,
          ),
        );
      },
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double progress;
  final bool isWarm;
  final int count;
  final Random random;

  _ParticlePainter({
    required this.progress,
    required this.isWarm,
    required this.count,
    required this.random,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < count; i++) {
      final rng = Random(i * 42); // 固定种子保证每帧位置可预测

      final x = rng.nextDouble() * size.width;
      final baseY = rng.nextDouble() * size.height;
      // 粒子从下往上飘
      final y = (baseY - progress * size.height * 1.2) % size.height;
      final adjustedY = y < 0 ? y + size.height * 1.2 : y;

      final opacity = (0.3 + rng.nextDouble() * 0.5) *
          (1.0 - adjustedY / size.height);
      final radius = 3.0 + rng.nextDouble() * 6.0;

      if (isWarm) {
        // 金币粒子
        _drawCoin(canvas, Offset(x, adjustedY), radius, opacity);
      } else {
        // 雪花粒子
        _drawSnowflake(canvas, Offset(x, adjustedY), radius, opacity);
      }
    }
  }

  void _drawCoin(Canvas canvas, Offset center, double radius, double opacity) {
    // 金色圆形
    final paint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: opacity)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, paint);

    // 高光
    final highlightPaint = Paint()
      ..color = const Color(0xFFFFF8DC).withValues(alpha: opacity * 0.7)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
        center - Offset(radius * 0.2, radius * 0.2), radius * 0.4, highlightPaint);

    // ¥ 符号
    if (radius > 5) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: '¥',
          style: TextStyle(
            color: const Color(0xFFB8860B).withValues(alpha: opacity),
            fontSize: radius * 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
          canvas, center - Offset(textPainter.width / 2, textPainter.height / 2));
    }
  }

  void _drawSnowflake(
      Canvas canvas, Offset center, double radius, double opacity) {
    final paint = Paint()
      ..color = const Color(0xFFB0E0FF).withValues(alpha: opacity)
      ..style = PaintingStyle.fill
      ..strokeWidth = 1;

    // 六角雪花
    for (int i = 0; i < 6; i++) {
      final angle = i * pi / 3;
      final dx = cos(angle) * radius;
      final dy = sin(angle) * radius;
      canvas.drawLine(
        center,
        center + Offset(dx, dy),
        paint..strokeWidth = 1.5,
      );
    }
    canvas.drawCircle(center, radius * 0.3, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// 抖动动画包装器
class ShakeWidget extends StatefulWidget {
  final Widget child;
  final VoidCallback? onShake;

  const ShakeWidget({super.key, required this.child, this.onShake});

  @override
  State<ShakeWidget> createState() => ShakeWidgetState();
}

class ShakeWidgetState extends State<ShakeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8, end: -7), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -7, end: 6), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 6, end: -4), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -4, end: 2), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 2, end: 0), weight: 1),
    ]).animate(_shakeCtrl);
  }

  void shake() {
    _shakeCtrl.forward(from: 0);
    widget.onShake?.call();
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnim,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnim.value, 0),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
