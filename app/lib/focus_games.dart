import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'activity.dart';
import 'game.dart';
import 'motion.dart';
import 'sounds.dart';

/// Koyu zeminde birbirinden kolay ayrılan renkler.
const gameColors = [
  ('mavi', Color(0xFF60A5FA)),
  ('sarı', Color(0xFFFDE047)),
  ('kırmızı', Color(0xFFF87171)),
  ('yeşil', Color(0xFF4ADE80)),
  ('beyaz', Color(0xFFFFFFFF)),
  ('mor', Color(0xFFC084FC)),
];

/// [word] yazılan, [ink] boyanan rengin sırası; [askInk] false ise yazı sorulur.
typedef ColorRound = ({int word, int ink, bool askInk});

/// Aşama büyüdükçe renk ve soru artar; üçüncü aşamadan sonra kural da değişir.
List<ColorRound> colorRounds(Random r, int stage) {
  final colors = min(3 + stage ~/ 2, gameColors.length);
  return [
    for (var i = 0; i < 6 + 2 * stage; i++)
      () {
        final word = r.nextInt(colors);
        return (
          word: word,
          ink: (word + 1 + r.nextInt(colors - 1)) % colors,
          askInk: stage < 3 || r.nextBool(),
        );
      }(),
  ];
}

/// Yazıyı okuma isteğini tutup rengi söyletir.
class ColorGame extends StatefulWidget {
  const ColorGame(this.control, {super.key, required this.stage, this.random});
  final ActivityControl control;
  final int stage;
  final Random? random;

  @override
  State<ColorGame> createState() => _ColorGameState();
}

class _ColorGameState extends State<ColorGame> {
  late final _rounds = colorRounds(widget.random ?? Random(), widget.stage);
  late final _options = min(3 + widget.stage ~/ 2, gameColors.length);
  final _wrong = <int>{};
  int _i = 0;

  void _tap(int option) {
    final q = _rounds[_i];
    final correct = option == (q.askInk ? q.ink : q.word);
    final last = _i == _rounds.length - 1;
    setState(() {
      if (!correct) {
        _wrong.add(option);
      } else if (!last) {
        _i++;
        _wrong.clear();
      }
    });
    widget.control.answer(
      correct: correct,
      finished: correct && last,
      progress: _i / _rounds.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final q = _rounds[_i];
    final (word, _) = gameColors[q.word];
    final (inkName, ink) = gameColors[q.ink];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            q.askInk ? 'Yazının RENGİ ne?' : 'Yazıda ne YAZIYOR?',
            style: t.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          label: '$word yazıyor, rengi $inkName',
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(24),
            ),
            child: PopIn(
              key: ValueKey(_i),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  word.replaceAll('i', 'İ').toUpperCase(),
                  style: TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: ink),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        for (var o = 0; o < _options; o++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GameCell(
              gameColors[o].$1,
              key: ValueKey('renk-$o'),
              hit: _wrong.contains(o) ? false : null,
              onTap: _wrong.contains(o) ? null : () => _tap(o),
            ),
          ),
      ],
    );
  }
}

const _pairs = [
  (Icons.sentiment_satisfied_alt, 'gülen yüz', Icons.sentiment_neutral, 'düz yüz'),
  (Icons.star_rounded, 'dolu yıldız', Icons.star_half_rounded, 'yarım yıldız'),
  (Icons.arrow_upward_rounded, 'yukarı ok', Icons.arrow_outward_rounded, 'çapraz ok'),
  (Icons.favorite, 'dolu kalp', Icons.favorite_border, 'boş kalp'),
  (Icons.wb_sunny, 'güneş', Icons.wb_twilight, 'batan güneş'),
  (Icons.directions_walk, 'yürüyen', Icons.directions_run, 'koşan'),
  (Icons.lock, 'kapalı kilit', Icons.lock_open, 'açık kilit'),
  (Icons.battery_full, 'dolu pil', Icons.battery_5_bar, 'azalmış pil'),
];

typedef OddRound = ({int pair, bool swap, int odd});

int oddSize(int stage) => min(2 + stage, 6);

/// Arka arkaya aynı çift gelmez.
List<OddRound> oddRounds(Random r, int stage) {
  final order = [for (var i = 0; i < _pairs.length; i++) i]..shuffle(r);
  return [
    for (final p in order.take(6))
      (pair: p, swap: r.nextBool(), odd: r.nextInt(oddSize(stage) * oddSize(stage))),
  ];
}

class OddGame extends StatefulWidget {
  const OddGame(this.control, {super.key, required this.stage, this.random});
  final ActivityControl control;
  final int stage;
  final Random? random;

