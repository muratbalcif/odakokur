import 'dart:async';
import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'active_timer.dart';
import 'activity.dart';
import 'onboarding.dart';
import 'store.dart';
import 'texts.dart';

typedef Span = ({int start, int end});

List<Span> wordSpans(String body) => [
  for (final m in RegExp(r'\S+').allMatches(body)) (start: m.start, end: m.end),
];

/// Noktalama ve paragraf sınırını aşmayan, en çok üç kelimelik gruplar.
List<Span> groupSpans(String body) {
  final out = <Span>[];
  final part = <Span>[];
  final words = wordSpans(body);
  for (final (i, w) in words.indexed) {
    part.add(w);
    final last = i == words.length - 1;
    if (!last &&
        !body.substring(w.end, words[i + 1].start).contains('\n') &&
        !RegExp(r'[.,;:!?…]["”’)]*$').hasMatch(body.substring(w.start, w.end))) {
      continue;
    }
    // Kalan tek kelime yalnız kalmasın diye eşit bölünür: 4 → 2+2, 7 → 3+2+2.
    for (var left = (part.length / 3).ceil(); left > 0; left--) {
      final n = (part.length / left).ceil();
      out.add((start: part.first.start, end: part[n - 1].end));
      part.removeRange(0, n);
    }
  }
  return out;
}

/// Okunmuş bir metinle akıcılık çalışması. Hızı uygulama belirlediği için
/// sonucu okuma hızı ölçümü sayılmaz.
class DrillScreen extends StatefulWidget {
  const DrillScreen({super.key, required this.text, required this.drill, required this.pace});
  final ReadingText text;
  final Drill drill;

  /// Dakikadaki kelime; null ise kişi kendisi ilerletir.
  final int? pace;

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> {
  ActiveTimer? _timer;
  Timer? _tick;
  final _scroll = ScrollController();
  final _textKey = GlobalKey();
  late int? _pace = widget.pace;
  bool _self = false, _done = false, _saving = false, _saved = false;
  int _i = 0;

  bool get _groups => _self || widget.drill == Drill.grup;
  late final _units = _groups ? groupSpans(widget.text.body) : wordSpans(widget.text.body);
  late final _letters = _units.fold(0, (s, u) => s + u.end - u.start);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ekran okuyucu, kendiliğinden değişen metne yetişemez.
    if (_timer == null) _self = _pace == null || MediaQuery.accessibleNavigationOf(context);
  }

  @override
  void dispose() {
    _tick?.cancel();
    _scroll.dispose();
    if (_timer != null) {
      _timer!.dispose();
      WakelockPlus.disable().ignore();
    }
    super.dispose();
  }

  void _start() {
    WakelockPlus.enable().ignore();
    _timer = ActiveTimer(_sync);
    _sync();
  }

  /// Duraklama, tempo ya da konum değişince bekleyen adımı yeniden kurar.
  void _sync() {
    _tick?.cancel();
    setState(() {});
    if (_self || _done || !_timer!.running) return;
    final u = _units[_i];
    // Uzun kelimeye daha çok süre düşer; metnin toplam hızı tempoya eşittir.
    final ms = widget.text.wordCount * 60000 / _pace! * (u.end - u.start) / _letters;
    _tick = Timer(Duration(milliseconds: ms.round()), () => _go(1));
  }

  void _go(int step) {
    if (_i + step >= _units.length) {
      _done = true;
      _timer!.pause();
      _save();
      return;
    }
    _i += step;
    _sync();
    if (!_groups) WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
  }

