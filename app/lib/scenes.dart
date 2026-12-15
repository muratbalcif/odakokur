import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Bir bölgenin arka planını çizer. [turn] bir döngüde 0–2π; sıçramaması için
/// yalnızca tam katları kullanılır.
typedef SceneDraw = void Function(Canvas c, Size size, double turn, bool night);

class SceneView extends StatelessWidget {
  const SceneView(this.draw, {super.key});
  final SceneDraw draw;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Looping(
      seconds: 40,
      builder: (t) => CustomPaint(
        painter: _ScenePainter(draw, t, Theme.of(context).brightness == Brightness.dark),
      ),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.draw, this.t, this.night) : super(repaint: t);
  final SceneDraw draw;
  final Animation<double> t;
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    draw(canvas, size, t.value * 2 * pi, night);
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.night != night || old.draw != draw;
}

// Duraklar ortada kaldığı için süsler kenarlara yakın durur; x ve y 0–1 arasıdır.

Paint _fill(int color) => Paint()..color = Color(color);

void _oval(Canvas c, double x, double y, double w, double h, int color) =>
    c.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h), _fill(color));

void _box(Canvas c, double l, double t, double w, double h, int color, [double r = 0]) =>
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(l, t, w, h), Radius.circular(r)),
      _fill(color),
    );

void _poly(Canvas c, List<Offset> points, int color) =>
    c.drawPath(Path()..addPolygon(points, true), _fill(color));

void _at(Canvas c, Size s, double x, double y, VoidCallback draw, {double angle = 0}) {
  c
    ..save()
    ..translate(s.width * x, s.height * y)
    ..rotate(angle);
  draw();
  c.restore();
}

void _sky(
  Canvas c,
  Size s,
  double turn,
  bool night, {
  required (int, int) day,
  required (int, int) dark,
  bool alwaysStars = false,
  bool clouds = true,
}) {
  final (top, bottom) = night ? dark : day;
  c.drawRect(
    Offset.zero & s,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(top), Color(bottom)],
      ).createShader(Rect.fromLTWH(0, 0, s.width, s.height * 0.4)),
  );
  final x = s.width * 0.86, y = s.height * 0.09;
  _oval(c, x, y, 68 + 6 * sin(turn * 6), 68 + 6 * sin(turn * 6), night ? 0x22FEF9C3 : 0x55FDE68A);
  _oval(c, x, y, 44, 44, night ? 0xFFFEF9C3 : 0xFFFCD34D);
  if (night || alwaysStars) {
    final star = night ? Colors.white : const Color(0xFF7C3AED);
    for (var i = 0; i < 14; i++) {
      c.drawCircle(
        Offset(s.width * ((i * 0.37) % 1), s.height * (0.02 + (i * 0.061) % 0.22)),
        1.4,
        Paint()..color = star.withValues(alpha: 0.5 + 0.4 * sin(turn * 8 + i)),
      );
    }
  }
  if (!clouds) return;
  for (final (start, cy, k) in const [(0.1, 0.17, 1.0), (0.6, 0.22, 0.7)]) {
    // Ekranın dışından girip dışından çıkar; döngü sıçramaz.
    final cx = ((start + turn / (2 * pi)) % 1) * (s.width + 160) - 80;
    for (final (dx, dy, d) in const [(-22.0, 4.0, 26.0), (0.0, -4.0, 36.0), (22.0, 4.0, 28.0)]) {
      _oval(c, cx + dx * k, s.height * cy + dy * k, d * k, d * k, night ? 0x22FFFFFF : 0xCCFFFFFF);
    }
  }
}

void _hills(Canvas c, Size s, bool night, List<(int, int)> colors) {
  const shape = [(0.31, 0.07), (0.50, 0.06), (0.74, 0.05)];
  final w = s.width, h = s.height;
  for (final (i, (y, bump)) in shape.indexed) {
    c.drawPath(
      Path()
        ..moveTo(0, h * y)
        ..quadraticBezierTo(w * 0.25, h * (y - bump), w * 0.5, h * y)
        ..quadraticBezierTo(w * 0.75, h * (y + bump), w, h * (y - bump / 2))
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      _fill(night ? colors[i].$2 : colors[i].$1),
    );
  }
}

