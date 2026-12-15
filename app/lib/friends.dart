import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Karakteri 100×100'lük alana çizer.
typedef FriendDraw = void Function(
  Canvas c,
  double turn, {
  required bool blink,
  required bool happy,
});

/// Bölgenin yol arkadaşı. [happy] iken zıplar.
class FriendView extends StatelessWidget {
  const FriendView(this.draw, {super.key, this.size = 88, this.happy = false});
  final FriendDraw draw;
  final double size;
  final bool happy;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: Looping(
        seconds: 4,
        builder: (t) =>
            CustomPaint(size: Size.square(size), painter: _FriendPainter(draw, t, happy)),
      ),
    ),
  );
}

class _FriendPainter extends CustomPainter {
  _FriendPainter(this.draw, this.t, this.happy) : super(repaint: t);
  final FriendDraw draw;
  final Animation<double> t;
  final bool happy;

  @override
  void paint(Canvas canvas, Size size) {
    final turn = t.value * 2 * pi;
    canvas.scale(size.width / 100);
    _oval(canvas, 50, 95, 56, 8, 0x33000000);
    if (happy) canvas.translate(0, -12 * sin(turn * 4).abs());
    draw(canvas, turn, blink: t.value > 0.94, happy: happy);
  }

  @override
  bool shouldRepaint(_FriendPainter old) => old.happy != happy || old.draw != draw;
}

const _ink = 0xFF1F1300;

Paint _fill(int color) => Paint()..color = Color(color);

void _oval(Canvas c, double x, double y, double w, double h, int color) =>
    c.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h), _fill(color));

void _poly(Canvas c, List<Offset> points, int color) =>
    c.drawPath(Path()..addPolygon(points, true), _fill(color));

void _eye(Canvas c, double x, double y, double r, bool blink) {
  if (blink) {
    c.drawRect(Rect.fromCenter(center: Offset(x, y), width: r * 2, height: 2), _fill(_ink));
    return;
  }
  _oval(c, x, y, r * 2, r * 2, _ink);
  _oval(c, x + r * .3, y - r * .3, r * .7, r * .7, 0xFFFFFFFF);
}

void _smile(Canvas c, Rect r) => c.drawArc(
  r,
  0.3,
  pi - 0.6,
  false,
  Paint()
    ..color = const Color(_ink)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.8
    ..strokeCap = StrokeCap.round,
);

/// İki yana açılan kanat ya da yüzgeç; [angle] aşağıdan dışa doğru açıdır.
void _wings(Canvas c, double x, double y, double w, double h, double angle, int color) {
  for (final side in const [-1.0, 1.0]) {
    c
      ..save()
      ..translate(50 + side * x, y)
      ..rotate(-side * angle);
    _oval(c, 0, h / 2 - 4, w, h, color);
    c.restore();
  }
}

void drawFox(Canvas c, double turn, {required bool blink, required bool happy}) {
  const orange = Color(0xFFF97316), dark = Color(0xFF431407), cream = Color(0xFFFFF7ED);
  final p = Paint();
  c.save();
  c.translate(64, 86);
  c.rotate(0.7 + 0.18 * sin(turn * (happy ? 6 : 2)));
  p.color = orange;
  c.drawOval(const Rect.fromLTWH(-10, -46, 20, 48), p);
  p.color = cream;
  c.drawOval(const Rect.fromLTWH(-7, -46, 14, 17), p);
  c.restore();

  p.color = orange;
  c.drawOval(const Rect.fromLTWH(30, 50, 40, 44), p);
  p.color = cream;
  c.drawOval(const Rect.fromLTWH(39, 56, 22, 34), p);
  p.color = dark;
  c.drawOval(const Rect.fromLTWH(34, 87, 14, 8), p);
  c.drawOval(const Rect.fromLTWH(52, 87, 14, 8), p);

  // Baş hafifçe iki yana eğilir.
  c
    ..translate(50, 58)
    ..rotate(0.05 * sin(turn))
    ..translate(-50, -58);
  drawFoxHead(c, blink: blink);
}

