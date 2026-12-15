// Oyun seslerini üretir: dart run tool/make_sounds.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const _rate = 22050;

/// (frekans, başlangıç sn, süre sn) notalarını yumuşak biten tınıyla karıştırır.
void _write(String name, List<(double, double, double)> notes, {double volume = 0.5}) {
  final length = notes.map((n) => n.$2 + n.$3).reduce(max);
  final samples = Float64List((length * _rate).round());
  for (final (hz, start, duration) in notes) {
    final first = (start * _rate).round();
    for (var i = 0; i < duration * _rate && first + i < samples.length; i++) {
      final t = i / _rate;
      // Baştaki ve sondaki geçiş olmazsa hoparlör çıtlar.
      final edge = min(1.0, min(t / 0.006, (duration - t) / 0.02));
      final wave = sin(2 * pi * hz * t) + 0.25 * sin(4 * pi * hz * t);
      samples[first + i] += volume * edge * exp(-4 * t / duration) * wave;
    }
  }
  final bytes = ByteData(44 + samples.length * 2);
  void text(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      bytes.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  bytes.setUint32(4, 36 + samples.length * 2, Endian.little);
  text(8, 'WAVEfmt ');
  bytes
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, _rate, Endian.little)
    ..setUint32(28, _rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  bytes.setUint32(40, samples.length * 2, Endian.little);
  for (final (i, s) in samples.indexed) {
    bytes.setInt16(44 + i * 2, (s.clamp(-1.0, 1.0) * 32767).round(), Endian.little);
  }
  File('assets/sounds/$name.wav')
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes.buffer.asUint8List());
}

void main() {
  _write('dogru', [(880, 0, 0.14), (1174.7, 0.07, 0.22)], volume: 0.4);
  _write('yanlis', [(233.1, 0, 0.18), (185, 0.1, 0.28)]);
  _write('bitti', [
    (523.3, 0, 0.3),
    (659.3, 0.12, 0.3),
    (784, 0.24, 0.3),
    (1046.5, 0.36, 0.7),
  ], volume: 0.4);
  // Işık sırasındaki dokuz kutu; yan yana her ses uyumlu.
  const scale = [261.6, 293.7, 329.6, 392.0, 440.0, 523.3, 587.3, 659.3, 784.0];
  for (final (i, hz) in scale.indexed) {
    _write('kutu$i', [(hz, 0, 0.5)]);
  }
}