void _tree(
  Canvas c,
  double tall,
  bool night, {
  required bool pine,
  (int, int)? leaf,
  bool snow = false,
}) {
  _box(c, -tall * .06, -tall * .3, tall * .12, tall * .3, night ? 0xFF4A2A14 : 0xFF92400E, 3);
  final (day, dark) = leaf ?? (pine ? (0xFF15803D, 0xFF14532D) : (0xFF22C55E, 0xFF166534));
  final color = night ? dark : day;
  if (!pine) {
    for (final (dx, dy, r) in const [(-.2, -.45, .48), (.2, -.45, .48), (0.0, -.68, .56)]) {
      _oval(c, tall * dx, tall * dy, tall * r, tall * r, color);
    }
    return;
  }
  for (final (top, bottom, half) in const [(1.0, .62, .2), (.8, .4, .27), (.6, .18, .34)]) {
    _poly(c, [
      Offset(0, -tall * top),
      Offset(tall * half, -tall * bottom),
      Offset(-tall * half, -tall * bottom),
    ], color);
    if (snow) {
      final cut = top - (top - bottom) * .45;
      _poly(c, [
        Offset(0, -tall * top),
        Offset(tall * half * .45, -tall * cut),
        Offset(-tall * half * .45, -tall * cut),
      ], night ? 0xFFCBD5E1 : 0xFFFFFFFF);
    }
  }
}

void drawForest(Canvas c, Size s, double turn, bool night) {
  _sky(c, s, turn, night, day: (0xFFBAE6FD, 0xFFF0FDF4), dark: (0xFF0B1B33, 0xFF17324A));
  _hills(c, s, night, const [
    (0xFFBBF7D0, 0xFF1B4332),
    (0xFF86EFAC, 0xFF17392B),
    (0xFF6EE7A0, 0xFF122E23),
  ]);
  for (final (i, (x, y, tall, pine)) in const [
    (0.72, 0.33, 54.0, true),
    (0.96, 0.37, 78.0, false),
    (0.03, 0.54, 84.0, true),
    (0.17, 0.57, 60.0, false),
    (0.98, 0.74, 86.0, true),
    (0.04, 0.88, 80.0, false),
    (0.20, 0.95, 70.0, true),
  ].indexed) {
    _at(c, s, x, y, () => _tree(c, tall, night, pine: pine), angle: 0.03 * sin(turn * 8 + i * 1.7));
  }
  for (final (x, y) in const [(0.62, 0.64), (0.90, 0.60), (0.55, 0.96)]) {
    _at(c, s, x, y, () {
      _box(c, -3, -6, 6, 12, 0xFFFEF3C7);
      c.drawArc(
        const Rect.fromLTWH(-11, -10, 22, 20),
        pi,
        pi,
        true,
        _fill(night ? 0xFF991B1B : 0xFFEF4444),
      );
    });
  }
}