/// Uygulama simgesinde de kullanılır (tool/make_icons.dart).
void drawFoxHead(Canvas c, {bool blink = false}) {
  const orange = Color(0xFFF97316), dark = Color(0xFF431407), cream = Color(0xFFFFF7ED);
  final p = Paint();
  for (final side in const [-1.0, 1.0]) {
    Path ear(double grow) => Path()
      ..moveTo(50 + side * (26 - grow), 8 + grow * 1.6)
      ..lineTo(50 + side * (30 - grow * .6), 34)
      ..lineTo(50 + side * (9 + grow), 25)
      ..close();
    p.color = orange;
    c.drawPath(ear(0), p);
    p.color = dark;
    c.drawPath(ear(5), p);
  }
  p.color = orange;
  c.drawPath(
    Path()
      ..moveTo(18, 36)
      ..quadraticBezierTo(50, 4, 82, 36)
      ..quadraticBezierTo(74, 56, 50, 67)
      ..quadraticBezierTo(26, 56, 18, 36),
    p,
  );
  p.color = cream;
  for (final side in const [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(50 + side * 31, 38)
        ..quadraticBezierTo(50 + side * 14, 38, 50, 56)
        ..lineTo(50, 67)
        ..quadraticBezierTo(50 + side * 23, 57, 50 + side * 31, 38),
      p,
    );
  }
  p.color = dark;
  c.drawOval(const Rect.fromLTWH(45, 57, 10, 7), p);
  for (final x in const [37.0, 63.0]) {
    if (blink) {
      c.drawRect(Rect.fromCenter(center: Offset(x, 40), width: 8, height: 2), p);
    } else {
      p.color = dark;
      c.drawCircle(Offset(x, 40), 4, p);
      p.color = Colors.white;
      c.drawCircle(Offset(x + 1.3, 38.7), 1.3, p);
      p.color = dark;
    }
  }
}

void drawDolphin(Canvas c, double turn, {required bool blink, required bool happy}) {
  const blue = 0xFF3B82C4, belly = 0xFFE6F4FF;
  c
    ..save()
    ..translate(50, 60)
    ..rotate(0.08 * sin(turn * 2))
    ..translate(-50, -60);
  _poly(c, const [Offset(56, 30), Offset(80, 12), Offset(77, 42)], 0xFF2F6FAB);
  c
    ..save()
    ..translate(80, 80)
    ..rotate(0.2 * sin(turn * (happy ? 8 : 4)));
  c.drawPath(
    Path()
      ..moveTo(-5, -8)
      ..quadraticBezierTo(-8, 8, -20, 12)
      ..quadraticBezierTo(-6, 16, 1, 8)
      ..quadraticBezierTo(8, 15, 20, 8)
      ..quadraticBezierTo(8, 4, 6, -8)
      ..close(),
    _fill(0xFF2F6FAB),
  );
  c.restore();
  c
    ..drawPath(
      Path()
        ..moveTo(12, 50)
        ..quadraticBezierTo(18, 43, 25, 42)
        ..quadraticBezierTo(30, 20, 54, 24)
        ..quadraticBezierTo(88, 30, 86, 78)
        ..lineTo(74, 78)
        ..quadraticBezierTo(66, 64, 48, 65)
        ..quadraticBezierTo(32, 64, 26, 56)
        ..quadraticBezierTo(18, 57, 12, 50),
      _fill(blue),
    )
    ..drawPath(
      Path()
        ..moveTo(16, 53)
        ..quadraticBezierTo(34, 50, 50, 54)
        ..quadraticBezierTo(68, 58, 76, 78)
        ..lineTo(74, 78)
        ..quadraticBezierTo(66, 64, 48, 65)
        ..quadraticBezierTo(32, 64, 26, 56)
        ..close(),
      _fill(belly),
    );
  c
    ..save()
    ..translate(50, 56)
    ..rotate(0.4 + 0.25 * sin(turn * 4));
  _oval(c, 0, 11, 12, 26, 0xFF2F6FAB);
  c.restore();
  _eye(c, 36, 41, 4, blink);
  _smile(c, const Rect.fromLTWH(17, 43, 15, 9));
  c.restore();
  // Sıçradığı su.
  for (final (x, w) in const [(50.0, 74.0), (30.0, 30.0), (74.0, 28.0)]) {
    _oval(c, x, 94, w, 9, 0xFFBAE6FD);
  }
}