  /// Vurgulanan satırı ekranın üst yarısında tutar.
  void _follow() {
    final paragraph = _textKey.currentContext?.findRenderObject();
    if (paragraph is! RenderParagraph || !_scroll.hasClients) return;
    final y = paragraph.getOffsetForCaret(TextPosition(offset: _units[_i].start), Rect.zero).dy;
    final p = _scroll.position;
    final target = min(p.maxScrollExtent, max(0.0, y - p.viewportDimension / 3));
    if ((target - p.pixels).abs() < 4) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  void _changePace(double factor) {
    _pace = (_pace! * factor).round().clamp(Store.minPace, Store.maxPace);
    _sync();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await store.addGame(
        GameResult(stop: widget.drill.stop, errors: 0, activeMs: _timer!.ms, at: DateTime.now()),
      );
      _saved = true;
    } catch (_) {
      if (mounted) showSaveError(context);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final title = _groups ? 'Kelime grupları' : 'Tempolu okuma';
    if (_timer == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Centered([
          Text(widget.text.title, style: t.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(
            _self
                ? 'Her ekranda birkaç kelime göreceksin. Hepsini bir bakışta okumayı dene, '
                      'hazır olunca ilerle.'
                : _groups
                ? 'Kelimeler gruplar hâlinde gelecek. Her grubu bir bakışta okumayı dene.'
                : 'Vurguyu gözünle izleyerek oku. Yetişemezsen yavaşlat; amaç anlamayı koruyarak '
                      'akıcı okumak.',
            textAlign: TextAlign.center,
          ),
          if (!_self) ...[
            const SizedBox(height: 12),
            Text('Tempo: $_pace kelime/dk', style: t.titleMedium),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: _start, child: const Text('Çalışmaya başla')),
        ]),
      );
    }
    final running = _timer!.running;
    return LeaveGuard(
      active: !_saved,
      timer: _done ? null : _timer,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            if (running)
              IconButton(
                tooltip: 'Duraklat',
                icon: const Icon(Icons.pause),
                onPressed: _timer!.pause,
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: _done
              ? Centered([
                  Text('Çalışma tamam!', style: t.headlineMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  const Text(
                    'Metin okurken acele etme: kendi hızında, anlayarak oku.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  if (_saved)
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Tamam'),
                    )
                  else
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: const Text('Sonucu kaydet'),
                    ),
                ])
              : !running
              ? Centered([
                  const Text('Duraklatıldı'),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: _timer!.resume, child: const Text('Devam et')),
                ])
              : Column(
                  children: [
                    ExcludeSemantics(
                      child: LinearProgressIndicator(value: (_i + 1) / _units.length),
                    ),
                    Expanded(child: _groups ? _group(context) : _page(context)),
                    Padding(padding: const EdgeInsets.all(16), child: _controls()),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _group(BuildContext context) => Centered([
    Semantics(
      liveRegion: true,
      child: Text(
        widget.text.body.substring(_units[_i].start, _units[_i].end),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: store.fontSize * 1.5, height: 1.5, fontWeight: FontWeight.w600),
      ),
    ),
  ]);

  Widget _page(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final body = widget.text.body;
    final u = _units[_i];
    return SingleChildScrollView(
      controller: _scroll,
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Text.rich(
            key: _textKey,
            TextSpan(
              style: TextStyle(fontSize: store.fontSize, height: 1.7),
              children: [
                TextSpan(text: body.substring(0, u.start)),
                // Kalınlık değişmez; yoksa satırlar kayar.
                TextSpan(
                  text: body.substring(u.start, u.end),
                  style: TextStyle(backgroundColor: c.primary, color: c.onPrimary),
                ),
                TextSpan(text: body.substring(u.end)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _controls() => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 16,
    runSpacing: 8,
    children: _self
        ? [
            OutlinedButton(onPressed: _i == 0 ? null : () => _go(-1), child: const Text('Önceki')),
            FilledButton(
              onPressed: () => _go(1),
              child: Text(_i == _units.length - 1 ? 'Bitir' : 'Sonraki'),
            ),
          ]
        : [
            IconButton.filledTonal(
              tooltip: 'Yavaşlat',
              icon: const Icon(Icons.remove),
              onPressed: _pace! > Store.minPace ? () => _changePace(0.9) : null,
            ),
            Text('$_pace kelime/dk'),
            IconButton.filledTonal(
              tooltip: 'Hızlandır',
              icon: const Icon(Icons.add),
              onPressed: _pace! < Store.maxPace ? () => _changePace(1.1) : null,
            ),
          ],
  );
}
