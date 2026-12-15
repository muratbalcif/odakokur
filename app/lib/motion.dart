import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Sürekli dönen 0–1 değeri; cihazda hareket azaltma açıksa sabit kalır.
class Looping extends StatefulWidget {
  const Looping({super.key, required this.seconds, required this.builder});
  final int seconds;
  final Widget Function(Animation<double>) builder;

  @override
  State<Looping> createState() => _LoopingState();
}

class _LoopingState extends State<Looping> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.seconds),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_c);
}

/// Bir kez, yaylanarak büyüyerek görünür.
class PopIn extends StatelessWidget {
  const PopIn({super.key, this.delay = 0, required this.child});

  /// Başlamadan önce beklenen sürenin toplam süreye oranı.
  final double delay;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 900),
    curve: Interval(delay, 1, curve: Curves.elasticOut),
    builder: (_, v, child) => Transform.scale(scale: v, child: child),
    child: child,
  );
}

/// [trigger] her değiştiğinde kısa süre iki yana sallanır.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});
  final int trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
    value: 1,
  );

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (widget.trigger > old.trigger && !MediaQuery.disableAnimationsOf(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) => Transform.translate(
      offset: Offset(10 * (1 - _c.value) * sin(_c.value * 6 * pi), 0),
      child: child,
    ),
    child: widget.child,
  );
}

/// Bir kez yağan konfeti; hareket azaltma açıksa çizilmez.
class Confetti extends StatelessWidget {
  const Confetti({super.key});

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 2600),
            builder: (_, v, _) => CustomPaint(size: Size.infinite, painter: _ConfettiPainter(v)),
          ),
        );
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter(this.t);
  final double t;

  static const _colors = [
    Color(0xFFF97316),
    Color(0xFFFACC15),
    Color(0xFF22C55E),
    Color(0xFF3B82F6),
    Color(0xFFEC4899),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 1) return;
    final r = Random(3);
    for (var i = 0; i < 70; i++) {
      final x = r.nextDouble() * size.width, delay = r.nextDouble() * 0.35;
      final sway = r.nextDouble() * 2 * pi, side = 6 + r.nextDouble() * 6;
      final p = (t - delay) / 0.65;
      if (p <= 0 || p >= 1) continue;
      canvas
        ..save()
        ..translate(x + 24 * sin(sway + p * 6), p * (size.height + 40) - 20)
        ..rotate(sway + p * 8)
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: side, height: side * 0.6),
          Paint()..color = _colors[i % _colors.length].withValues(alpha: 1 - p * p),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
