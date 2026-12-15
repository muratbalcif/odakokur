import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'activity.dart';
import 'friends.dart';
import 'game.dart';
import 'games_tab.dart';
import 'motion.dart';
import 'reading.dart';
import 'scenes.dart';
import 'store.dart';
import 'texts.dart';
import 'training.dart';

typedef Region = ({String name, String friend, String emoji, SceneDraw scene, FriendDraw draw});

const regions = <Region>[
  (name: 'Merak Ormanı', friend: 'Tilki Fındık', emoji: '🦊', scene: drawForest, draw: drawFox),
  (name: 'Keşif Körfezi', friend: 'Yunus Dalga', emoji: '🐬', scene: drawBay, draw: drawDolphin),
  (name: 'Yıldız Tepesi', friend: 'Baykuş Bilge', emoji: '🦉', scene: drawStarHill, draw: drawOwl),
  (
    name: 'Rüzgâr Vadisi',
    friend: 'Kartal Poyraz',
    emoji: '🦅',
    scene: drawWindValley,
    draw: drawEagle,
  ),
  (name: 'Buz Ülkesi', friend: 'Penguen Pıtır', emoji: '🐧', scene: drawIceLand, draw: drawPenguin),
  (
    name: 'Zaman Şehri',
    friend: 'Kaplumbağa Tosbi',
    emoji: '🐢',
    scene: drawTimeCity,
    draw: drawTurtle,
  ),
];

const _stops = {
  StopKind.oku: ('Oku', Icons.menu_book),
  StopKind.kelime: ('Kelime avı', Icons.search),
  StopKind.sira: ('Sıraya koy', Icons.format_list_numbered),
  StopKind.harf: ('Harf bul', Icons.center_focus_strong),
};

void _open(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

void openStop(BuildContext context, ReadingText text, StopKind kind) {
  if (kind == StopKind.oku) return _open(context, ReadingScreen(text: text));
  final i = store.worldTexts.indexOf(text);
  _open(
    context,
    ActivityScreen(
      title: _stops[kind]!.$1,
      stop: '${text.id}/${kind.name}',
      mascot: FriendView(regions[i].draw, size: 140, happy: true),
      reward: () => store.regionDone(text.id)
          ? '${regions[i].emoji} ${regions[i].friend} yol arkadaşın!'
          : null,
      builder: (control) => switch (kind) {
        StopKind.kelime => WordGame(control, text: text),
        StopKind.sira => OrderGame(control, text: text),
        // Tahta iki bölgede bir satır büyür.
        _ => LetterGame(control, rows: 5 + i ~/ 2),
      },
    ),
  );
}

void openStep(BuildContext context, TrainStep step) {
  switch (step) {
    case TrainStep.isinma:
      final game = store.nextGame;
      if (game != AttentionGame.harf) return openGame(context, game);
      // Haritada bekleyen bir harf durağı varsa ısınma onu tamamlar.
      final waiting = store.worldTexts
          .where((t) => store.hasRead(t.id) && store.starsOf(t.id, StopKind.harf) == 0)
          .firstOrNull;
      if (waiting == null) return openGame(context, game);
      openStop(context, waiting, StopKind.harf);
    case TrainStep.hiz:
      _open(
        context,
        DrillScreen(
          text: store.drillText ?? store.trainingText,
          drill: store.pace == null ? Drill.grup : store.nextDrill,
          pace: store.pace,
        ),
      );
    case TrainStep.okuma:
      openStop(context, store.trainingText, StopKind.oku);
  }
}

String _stepLabel(TrainStep step) => switch (step) {
  TrainStep.isinma =>
    store.stepDone(step) ? 'Dikkat ısınması' : 'Dikkat ısınması: ${games[store.nextGame]!.title}',
  TrainStep.hiz => store.showSpeed ? 'Hız çalışması' : 'Akıcı okuma',
  TrainStep.okuma => store.firstDay && store.showSpeed ? 'Başlangıç ölçümü' : 'Metin ve sorular',
};

class WorldView extends StatelessWidget {
  const WorldView({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => ListView(
      // Tablette ve yan çevrilince harita yayılmasın.
      padding: EdgeInsets.symmetric(
        vertical: 16,
        horizontal: max(16, (MediaQuery.sizeOf(context).width - 560) / 2),
      ),
      children: [
        _Header(next: store.nextStop),
        for (final (i, text) in store.worldTexts.indexed) _RegionCard(regions[i], text),
      ],
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.next});
  final (ReadingText, StopKind)? next;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final minutes = store.todayMs ~/ 60000;
    final step = store.nextStep;
    final own = store.worldTexts;
    final stars = [
      for (final text in own)
        for (final k in StopKind.values) store.starsOf(text.id, k),
    ].reduce((a, b) => a + b);
    final friends = [
      for (final (i, text) in own.indexed)
        if (store.regionDone(text.id)) regions[i],
    ];
    return Card(
      color: c.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              runSpacing: 4,
              children: [
                Text(
                  '$stars / ${own.length * StopKind.values.length * 3} yıldız',
                  style: t.titleMedium,
                ),
                Text(
                  minutes >= store.goalMinutes
                      ? 'Bugünkü hedef tamam: $minutes dk'
                      : 'Bugün $minutes / ${store.goalMinutes} dk',
                  style: t.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: (store.todayMs / (store.goalMinutes * 60000)).clamp(0, 1),
                backgroundColor: c.surface,
                minHeight: 10,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            if (friends.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Yol arkadaşların: ${friends.map((r) => '${r.emoji} ${r.friend}').join(', ')}'),
            ],
            const SizedBox(height: 16),
            Text(
              step == null ? 'Bugünkü antrenman tamam!' : 'Bugünkü antrenman',
              style: t.titleLarge,
            ),
            const SizedBox(height: 8),
            for (final s in store.steps)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      store.stepDone(s) ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: c.primary,
                      semanticLabel: store.stepDone(s) ? 'Tamamlandı' : 'Bekliyor',
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_stepLabel(s))),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            if (step != null)
              FilledButton(
                onPressed: () => openStep(context, step),
                child: Text(
                  step == store.steps.first ? 'Antrenmana başla' : 'Devam et: ${_stepLabel(step)}',
                  textAlign: TextAlign.center,
                ),
              )
            else if (next case (final text, final kind))
              FilledButton(
                onPressed: () => openStop(context, text, kind),
                child: Text(
                  kind == StopKind.oku ? 'Oku: ${text.title}' : 'Sıradaki: ${_stops[kind]!.$1}',
                  textAlign: TextAlign.center,
                ),
              )
            else
              const Text('Dünyayı tamamladın! Durakları tekrar oynayabilirsin.'),
          ],
        ),
      ),
    );
  }
}

