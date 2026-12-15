import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'activity.dart';
import 'texts.dart';

/// Hedef harf ve ona benzeyen çeldiriciler.
const _sets = {'A': 'HKRMN', 'b': 'dpqh', 'M': 'NWHV', 'E': 'FBHL', 'O': 'CQGD'};

class Board {
  Board(Random r, {int rows = 5}) : target = _sets.keys.elementAt(r.nextInt(_sets.length)) {
    final others = _sets[target]!;
    cells = [
      for (var i = 0; i < rows * 5; i++)
        i < targetCount ? target : others[r.nextInt(others.length)],
    ]..shuffle(r);
  }

  static const targetCount = 5;
  final String target;
  late final List<String> cells;
}

class LetterGame extends StatefulWidget {
  const LetterGame(this.control, {super.key, this.random, this.rows = 5});
  final ActivityControl control;
  final Random? random;
  final int rows;

  @override
  State<LetterGame> createState() => _LetterGameState();
}

class _LetterGameState extends State<LetterGame> {
  late final _board = Board(widget.random ?? Random(), rows: widget.rows);
  final _tapped = <int>{};

  int get _found => _tapped.where((i) => _board.cells[i] == _board.target).length;

  void _tap(int i) {
    setState(() => _tapped.add(i));
    widget.control.answer(
      correct: _board.cells[i] == _board.target,
      finished: _found == Board.targetCount,
      progress: _found / Board.targetCount,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          'Tüm ${_board.target} harflerini bul',
          style: t.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        GameGrid(
          columns: 5,
          children: [
            for (final (i, letter) in _board.cells.indexed)
              GameCell(
                letter,
                key: ValueKey('cell-$i'),
                hit: _tapped.contains(i) ? letter == _board.target : null,
                onTap: _tapped.contains(i) ? null : () => _tap(i),
              ),
          ],
        ),
      ],
    );
  }
}

/// Basılabilir oyun taşı. [hit] null ise henüz sonuçlanmadı, [lit] yanıyor.
class GameCell extends StatelessWidget {
  const GameCell(
    this.label, {
    super.key,
    this.icon,
    this.hit,
    this.lit = false,
    required this.onTap,
  });
  final String label;

  /// Varsa yazının yerine gösterilir; [label] ekran okuyucuya kalır.
  final IconData? icon;
  final bool? hit;
  final bool lit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final (back, front) = lit
        ? (const Color(0xFFFACC15), const Color(0xFF422006))
        : switch (hit) {
            null => (c.surfaceContainerLowest, c.onSurface),
            true => (c.primary, c.onPrimary),
            false => (c.errorContainer, c.onErrorContainer),
          };
    final quick = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 150);
    return Semantics(
      button: true,
      label: switch (hit) {
        null => label,
        true => '$label, doğru',
        false => '$label, yanlış',
      },
      excludeSemantics: true,
      onTap: onTap,
      child: AnimatedScale(
        scale: lit ? 1.06 : (hit == null ? 1 : 0.94),
        duration: quick,
        child: AnimatedContainer(
          duration: quick,
          decoration: BoxDecoration(
            color: back,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.outlineVariant),
            // Taşın alt kenarı; sonuçlanan taş basılı kalır.
            boxShadow: [
              if (hit == null) BoxShadow(color: c.outlineVariant, offset: const Offset(0, 4)),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(6),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: icon != null
                            ? Icon(icon, size: 52, color: front)
                            : Text(
                                label,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: front,
                                ),
                              ),
                      ),
                    ),
                    if (hit case final hit?)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Icon(hit ? Icons.check : Icons.close, size: 16, color: front),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GameGrid extends StatelessWidget {
  const GameGrid({super.key, required this.columns, required this.children});
  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: GridView.count(
      crossAxisCount: columns,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: children,
    ),
  );
}

/// Karışık sayılara küçükten büyüğe dokunulur.
class NumberGame extends StatefulWidget {
  const NumberGame(this.control, {super.key, required this.size});
  final ActivityControl control;

  /// Tablonun bir kenarı.
  final int size;

  @override
  State<NumberGame> createState() => _NumberGameState();
}