void drawBay(Canvas c, Size s, double turn, bool night) {
  _sky(c, s, turn, night, day: (0xFFBAE6FD, 0xFFFEF9C3), dark: (0xFF0B1B33, 0xFF1E3A5F));
  final w = s.width, h = s.height;
  _at(c, s, 0.93, 0.32, () {
    _oval(c, 0, 4, 90, 26, night ? 0xFF8A7443 : 0xFFFDE68A);
    _at(c, Size.zero, 0, 0, () {
      _poly(c, const [Offset(-3, 0), Offset(3, 0), Offset(7, -46), Offset(3, -46)], 0xFF92400E);
      for (final a in const [-2.7, -2.0, -1.1, -0.4]) {
        c
          ..save()
          ..translate(5, -46)
          ..rotate(a);
        _oval(c, 15, 0, 32, 9, night ? 0xFF166534 : 0xFF22C55E);
        c.restore();
      }
    }, angle: 0.04 * sin(turn * 8));
  });
  const bands = [
    (0.33, 0xFF7DD3FC, 0xFF164E63),
    (0.46, 0xFF38BDF8, 0xFF134257),
    (0.60, 0xFF22A7E0, 0xFF10374A),
    (0.74, 0xFF0E90C9, 0xFF0D2D3E),
  ];
  for (final (i, (y, day, dark)) in bands.indexed) {
    final path = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w + 8; x += 8) {
      path.lineTo(x, h * y + 5 * sin(x / 22 + i * 2 + turn * (i.isEven ? 6 : -6)));
    }
    c.drawPath(path..lineTo(w + 8, h), _fill(night ? dark : day));
    if (i == 1) {
      _at(c, s, 0.88, 0.50 + 0.006 * sin(turn * 10), () {
        _poly(c, const [Offset(-2, -12), Offset(-2, -56), Offset(-28, -12)], 0xFFFFFFFF);
        _poly(c, const [Offset(3, -12), Offset(3, -48), Offset(24, -12)], 0xFFF87171);
        _poly(c, const [
          Offset(-32, -8),
          Offset(32, -8),
          Offset(20, 8),
          Offset(-20, 8),
        ], 0xFF92400E);
      }, angle: 0.06 * sin(turn * 10));
    }
    if (i == 2) {
      for (final (start, fy, color) in const [(0.1, 0.665, 0xFFFB923C), (0.7, 0.70, 0xFFFDE047)]) {
        final x = ((start + 2 * turn / (2 * pi)) % 1) * 1.2 - 0.1;
        _at(c, s, x, fy, () {
          _oval(c, 0, 0, 20, 11, color);
          _poly(c, const [Offset(-8, 0), Offset(-16, -6), Offset(-16, 6)], color);
          _oval(c, 5, -1, 2.5, 2.5, 0xFF0F172A);
        });
      }
    }
  }
  // Kumlu dip.
  c.drawPath(
    Path()
      ..moveTo(0, h * 0.90)
      ..quadraticBezierTo(w * 0.35, h * 0.84, w * 0.7, h * 0.93)
      ..quadraticBezierTo(w * 0.9, h * 0.97, w, h * 0.92)
      ..lineTo(w, h)
      ..lineTo(0, h),
    _fill(night ? 0xFF6B5A35 : 0xFFFDE68A),
  );
  for (final (x, y, bend) in const [(0.94, 0.94, 0.0), (0.04, 0.92, 1.5), (0.52, 0.91, 3.0)]) {
    for (final dx in const [-8.0, 0.0, 8.0]) {
      _at(c, s, x, y, () {
        _oval(c, dx, -18, 7, 40 - dx.abs(), night ? 0xFF14532D : 0xFF16A34A);
      }, angle: 0.1 * sin(turn * 8 + bend + dx));
    }
  }
  _at(c, s, 0.40, 0.95, () {
    for (var i = 0; i < 5; i++) {
      c.rotate(2 * pi / 5);
      _oval(c, 0, -7, 8, 17, night ? 0xFFB45309 : 0xFFFB7185);
    }
  });
}