const _nodeWidth = 148.0;
const _bends = [-0.9, 0.5, -0.4, 0.9];

class _RegionCard extends StatelessWidget {
  const _RegionCard(this.region, this.text);
  final Region region;
  final ReadingText text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final open = store.isOpen(text.id, StopKind.oku);
    final done = store.regionDone(text.id);
    final light = Theme.of(context).brightness == Brightness.light;
    final next = store.nextStop;
    // Yol arkadaşı sıradaki durakta bekler; bölge bitince son durakta kalır.
    final friendAt = next?.$1 == text
        ? next!.$2
        : done
        ? StopKind.values.last
        : null;
    final content = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(region.name, style: t.titleLarge),
                    Text(
                      done
                          ? '${region.friend} yol arkadaşın'
                          : open
                          ? text.title
                          : 'Önceki bölgeyi bitirince açılır',
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 64), // Güneşin yeri.
            ],
          ),
          const SizedBox(height: 48),
          for (final k in StopKind.values) ...[
            if (k.index > 0)
              SizedBox(
                height: 28,
                child: CustomPaint(
                  painter: _Path(
                    _bends[k.index - 1],
                    _bends[k.index],
                    light ? const Color(0xFF78350F) : const Color(0xFFFDE68A),
                  ),
                ),
              ),
            Stack(
              children: [
                Align(alignment: Alignment(_bends[k.index], 0), child: _Stop(text, k)),
                if (k == friendAt)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Align(
                        alignment: Alignment(_bends[k.index] < 0 ? 0.7 : -0.7, 0),
                        child: PopIn(key: ValueKey(k), child: FriendView(region.draw)),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
    return Card(
      child: Stack(
        children: [
          Positioned.fill(child: SceneView(region.scene)),
          content,
        ],
      ),
    );
  }
}

class _Path extends CustomPainter {
  const _Path(this.from, this.to, this.color);
  final double from, to;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double a) => _nodeWidth / 2 + (size.width - _nodeWidth) * (a + 1) / 2;
    final path = Path()
      ..moveTo(x(from), 0)
      ..cubicTo(x(from), size.height, x(to), 0, x(to), size.height);
    final paint = Paint()..color = color;
    for (final m in path.computeMetrics()) {
      for (var d = 4.0; d < m.length; d += 12) {
        canvas.drawCircle(m.getTangentForOffset(d)!.position, 2.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Path old) => old.from != from || old.to != to || old.color != color;
}

class _Stop extends StatelessWidget {
  const _Stop(this.text, this.kind);
  final ReadingText text;
  final StopKind kind;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final (label, icon) = _stops[kind]!;
    final open = store.isOpen(text.id, kind);
    final stars = store.starsOf(text.id, kind);
    final next = store.nextStop == (text, kind);
    final onTap = open ? () => openStop(context, text, kind) : null;
    return Semantics(
      button: true,
      enabled: open,
      label:
          '$label, ${!open
              ? 'kilitli'
              : stars > 0
              ? '3 yıldızdan $stars'
              : 'yeni'}',
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox(
        width: _nodeWidth,
        child: InkWell(
          key: ValueKey('${text.id}/${kind.name}'),
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Column(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: !open
                    ? c.surfaceContainerHighest
                    : next
                    ? c.primary
                    : c.surface,
                foregroundColor: !open
                    ? c.onSurfaceVariant
                    : next
                    ? c.onPrimary
                    : c.primary,
                child: Icon(open ? icon : Icons.lock_outline, size: 30),
              ),
              const SizedBox(height: 4),
              // Çizimin üstünde okunabilsin diye zeminli.
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  child: Column(
                    children: [
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      if (stars > 0) StarRow(stars, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