  @override
  State<OddGame> createState() => _OddGameState();
}

class _OddGameState extends State<OddGame> {
  late final _rounds = oddRounds(widget.random ?? Random(), widget.stage);
  late final _size = oddSize(widget.stage);
  final _wrong = <int>{};
  int _i = 0;

  void _tap(int cell) {
    final correct = cell == _rounds[_i].odd;
    final last = _i == _rounds.length - 1;
    setState(() {
      if (!correct) {
        _wrong.add(cell);
      } else if (!last) {
        _i++;
        _wrong.clear();
      }
    });
    widget.control.answer(
      correct: correct,
      finished: correct && last,
      progress: _i / _rounds.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _rounds[_i];
    final (a, aName, b, bName) = _pairs[q.pair];
    return Column(
      children: [
        Text(
          'Farklı olanı bul',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        PopIn(
          key: ValueKey(_i),
          child: GameGrid(
            columns: _size,
            children: [
              for (var n = 0; n < _size * _size; n++)
                GameCell(
                  (n == q.odd) != q.swap ? bName : aName,
                  key: ValueKey('fark-$n'),
                  icon: (n == q.odd) != q.swap ? b : a,
                  hit: _wrong.contains(n) ? false : null,
                  onTap: _wrong.contains(n) ? null : () => _tap(n),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Aynı kutu art arda yanmaz.
List<int> memorySequence(Random r, int length) {
  final out = <int>[];
  while (out.length < length) {
    final n = r.nextInt(9);
    if (out.isEmpty || out.last != n) out.add(n);
  }
  return out;
}

const memoryRounds = 4;
int memoryLength(int stage, int round) => 2 + (stage - 1) ~/ 2 + round;

/// Yanan kutuların sırasını akılda tutup tekrar ettirir.
class MemoryGame extends StatefulWidget {
  const MemoryGame(this.control, {super.key, required this.stage, this.random});
  final ActivityControl control;
  final int stage;
  final Random? random;

  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> {
  late final _random = widget.random ?? Random();
  late List<int> _sequence = memorySequence(_random, memoryLength(widget.stage, 0));
  Timer? _tick;
  int _round = 0, _pos = 0;
  int? _lit;
  bool _showing = false, _running = true;

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(MemoryGame old) {
    super.didUpdateWidget(old);
    final running = widget.control.running;
    if (running == _running) return;
    _running = running;
    // Duraklayınca gösterim görülmez; dönünce baştan gösterilir.
    _tick?.cancel();
    if (running) _show();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _show() {
    _showing = true;
    _lit = null;
    _pos = 0;
    _tick?.cancel();
    _tick = Timer(const Duration(milliseconds: 800), () => _light(0));
  }

  void _light(int i) {
    if (i == _sequence.length) {
      setState(() => _showing = false);
      return;
    }
    setState(() => _lit = _sequence[i]);
    playSound('kutu$_lit');
    _tick = Timer(const Duration(milliseconds: 600), () {
      setState(() => _lit = null);
      _tick = Timer(const Duration(milliseconds: 200), () => _light(i + 1));
    });
  }

  void _tap(int cell) {
    final correct = cell == _sequence[_pos];
    var finished = false;
    setState(() {
      if (!correct) {
        _show();
      } else if (++_pos == _sequence.length) {
        finished = ++_round == memoryRounds;
        if (!finished) {
          _sequence = memorySequence(_random, memoryLength(widget.stage, _round));
          _show();
        }
      }
    });
    widget.control.answer(
      correct: correct,
      finished: finished,
      progress: _round / memoryRounds,
      sound: 'kutu$cell',
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        Semantics(
          liveRegion: true,
          label: _lit == null ? null : 'Kutu ${_lit! + 1}',
          excludeSemantics: _lit != null,
          child: Text(
            _showing ? 'Dikkatle izle' : 'Şimdi aynı sırayla dokun',
            style: t.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _showing ? '${_sequence.length} kutu yanacak' : '$_pos / ${_sequence.length}',
          style: t.titleMedium,
        ),
        const SizedBox(height: 24),
        GameGrid(
          columns: 3,
          children: [
            for (var n = 0; n < 9; n++)
              GameCell(
                'Kutu ${n + 1}',
                key: ValueKey('kutu-$n'),
                icon: _lit == n ? Icons.lightbulb : Icons.circle_outlined,
                lit: _lit == n,
                onTap: _showing ? null : () => _tap(n),
              ),
          ],
        ),
      ],
    );
  }
}