void drawOwl(Canvas c, double turn, {required bool blink, required bool happy}) {
  const brown = 0xFF8B5E3C, dark = 0xFF6B4226, cream = 0xFFFDF0D9;
  for (final x in const [40.0, 60.0]) {
    _oval(c, x, 92, 14, 7, 0xFFF59E0B);
  }
  _oval(c, 50, 62, 54, 62, brown);
  _oval(c, 50, 70, 36, 42, cream);
  for (final (x, y) in const [
    (42.0, 66.0),
    (50.0, 66.0),
    (58.0, 66.0),
    (46.0, 75.0),
    (54.0, 75.0),
  ]) {
    _poly(c, [Offset(x - 3, y), Offset(x + 3, y), Offset(x, y + 5)], 0xFFD6A77A);
  }
  _wings(c, 24, 48, 16, 42, happy ? 0.9 + 0.5 * sin(turn * 8) : 0.12 + 0.08 * sin(turn * 2), dark);
  c
    ..save()
    ..translate(50, 50)
    ..rotate(0.12 * sin(turn))
    ..translate(-50, -50);
  _poly(c, const [Offset(22, 8), Offset(44, 20), Offset(25, 34)], dark);
  _poly(c, const [Offset(78, 8), Offset(56, 20), Offset(75, 34)], dark);
  _oval(c, 50, 36, 58, 44, brown);
  for (final x in const [37.0, 63.0]) {
    _oval(c, x, 37, 27, 27, cream);
    _eye(c, x, 37, 7, blink);
  }
  _poly(c, const [Offset(44, 43), Offset(56, 43), Offset(50, 54)], 0xFFF59E0B);
  c.restore();
}

void drawEagle(Canvas c, double turn, {required bool blink, required bool happy}) {
  const brown = 0xFF7A4A24, dark = 0xFF5A3418, yellow = 0xFFFBBF24;
  _poly(c, const [Offset(38, 76), Offset(62, 76), Offset(68, 94), Offset(32, 94)], 0xFFE5EBF2);
  for (final x in const [41.0, 59.0]) {
    _oval(c, x, 92, 15, 7, yellow);
  }
  _wings(c, 22, 46, 20, 50, happy ? 1.2 + 0.5 * sin(turn * 8) : 0.35 + 0.12 * sin(turn * 2), dark);
  _oval(c, 50, 64, 46, 54, brown);
  for (final (x, y) in const [
    (42.0, 66.0),
    (50.0, 70.0),
    (58.0, 66.0),
    (46.0, 79.0),
    (54.0, 79.0),
  ]) {
    _oval(c, x, y, 5, 7, 0xFFA5713F);
  }
  c
    ..save()
    ..translate(50, 50)
    ..rotate(0.07 * sin(turn))
    ..translate(-50, -50);
  // Rüzgârda kabaran tepe tüyleri ve boyun.
  _poly(c, const [
    Offset(36, 18),
    Offset(40, 4),
    Offset(48, 14),
    Offset(54, 2),
    Offset(62, 18),
  ], 0xFFE5EBF2);
  _poly(c, const [
    Offset(28, 40),
    Offset(30, 56),
    Offset(39, 51),
    Offset(50, 60),
    Offset(61, 51),
    Offset(70, 56),
    Offset(72, 40),
  ], 0xFFE5EBF2);
  _oval(c, 50, 33, 46, 40, 0xFFE5EBF2);
  for (final side in const [-1.0, 1.0]) {
    _eye(c, 50 + side * 12, 32, 4, blink);
    _poly(c, [
      Offset(50 + side * 18, 26),
      Offset(50 + side * 8, 22),
      Offset(50 + side * 8, 24),
      Offset(50 + side * 18, 28),
    ], dark);
  }
  c
    ..drawPath(
      Path()
        ..moveTo(42, 37)
        ..quadraticBezierTo(50, 32, 58, 37)
        ..quadraticBezierTo(58, 46, 50, 54)
        ..quadraticBezierTo(42, 46, 42, 37),
      _fill(yellow),
    )
    ..restore();
}

