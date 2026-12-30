import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/brand.dart';

/// Repeats 0..1 forever, or holds still when the user reduces motion.
class Looping extends StatefulWidget {
  const Looping({super.key, required this.period, required this.builder});

  final Duration period;
  final Widget Function(BuildContext context, double t) builder;

  @override
  State<Looping> createState() => _LoopingState();
}

class _LoopingState extends State<Looping> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => widget.builder(context, _controller.value),
  );
}

class FloatingOrbs extends StatelessWidget {
  const FloatingOrbs({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Looping(
      period: const Duration(seconds: 12),
      builder: (_, t) => CustomPaint(painter: _OrbPainter(t)),
    ),
  );
}

class _OrbPainter extends CustomPainter {
  const _OrbPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final a = t * 2 * math.pi;
    void orb(Offset center, double radius, Color color) => canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    orb(
      Offset(size.width * .12 + 18 * math.cos(a), 40 + 14 * math.sin(a)),
      90,
      Brand.pink.withValues(alpha: .45),
    );
    orb(
      Offset(size.width * .7 - 22 * math.sin(a), size.height - 10),
      120,
      Brand.sky.withValues(alpha: .3),
    );
  }

  @override
  bool shouldRepaint(_OrbPainter old) => old.t != t;
}

/// Expanding rings around a scooter while the rider waits for offers.
class Radar extends StatelessWidget {
  const Radar({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 220,
    child: Looping(
      period: const Duration(milliseconds: 2400),
      builder: (_, t) => Stack(
        alignment: Alignment.center,
        children: [
          if (active)
            for (var i = 0; i < 3; i++) _ring((t + i / 3) % 1),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: active
                    ? const [Brand.blue, Brand.navy]
                    : const [Brand.muted, Brand.navy],
              ),
              boxShadow: Brand.shadow,
            ),
            child: Transform.translate(
              offset: Offset(0, active ? 3 * math.sin(t * 4 * math.pi) : 0),
              child: Icon(
                active ? Icons.delivery_dining_rounded : Icons.bedtime_rounded,
                color: Colors.white,
                size: 52,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _ring(double v) => Container(
    width: 96 + 124 * v,
    height: 96 + 124 * v,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Brand.pink.withValues(alpha: .22 * (1 - v)),
      border: Border.all(color: Brand.blue.withValues(alpha: .5 * (1 - v))),
    ),
  );
}