class _NumberGameState extends State<NumberGame> {
  late final _count = widget.size * widget.size;
  late final _numbers = [for (var i = 1; i <= _count; i++) i]..shuffle();
  int _next = 1;
  int? _wrong;

  void _tap(int n) {
    final correct = n == _next;
    setState(() {
      _wrong = correct ? null : n;
      if (correct) _next++;
    });
    widget.control.answer(
      correct: correct,
      finished: _next > _count,
      progress: (_next - 1) / _count,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        Text('Sayılara küçükten büyüğe dokun', style: t.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text('Sıradaki sayı: ${min(_next, _count)}', style: t.titleMedium),
        ),
        const SizedBox(height: 24),
        GameGrid(
          columns: widget.size,
          children: [
            for (final n in _numbers)
              GameCell(
                '$n',
                key: ValueKey('sayi-$n'),
                hit: n < _next ? true : (n == _wrong ? false : null),
                onTap: n < _next ? null : () => _tap(n),
              ),
          ],
        ),
      ],
    );
  }
}

/// Metindeki kelimeyi anlamıyla eşleştirir.
class WordGame extends StatefulWidget {
  const WordGame(this.control, {super.key, required this.text});
  final ActivityControl control;
  final ReadingText text;

  @override
  State<WordGame> createState() => _WordGameState();
}

class _WordGameState extends State<WordGame> {
  late final _words = widget.text.words.keys.toList()..shuffle();
  late List<String> _options = _shuffled();
  final _wrong = <String>{};
  int _i = 0;

  List<String> _shuffled() => widget.text.words.values.toList()..shuffle();

  void _tap(String option) {
    final correct = option == widget.text.words[_words[_i]];
    final last = _i == _words.length - 1;
    setState(() {
      if (!correct) {
        _wrong.add(option);
      } else if (!last) {
        _i++;
        _wrong.clear();
        _options = _shuffled();
      }
    });
    widget.control.answer(
      correct: correct,
      finished: correct && last,
      progress: _i / _words.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Kelime ${_i + 1} / ${_words.length}', textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(_words[_i], textAlign: TextAlign.center, style: t.headlineMedium),
        ),
        const SizedBox(height: 8),
        const Text('Hangisi bu kelimenin anlamı?', textAlign: TextAlign.center),
        const SizedBox(height: 24),
        for (final o in _options) _Choice(o, wrong: _wrong.contains(o), onTap: () => _tap(o)),
      ],
    );
  }
}

/// Metindeki olayları sırasıyla seçtirir.
class OrderGame extends StatefulWidget {
  const OrderGame(this.control, {super.key, required this.text});
  final ActivityControl control;
  final ReadingText text;

  @override
  State<OrderGame> createState() => _OrderGameState();
}

class _OrderGameState extends State<OrderGame> {
  late final _items = widget.text.order.toList()..shuffle();
  final _wrong = <String>{};
  int _next = 0;

  void _tap(String item) {
    final order = widget.text.order;
    final correct = item == order[_next];
    setState(() {
      if (correct) {
        _next++;
        _wrong.clear();
      } else {
        _wrong.add(item);
      }
    });
    widget.control.answer(
      correct: correct,
      finished: _next == order.length,
      progress: _next / order.length,
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        liveRegion: true,
        child: Text(
          _next == 0 ? 'Metinde hangisi ilk sırada?' : 'Sırada hangisi var?',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      const SizedBox(height: 24),
      for (final item in _items)
        _Choice(
          item,
          wrong: _wrong.contains(item),
          number: widget.text.order.indexOf(item) < _next
              ? widget.text.order.indexOf(item) + 1
              : null,
          onTap: () => _tap(item),
        ),
    ],
  );
}

class _Choice extends StatelessWidget {
  const _Choice(this.label, {required this.wrong, this.number, required this.onTap});
  final String label;
  final bool wrong;

  /// Doğru yerleştirilen seçeneğin sırası.
  final int? number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Card(
      color: wrong ? c.errorContainer : (number != null ? c.secondaryContainer : null),
      child: ListTile(
        title: Text(label),
        leading: number == null ? null : CircleAvatar(child: Text('$number')),
        trailing: wrong ? const Icon(Icons.close, semanticLabel: 'Yanlış') : null,
        onTap: wrong || number != null ? null : onTap,
      ),
    );
  }
}
