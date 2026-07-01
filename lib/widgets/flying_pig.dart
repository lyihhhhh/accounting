import 'dart:math';
import 'package:flutter/material.dart';

/// 飞猪过渡动画 — 切换页面时小猪飞过屏幕
class FlyingPigOverlay extends StatefulWidget {
  final Widget child;
  final int currentIndex;
  final int targetIndex;

  const FlyingPigOverlay({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.targetIndex,
  });

  @override
  State<FlyingPigOverlay> createState() => _FlyingPigOverlayState();

  /// 显示飞猪动画
  static void show(BuildContext context, int from, int to) {
    final state = context.findAncestorStateOfType<_FlyingPigOverlayState>();
    state?.fly(from, to);
  }
}

class _FlyingPigOverlayState extends State<FlyingPigOverlay>
    with TickerProviderStateMixin {
  bool _isAnimating = false;
  final List<_FlyingPig> _pigs = [];

  void fly(int from, int to) {
    if (_isAnimating) return;
    setState(() => _isAnimating = true);

    final count = 3 + Random().nextInt(4); // 3-6 只小猪
    for (int i = 0; i < count; i++) {
      final ctrl = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 800 + Random().nextInt(600)),
      );
      final pig = _FlyingPig(
        controller: ctrl,
        yOffset: 80.0 + Random().nextDouble() * 300,
        delay: Duration(milliseconds: i * 150),
        scale: 0.6 + Random().nextDouble() * 1.0,
      );
      _pigs.add(pig);

      ctrl.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          ctrl.dispose();
          _pigs.remove(pig);
          if (_pigs.isEmpty && mounted) {
            setState(() => _isAnimating = false);
          }
        }
      });

      Future.delayed(pig.delay, () {
        if (mounted) ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    for (final p in _pigs) {
      p.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_isAnimating)
          ..._pigs.map((pig) => AnimatedBuilder(
                animation: pig.controller,
                builder: (context, _) {
                  final progress = pig.controller.value;
                  final screenW = MediaQuery.of(context).size.width;
                  final x = -80 + (screenW + 160) * progress;
                  // 翅膀扇动
                  final wingFlap = sin(progress * pi * 8) * 0.3;

                  return Positioned(
                    left: x,
                    top: pig.yOffset,
                    child: Transform.scale(
                      scale: pig.scale,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(0, 0, 1)
                          ..setEntry(1, 1, 1 + wingFlap),
                        child: const Text('🐖',
                            style: TextStyle(fontSize: 48)),
                      ),
                    ),
                  );
                },
              )),
      ],
    );
  }
}

class _FlyingPig {
  final AnimationController controller;
  final double yOffset;
  final Duration delay;
  final double scale;

  _FlyingPig({
    required this.controller,
    required this.yOffset,
    required this.delay,
    required this.scale,
  });
}
