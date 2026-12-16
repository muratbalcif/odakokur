import 'dart:convert';
import 'dart:io';

import 'package:odakokur/texts.dart';

/// Metinleri backend'in içerik dosyasına yazar: dart run tool/export_content.dart
void main() {
  final perLevel = <int, int>{};
  final out = [
    for (final t in texts)
      {
        'slug': t.id.substring(0, t.id.lastIndexOf('-v')),
        'version': int.parse(t.id.substring(t.id.lastIndexOf('-v') + 2)),
        'level': t.level,
        // Her düzeyin ilk altı metni haritadadır (Store.worldTexts).
        'region': switch (perLevel[t.level] = (perLevel[t.level] ?? 0) + 1) {
          final n when n <= 6 => n,
          _ => null,
        },
        'title': t.title,
        'text': t.body,
        'wordCount': t.wordCount,
        'words': t.words,
        'ordering': t.order,
        'questions': [
          for (final q in t.questions) {'prompt': q.prompt, 'options': q.options, 'answer': q.answer},
        ],
      },
  ];
  File('../backend/prisma/content.json').writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(out)}\n');
  stdout.writeln('${out.length} metin yazıldı');
}
