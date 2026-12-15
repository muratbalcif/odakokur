// Uygulama simgelerini ve açılış görsellerini çizer:
//   flutter test tool/make_icons.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:odakokur/friends.dart';

/// Kitabın üstünden bakan tilki, 100×100'lük alanda.
void _art(Canvas c) {
  drawFoxHead(c);
  Path page(double s, double grow) => Path()
    ..moveTo(50, 66 - grow / 2)
    ..quadraticBezierTo(50 + s * 18, 54 - grow / 2, 50 + s * (38 + grow), 60 - grow / 2)
    ..lineTo(50 + s * (38 + grow), 86 + grow)
    ..quadraticBezierTo(50 + s * 18, 80 + grow, 50, 92 + grow)
    ..close();
  for (final s in const [-1.0, 1.0]) {
    c.drawPath(page(s, 3), Paint()..color = const Color(0xFF0D9488));
  }
  for (final s in const [-1.0, 1.0]) {
    c.drawPath(page(s, 0), Paint()..color = const Color(0xFFFFFFFF));
    for (final y in const [69.0, 77.0]) {
      c.drawPath(
        Path()
          ..moveTo(50 + s * 7, y + 2)
          ..quadraticBezierTo(50 + s * 18, y - 4.5, 50 + s * 31, y - 2),
        Paint()
          ..color = const Color(0xFFCBD5E1)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.6,
      );
    }
  }
  c.drawLine(
    const Offset(50, 66),
    const Offset(50, 92),
    Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1.6,
  );
}

Future<void> _write(
  String path,
  int px, {
  required double scale,
  bool background = false,
  double corner = 0,
}) async {
  final size = px.toDouble();
  final recorder = PictureRecorder();
  final c = Canvas(recorder);
  if (background) {
    c.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & Size.square(size), Radius.circular(size * corner)),
      Paint()
        ..shader = Gradient.linear(Offset.zero, Offset(0, size), const [
          Color(0xFF818CF8),
          Color(0xFF4338CA),
        ]),
    );
  }
  c
    ..translate(size / 2, size / 2)
    ..scale(size * scale / 100)
    ..translate(-50, -51);
  _art(c);
  final image = await recorder.endRecording().toImage(px, px);
  final Uint8List png;
  if (background && corner == 0) {
    final raw = await image.toByteData(format: ImageByteFormat.rawRgba);
    png = _opaquePng(raw!.buffer.asUint8List(), px);
  } else {
    png = (await image.toByteData(format: ImageByteFormat.png))!.buffer.asUint8List();
  }
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(png);
}

/// App Store saydamlık kanalı olan simgeyi kabul etmez; RGB yazar.
Uint8List _opaquePng(Uint8List rgba, int px) {
  final rows = BytesBuilder();
  for (var y = 0; y < px; y++) {
    rows.addByte(0);
    for (var i = y * px * 4; i < (y + 1) * px * 4; i += 4) {
      rows.add([rgba[i], rgba[i + 1], rgba[i + 2]]);
    }
  }
  Uint8List u32(int v) => Uint8List(4)..buffer.asByteData().setUint32(0, v);
  final out = BytesBuilder()..add([137, 80, 78, 71, 13, 10, 26, 10]);
  void chunk(String type, List<int> data) {
    final body = [...type.codeUnits, ...data];
    var crc = 0xFFFFFFFF;
    for (final b in body) {
      crc ^= b;
      for (var k = 0; k < 8; k++) {
        crc = crc.isOdd ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
      }
    }
    out
      ..add(u32(data.length))
      ..add(body)
      ..add(u32(crc ^ 0xFFFFFFFF));
  }

  chunk('IHDR', [...u32(px), ...u32(px), 8, 2, 0, 0, 0]);
  chunk('IDAT', zlib.encode(rows.takeBytes()));
  chunk('IEND', const []);
  return out.takeBytes();
}

void main() => testWidgets('simgeler', (tester) async {
  await tester.runAsync(() async {
    const ios = 'ios/Runner/Assets.xcassets';
    final name = RegExp(r'Icon-App-([\d.]+)x[\d.]+@(\d)x\.png$');
    for (final f in Directory('$ios/AppIcon.appiconset').listSync()) {
      final m = name.firstMatch(f.path);
      if (m == null) continue;
      final px = (double.parse(m[1]!) * int.parse(m[2]!)).round();
      await _write(f.path, px, scale: 0.84, background: true);
    }
    for (final (suffix, k) in const [('', 1), ('@2x', 2), ('@3x', 3)]) {
      await _write('$ios/LaunchImage.imageset/LaunchImage$suffix.png', 180 * k, scale: 0.9);
    }
    const res = 'android/app/src/main/res';
    for (final (d, k) in const [
      ('mdpi', 1.0),
      ('hdpi', 1.5),
      ('xhdpi', 2.0),
      ('xxhdpi', 3.0),
      ('xxxhdpi', 4.0),
    ]) {
      await _write(
        '$res/mipmap-$d/ic_launcher.png',
        (48 * k).round(),
        scale: 0.84,
        background: true,
        corner: 0.22,
      );
      // 108 dp'nin yalnızca ortadaki 66 dp'lik dairesi her maskede görünür.
      await _write('$res/mipmap-$d/ic_launcher_foreground.png', (108 * k).round(), scale: 0.6);
    }
    await _write('$res/drawable-xxxhdpi/splash.png', 720, scale: 0.9);
  });
});
