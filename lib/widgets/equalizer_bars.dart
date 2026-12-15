import 'dart:math';

import 'package:flutter/material.dart';

/// Five bouncing bars shown while the stream is live.
class EqualizerBars extends StatefulWidget {
  const EqualizerBars({super.key, required this.color});
  final Color color;

  @override
  State<EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<EqualizerBars>
    with TickerProviderStateMixin {
  static const _initial = [0.4, 0.8, 0.5, 0.9, 0.3];
  final _rand = Random();
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _anims;

  double _next() => 0.15 + _rand.nextDouble() * 0.85;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(5, (i) {
      return AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 280 + i * 55),
      );
    });
    _anims = List.generate(5, (i) {
      final c = _controllers[i];
      final tween = Tween<double>(begin: _initial[i], end: _next());
      c.addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          tween
            ..begin = tween.end
            ..end = _next();
          c.forward(from: 0);
        }
      });
      c.forward();
      return tween.animate(CurvedAnimation(parent: c, curve: Curves.easeInOut));
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            AnimatedBuilder(
              animation: _anims[i],
              builder: (_, _) => Transform.scale(
                scaleX: 1,
                scaleY: _anims[i].value,
                child: Container(
                  width: 5,
                  height: 30,
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