void drawPenguin(Canvas c, double turn, {required bool blink, required bool happy}) {
  const navy = 0xFF1E2F4F, white = 0xFFFFFFFF, orange = 0xFFF59E0B;
  // Paytak paytak sallanır.
  c
    ..save()
    ..translate(50, 92)
    ..rotate(0.06 * sin(turn * 2))
    ..translate(-50, -92);
  for (final x in const [40.0, 60.0]) {
    _oval(c, x, 92, 18, 8, orange);
  }
  _wings(c, 25, 48, 13, 36, happy ? 1.3 + 0.5 * sin(turn * 8) : 0.35 + 0.15 * sin(turn * 2), navy);
  _oval(c, 50, 65, 54, 56, navy);
  _oval(c, 50, 33, 46, 46, navy);
  _oval(c, 50, 69, 38, 46, white);
  _oval(c, 41, 36, 21, 25, white);
  _oval(c, 59, 36, 21, 25, white);
  _oval(c, 50, 41, 26, 17, white);
  _eye(c, 41, 34, 4, blink);
  _eye(c, 59, 34, 4, blink);
  _poly(c, const [Offset(43, 39), Offset(57, 39), Offset(50, 48)], orange);
  c
    ..drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(27, 50, 46, 9), const Radius.circular(5)),
      _fill(0xFFE11D48),
    )
    ..drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(58, 54, 10, 22), const Radius.circular(4)),
      _fill(0xFFBE123C),
    )
    ..restore();
}

void drawTurtle(Canvas c, double turn, {required bool blink, required bool happy}) {
  const skin = 0xFF84CC16, shell = 0xFF15803D;
  for (final (i, x) in const [36.0, 72.0].indexed) {
    c
      ..save()
      ..translate(x, 80)
      ..rotate(0.15 * sin(turn * 2 + i * pi));
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-8, -4, 16, 19), const Radius.circular(7)),
      _fill(0xFF65A30D),
    );
    c.restore();
  }
  _poly(c, const [Offset(84, 76), Offset(97, 84), Offset(84, 84)], skin);
  // Baş kabuktan uzanıp çekilir.
  final nod = 2 * sin(turn * 2);
  c.drawLine(
    Offset(20 + nod, 58),
    const Offset(38, 76),
    Paint()
      ..color = const Color(skin)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round,
  );
  _oval(c, 20 + nod, 48, 32, 30, skin);
  _eye(c, 14 + nod, 45, 4, blink);
  _eye(c, 27 + nod, 45, 4, blink);
  _smile(c, Rect.fromLTWH(14 + nod, 48, 13, 9));
  c.drawArc(const Rect.fromLTWH(26, 30, 64, 100), pi, pi, true, _fill(shell));
  c.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(23, 76, 70, 9), const Radius.circular(5)),
    _fill(0xFFBEF264),
  );
  // Kabuğunda saat taşır.
  _oval(c, 58, 56, 32, 32, 0xFFFDE68A);
  _oval(c, 58, 56, 26, 26, 0xFFFFFFFF);
  for (final (angle, long) in [(1.0, 7.0), (turn, 10.0)]) {
    c.drawLine(
      const Offset(58, 56),
      Offset(58 + long * sin(angle), 56 - long * cos(angle)),
      Paint()
        ..color = const Color(_ink)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }
}
