import 'package:material_ui/material_ui.dart';

import 'games_tab.dart';
import 'onboarding.dart';
import 'progress.dart';
import 'reading.dart';
import 'sounds.dart';
import 'store.dart';
import 'texts.dart';
import 'world.dart';

void open(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(const ['OdakOkur', 'Oyunlar', 'Oku', 'Gelişim'][_tab]),
      actions: [
        IconButton(
          tooltip: 'Ayarlar',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => open(context, const SettingsScreen()),
        ),
      ],
    ),
    body: const [WorldView(), GamesTab(), _Library(), ProgressView()][_tab],
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (i) => setState(() => _tab = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Dünyam'),
        NavigationDestination(icon: Icon(Icons.extension_outlined), label: 'Oyunlar'),
        NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Oku'),
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Gelişim'),
      ],
    ),
  );
}

class _Library extends StatelessWidget {
  const _Library();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final level in {store.level, 1, 2, 3}) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              level == store.level ? 'Seviye $level • sana uygun' : 'Seviye $level',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final text in texts.where((t) => t.level == level))
            _Tile(
              icon: store.hasRead(text.id) ? Icons.check_circle_outline : Icons.menu_book,
              title: text.title,
              subtitle: '${text.wordCount} kelime${store.hasRead(text.id) ? ' • okundu' : ''}',
              onTap: () => open(context, ReadingScreen(text: text)),
            ),
        ],
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _save(BuildContext context) async {
    try {
      await store.save();
    } catch (_) {
      if (context.mounted) showSaveError(context);
    }
  }

  Future<void> _delete(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tüm veriler silinsin mi?'),
        content: const Text(
          'Sonuçların ve ayarların kalıcı olarak silinir. Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sil')),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    try {
      await store.clear();
      if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (_) {
      if (context.mounted) showSaveError(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Yaş', style: title),
              const SizedBox(height: 8),
              AgePicker(
                value: store.ageBand,
                onChanged: (v) {
                  store.ageBand = v;
                  _save(context);
                },
              ),
              const SizedBox(height: 24),
              Text('Günlük hedef', style: title),
              const SizedBox(height: 8),
              GoalPicker(
                value: store.goalMinutes,
                onChanged: (v) {
                  store.goalMinutes = v;
                  _save(context);
                },
              ),
              const SizedBox(height: 24),
              Text('Tema', style: title),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (mode, label) in const [
                    (ThemeMode.system, 'Cihaz ayarı'),
                    (ThemeMode.light, 'Açık'),
                    (ThemeMode.dark, 'Koyu'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: store.themeMode == mode,
                      onSelected: (_) {
                        store.themeMode = mode;
                        _save(context);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ses efektleri'),
                subtitle: const Text('Oyunlarda doğru, yanlış ve bitiş sesleri'),
                value: store.sound,
                onChanged: (v) {
                  store.sound = v;
                  playSound('dogru');
                  _save(context);
                },
              ),
              const SizedBox(height: 24),
              const PrivacyNote(),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _delete(context),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Tüm verilerimi sil'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