void drawStarHill(Canvas c, Size s, double turn, bool night) {
  _sky(
    c,
    s,
    turn,
    night,
    day: (0xFFDDD6FE, 0xFFFCE7F3),
    dark: (0xFF120B33, 0xFF312463),
    alwaysStars: true,
    clouds: false,
  );
  final fall = (turn / (2 * pi) * 5) % 1;
  if (fall < 0.2) {
    final p = fall / 0.2;
    final head = Offset(s.width * (0.15 + 0.55 * p), s.height * (0.10 + 0.14 * p));
    c.drawLine(
      head - const Offset(34, 13),
      head,
      Paint()
        ..color = Color(night ? 0xFFFDE68A : 0xFFD97706).withValues(alpha: sin(p * pi))
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }
  _at(c, s, 0.60, 0.19, () {
    _oval(c, 0, 0, 24, 24, night ? 0xFFF9A8D4 : 0xFFF472B6);
    c.drawOval(
      const Rect.fromLTWH(-21, -5, 42, 10),
      Paint()
        ..color = Color(night ? 0xFFFDE68A : 0xFF9333EA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }, angle: -0.35);
  _hills(c, s, night, const [
    (0xFFD8B4FE, 0xFF3B2A75),
    (0xFFC4A1F7, 0xFF302262),
    (0xFFB08DF0, 0xFF261A50),
  ]);
  // Gözlemevi.
  _at(c, s, 0.89, 0.42, () {
    c
      ..save()
      ..translate(0, -38)
      ..rotate(-0.7 + 0.15 * sin(turn * 2));
    _box(c, -5, -46, 10, 40, night ? 0xFF94A3B8 : 0xFF475569, 3);
    c.restore();
    c.drawArc(
      const Rect.fromLTWH(-29, -66, 58, 58),
      pi,
      pi,
      true,
      _fill(night ? 0xFF64748B : 0xFFE2E8F0),
    );
    _box(c, -29, -38, 58, 38, night ? 0xFF475569 : 0xFFF8FAFC);
    _box(c, -7, -22, 14, 22, night ? 0xFFFDE68A : 0xFF7C3AED, 7);
  });
  for (final (i, (x, y, tall)) in const [
    (0.05, 0.53, 74.0),
    (0.18, 0.57, 52.0),
    (0.97, 0.72, 80.0),
    (0.05, 0.93, 76.0),
  ].indexed) {
    _at(
      c,
      s,
      x,
      y,
      () => _tree(c, tall, night, pine: true, leaf: const (0xFF6D28D9, 0xFF1E1548)),
      angle: 0.03 * sin(turn * 8 + i),
    );
  }
  for (final (i, (x, y)) in const [
    (0.66, 0.65),
    (0.88, 0.60),
    (0.24, 0.96),
    (0.54, 0.95),
  ].indexed) {
    _at(c, s, x, y, () => _star(c, 9, 0xFFFDE047), angle: 0.4 * sin(turn * 4 + i));
  }
}

void _star(Canvas c, double r, int color) => _poly(c, [
  for (var i = 0; i < 10; i++)
    Offset(sin(i * pi / 5), -cos(i * pi / 5)) * (i.isEven ? r : r * 0.45),
], color);

void drawWindValley(Canvas c, Size s, double turn, bool night) {
  _sky(c, s, turn, night, day: (0xFFBFE3F7, 0xFFFFFBEB), dark: (0xFF141A33, 0xFF3A3350));
  _hills(c, s, night, const [
    (0xFFFDE9A9, 0xFF54431A),
    (0xFFFBDA74, 0xFF463714),
    (0xFFF5C84B, 0xFF382B0F),
  ]);
  _at(c, s, 0.62 + 0.02 * sin(turn * 4), 0.19 + 0.012 * sin(turn * 6), () {
    c.drawPath(
      Path()
        ..moveTo(0, 20)
        ..quadraticBezierTo(14, 34, -2, 46)
        ..quadraticBezierTo(-14, 56, 2, 66),
      Paint()
        ..color = Color(night ? 0xFFFCA5A5 : 0xFFDC2626)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _poly(c, const [Offset(0, -20), Offset(14, 0), Offset(0, 20), Offset(-14, 0)], 0xFFEF4444);
    _poly(c, const [Offset(0, -20), Offset(14, 0), Offset(0, 0)], 0xFFFDBA74);
  }, angle: 0.3 + 0.1 * sin(turn * 6));
  for (final (i, (x, y, tall)) in const [
    (0.91, 0.43, 88.0),
    (0.09, 0.57, 96.0),
    (0.94, 0.77, 92.0),
  ].indexed) {
    _at(c, s, x, y, () {
      final white = night ? 0xFFCBD5E1 : 0xFFFFFFFF;
      _poly(c, [
        const Offset(-5, 0),
        const Offset(5, 0),
        Offset(2, -tall),
        Offset(-2, -tall),
      ], white);
      c.translate(0, -tall);
      c.rotate(turn * 10 + i);
      for (var b = 0; b < 3; b++) {
        c.rotate(2 * pi / 3);
        _poly(c, [const Offset(-3, 0), const Offset(3, -6), Offset(0, -tall * .42)], white);
      }
      _oval(c, 0, 0, 9, 9, 0xFF94A3B8);
    });
  }
  for (final (i, (x, y)) in const [
    (0.28, 0.58),
    (0.70, 0.66),
    (0.05, 0.90),
    (0.22, 0.95),
    (0.52, 0.95),
    (0.94, 0.94),
  ].indexed) {
    for (final dx in const [-7.0, 0.0, 7.0]) {
      _at(c, s, x, y, () {
        _box(c, dx - 1, -24, 2, 24, night ? 0xFF8A6A1F : 0xFFB45309);
        _oval(c, dx, -27, 6, 14, night ? 0xFFB98A2B : 0xFFD97706);
      }, angle: 0.12 + 0.1 * sin(turn * 12 + i + dx / 7));
    }
  }
  for (final (i, (start, y)) in const [
    (0.0, 0.36),
    (0.35, 0.55),
    (0.6, 0.80),
    (0.8, 0.28),
  ].indexed) {
    final x = ((start + 4 * turn / (2 * pi)) % 1) * 1.2 - 0.1;
    _at(
      c,
      s,
      x,
      y + 0.02 * sin(turn * 12 + i),
      () => _oval(c, 0, 0, 12, 6, i.isEven ? 0xFF65A30D : 0xFFEA580C),
      angle: turn * 16 + i,
    );
  }
}

void drawIceLand(Canvas c, Size s, double turn, bool night) {
  _sky(c, s, turn, night, day: (0xFFC7E3FB, 0xFFF0F9FF), dark: (0xFF0A1730, 0xFF1D3B63));
  if (night) {
    // Kuzey ışıkları.
    for (final (i, color) in const [0x3334D399, 0x3322D3EE].indexed) {
      final path = Path()..moveTo(0, s.height * 0.3);
      for (var x = 0.0; x <= s.width + 10; x += 10) {
        path.lineTo(x, s.height * (0.12 + 0.05 * i + 0.03 * sin(x / 40 + i + turn * 3)));
      }
      c.drawPath(path..lineTo(s.width + 10, s.height * 0.3), _fill(color));
    }
  }
  for (final (x, k) in const [(0.66, 0.8), (0.95, 1.2)]) {
    _at(c, s, x, 0.34, () {
      c.scale(k);
      _poly(c, const [
        Offset(-44, 0),
        Offset(-20, -52),
        Offset(-6, -36),
        Offset(10, -66),
        Offset(42, 0),
      ], night ? 0xFF5B86B5 : 0xFF93C5FD);
      _poly(c, const [
        Offset(10, -66),
        Offset(42, 0),
        Offset(14, 0),
      ], night ? 0xFF41678F : 0xFF60A5FA);
    });
  }
  _hills(c, s, night, const [
    (0xFFF8FBFF, 0xFF35527A),
    (0xFFE3EFFD, 0xFF2B4567),
    (0xFFCFE2FA, 0xFF223855),
  ]);
  // İglo.
  _at(c, s, 0.87, 0.57, () {
    final ice = night ? 0xFF9DB7D3 : 0xFFFFFFFF, line = night ? 0xFF6F8DAE : 0xFF93C5FD;
    c.drawArc(const Rect.fromLTWH(-40, -42, 80, 84), pi, pi, true, _fill(ice));
    final stroke = Paint()
      ..color = Color(line)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    c
      ..drawArc(const Rect.fromLTWH(-40, -42, 80, 84), pi, pi, true, stroke)
      ..drawLine(const Offset(-35, -20), const Offset(35, -20), stroke)
      ..drawLine(const Offset(0, -42), const Offset(0, -20), stroke)
      ..drawLine(const Offset(-24, -20), const Offset(-24, 0), stroke)
      ..drawLine(const Offset(24, -20), const Offset(24, 0), stroke)
      ..drawArc(
        const Rect.fromLTWH(-14, -18, 28, 36),
        pi,
        pi,
        true,
        _fill(night ? 0xFFFDE68A : 0xFF1E3A8A),
      );
  });
  _at(c, s, 0.11, 0.66, () {
    _oval(c, 0, 0, 92, 24, night ? 0xFF3B6EA5 : 0xFF93C5FD);
    _oval(c, -8, -3, 44, 7, 0x66FFFFFF);
  });
  for (final (i, (x, y, tall)) in const [
    (0.04, 0.55, 66.0),
    (0.95, 0.80, 78.0),
    (0.04, 0.90, 80.0),
  ].indexed) {
    _at(
      c,
      s,
      x,
      y,
      () => _tree(c, tall, night, pine: true, leaf: const (0xFF2F7F86, 0xFF17464F), snow: true),
      angle: 0.02 * sin(turn * 8 + i),
    );
  }
  for (var i = 0; i < 26; i++) {
    final y = ((i * 0.137) % 1 + (3 + i % 3) * turn / (2 * pi)) % 1;
    _oval(
      c,
      s.width * ((i * 0.271) % 1) + 8 * sin(turn * 6 + i),
      s.height * y,
      3.0 + i % 3,
      3.0 + i % 3,
      night ? 0xAAFFFFFF : (y < 0.28 ? 0xFFFFFFFF : 0xFFA9CDF5),
    );
  }
}

void drawTimeCity(Canvas c, Size s, double turn, bool night) {
  _sky(c, s, turn, night, day: (0xFFFECDD3, 0xFFFFF7ED), dark: (0xFF1F1030, 0xFF4A2545));
  const houses = [
    (0.02, 70.0, 46.0, 0xFFFDA4AF, 0xFF4C2A48),
    (0.17, 96.0, 40.0, 0xFFF9B88F, 0xFF40223D),
    (0.44, 62.0, 48.0, 0xFFFBC4CB, 0xFF4C2A48),
    (0.60, 84.0, 38.0, 0xFFF59E9E, 0xFF40223D),
    (0.73, 58.0, 50.0, 0xFFFDBA8C, 0xFF4C2A48),
  ];
  for (final (i, (x, tall, wide, day, dark)) in houses.indexed) {
    _at(c, s, x, 0.40, () {
      _box(c, 0, -tall, wide, tall + 20, night ? dark : day);
      _poly(c, [
        Offset(-4, -tall),
        Offset(wide + 4, -tall),
        Offset(wide / 2, -tall - 20),
      ], night ? 0xFF6B2F45 : 0xFFBE123C);
      for (var y = -tall + 10; y < -34; y += 18) {
        for (final wx in [wide * .2, wide * .6]) {
          final lit = (i + y ~/ 18 + wx.toInt()).isEven;
          _box(c, wx, y, 8, 10, night ? (lit ? 0xFFFDE68A : 0xFF2A1628) : 0xFFFFFBEB, 2);
        }
      }
    });
  }
  _hills(c, s, night, const [
    (0xFFFBD5C8, 0xFF4A2B3C),
    (0xFFF6BFB2, 0xFF3D2332),
    (0xFFEFA9A0, 0xFF311B28),
  ]);
  // Saat kulesi: akrep ve yelkovan döner.
  _at(c, s, 0.90, 0.56, () {
    _box(c, -20, -118, 40, 118, night ? 0xFF7A5560 : 0xFFFFF1E6);
    _box(c, -24, -8, 48, 8, night ? 0xFF5C3D49 : 0xFFE7B8A4);
    _poly(c, const [
      Offset(-26, -118),
      Offset(26, -118),
      Offset(0, -158),
    ], night ? 0xFF6B2F45 : 0xFFBE123C);
    _box(c, -7, -30, 14, 30, night ? 0xFF2A1628 : 0xFF9F1239, 7);
    _oval(c, 0, -92, 34, 34, night ? 0xFFFDE68A : 0xFF9F1239);
    _oval(c, 0, -92, 28, 28, 0xFFFFFFFF);
    for (final (angle, long, thick) in [(turn, 8.0, 2.6), (turn * 12, 11.0, 1.8)]) {
      c.drawLine(
        const Offset(0, -92),
        Offset(long * sin(angle), -92 - long * cos(angle)),
        Paint()
          ..color = const Color(0xFF1F2937)
          ..strokeWidth = thick
          ..strokeCap = StrokeCap.round,
      );
    }
  });
  for (final (x, y) in const [(0.06, 0.58), (0.93, 0.80), (0.04, 0.94)]) {
    _at(c, s, x, y, () {
      _box(c, -2, -58, 4, 58, night ? 0xFF1C1017 : 0xFF57303A, 2);
      if (night) _oval(c, 0, -64, 44, 44, 0x33FDE68A);
      _oval(c, 0, -64, 17, 19, night ? 0xFFFDE68A : 0xFFFEF3C7);
      _box(c, -7, -76, 14, 4, night ? 0xFF1C1017 : 0xFF57303A, 2);
    });
  }
  _at(c, s, 0.52, 0.95, () {
    _poly(c, const [Offset(-11, -34), Offset(11, -34), Offset(-11, 0), Offset(11, 0)], 0xCCFFFFFF);
    _poly(c, const [Offset(-7, -28), Offset(7, -28), Offset(0, -17)], 0xFFF59E0B);
    _poly(c, const [Offset(-9, -1), Offset(9, -1), Offset(0, -9)], 0xFFF59E0B);
    _box(c, -14, -38, 28, 5, 0xFF92400E, 2);
    _box(c, -14, -1, 28, 5, 0xFF92400E, 2);
  });
}
