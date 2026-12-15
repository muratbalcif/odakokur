import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'activity.dart';
import 'focus_games.dart';
import 'game.dart';
import 'motion.dart';
import 'store.dart';

typedef GameInfo = ({
  String title,
  String skill,
  IconData icon,
  List<Color> colors,
  Widget Function(ActivityControl) builder,
});

// Renkler beyaz yazıyla okunacak kadar koyu.
final games = <AttentionGame, GameInfo>{
  AttentionGame.sayi: (
    title: 'Sayı tablosu',
    skill: 'Görsel tarama',
    icon: Icons.grid_view_rounded,
    colors: const [Color(0xFF2563EB), Color(0xFF3730A3)],
    builder: (c) => NumberGame(c, size: min(store.level + 2 + (c.stage - 1) ~/ 2, 6)),
  ),
  AttentionGame.harf: (
    title: 'Hedef harfi bul',
    skill: 'Seçici dikkat',
    icon: Icons.center_focus_strong,
    colors: const [Color(0xFF0F766E), Color(0xFF134E4A)],
    builder: (c) => LetterGame(c, rows: 5 + (c.stage - 1) ~/ 2),
  ),
  AttentionGame.renk: (
    title: 'Renk tuzağı',
    skill: 'Çeldiriciye direnme',
    icon: Icons.palette,
    colors: const [Color(0xFFBE185D), Color(0xFF6B21A8)],
    builder: (c) => ColorGame(c, stage: c.stage),
  ),
  AttentionGame.farkli: (
    title: 'Farklı olanı bul',
    skill: 'Ayrıntıyı görme',
    icon: Icons.search,
    colors: const [Color(0xFFC2410C), Color(0xFF7C2D12)],
    builder: (c) => OddGame(c, stage: c.stage),
  ),
  AttentionGame.hafiza: (
    title: 'Işık sırası',
    skill: 'Akılda tutma',
    icon: Icons.lightbulb,
    colors: const [Color(0xFF7C3AED), Color(0xFF4C1D95)],
    builder: (c) => MemoryGame(c, stage: c.stage),
  ),
};

void openGame(BuildContext context, AttentionGame game) {
  final info = games[game]!;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ActivityScreen(
        title: info.title,
        stop: game.name,
        game: game,
        color: info.colors.first,
        builder: info.builder,
      ),
    ),
  );
}

class GamesTab extends StatelessWidget {
  const GamesTab({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => ListView(
      padding: EdgeInsets.symmetric(
        vertical: 16,
        horizontal: max(16, (MediaQuery.sizeOf(context).width - 560) / 2),
      ),
      children: [
        for (final game in games.keys)
          _GameCard(game, today: !store.stepDone(TrainStep.isinma) && store.nextGame == game),
        Text(
          'Bunlar alıştırma oyunlarıdır, klinik dikkat testi değildir.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _GameCard extends StatelessWidget {
  const _GameCard(this.game, {required this.today});
  final AttentionGame game;

  /// Bugünkü antrenmanın ısınma oyunu.
  final bool today;

  @override
  Widget build(BuildContext context) {
    final info = games[game]!;
    final t = Theme.of(context).textTheme
        .apply(bodyColor: Colors.white, displayColor: Colors.white);
    final stage = store.stageOf(game);
    return Card(
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: info.colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: InkWell(
          onTap: () => openGame(context, game),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (today)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Bugünkü ısınman',
                            style: t.labelLarge!.copyWith(color: info.colors.last),
                          ),
                        ),
                      Text(info.title, style: t.titleLarge!.copyWith(fontWeight: FontWeight.w800)),
                      Text(info.skill, style: t.bodyMedium),
                      const SizedBox(height: 14),
                      Semantics(
                        label: '${AttentionGame.maxStage} aşamadan $stage',
                        excludeSemantics: true,
                        child: Wrap(
                          spacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (var i = 1; i <= AttentionGame.maxStage; i++)
                              Container(
                                width: 18,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i <= stage ? Colors.white : Colors.white30,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            Text('Aşama $stage', style: t.labelLarge),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                RepaintBoundary(
                  child: Looping(
                    seconds: 4,
                    builder: (a) => AnimatedBuilder(
                      animation: a,
                      builder: (_, child) => Transform.translate(
                        // Kartlar aynı anda inip kalkmasın.
                        offset: Offset(0, 5 * sin(2 * pi * a.value + game.index)),
                        child: child,
                      ),
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.white24,
                        child: Icon(info.icon, size: 40, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
