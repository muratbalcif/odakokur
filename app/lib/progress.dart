import 'package:material_ui/material_ui.dart';

import 'games_tab.dart';
import 'store.dart';

class ProgressView extends StatefulWidget {
  const ProgressView({super.key});

  @override
  State<ProgressView> createState() => _ProgressViewState();
}

class _ProgressViewState extends State<ProgressView> {
  late int _level = store.level;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      // Farklı seviyeler ve tekrar okumalar aynı grafikte kıyaslanmaz.
      final list = store.attempts.where((a) => a.level == _level && !a.repeat).toList();
      final speeds = [
        for (final a in list)
          if (a.wpm case final w?) (a.at, w),
      ];
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<int>(
            segments: [
              for (final l in const [1, 2, 3]) ButtonSegment(value: l, label: Text('Seviye $l')),
            ],
            selected: {_level},
            onSelectionChanged: (s) => setState(() => _level = s.first),
          ),
          const SizedBox(height: 16),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Bu seviyede henüz sonuç yok. Bir metin okuyunca burada göreceksin.',
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            _Bars(
              title: 'Anlama',
              rows: [for (final a in list) (a.at, a.comprehension)],
              max: 100,
              format: (v) => '%$v',
            ),
            if (store.showSpeed && speeds.isNotEmpty)
              _Bars(
                title: 'Okuma hızı',
                rows: speeds,
                max: speeds.map((s) => s.$2).reduce((a, b) => a > b ? a : b),
                format: (v) => '$v kelime/dk',
              ),
            const Text('Yalnızca aynı seviyedeki metinlerin ilk okunuşları gösterilir.'),
          ],
          const SizedBox(height: 16),
          for (final MapEntry(key: game, value: info) in games.entries)
            if (store.games.where((g) => g.attention == game) case final played
                when played.isNotEmpty)
              Card(
                child: ListTile(
                  leading: Icon(info.icon),
                  title: Text(info.title),
                  subtitle: Text(
                    'Aşama ${store.stageOf(game)} • ${played.length} oyun • '
                    'son oyunda ${played.last.errors} hata',
                  ),
                ),
              ),
        ],
      );
    },
  );
}

class _Bars extends StatelessWidget {
  const _Bars({required this.title, required this.rows, required this.max, required this.format});
  final String title;
  final List<(DateTime, int)> rows;
  final int max;
  final String Function(int) format;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          for (final (at, v) in rows) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              alignment: WrapAlignment.spaceBetween,
              children: [Text('${at.day}.${at.month}.${at.year}'), Text(format(v))],
            ),
            const SizedBox(height: 4),
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: v / max,
                minHeight: 10,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
