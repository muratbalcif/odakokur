import 'package:material_ui/material_ui.dart';

import 'store.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int? _band;
  int _goal = 10;

  Future<void> _start() async {
    store
      ..ageBand = _band
      ..goalMinutes = _goal;
    try {
      await store.save();
    } catch (_) {
      store.ageBand = null;
      if (mounted) showSaveError(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Text('OdakOkur', style: t.headlineLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('Dikkatini topla, anlayarak daha akıcı oku.', style: t.bodyLarge),
            const SizedBox(height: 32),
            Text('Kaç yaşındasın?', style: t.titleLarge),
            const SizedBox(height: 12),
            AgePicker(value: _band, onChanged: (v) => setState(() => _band = v)),
            const SizedBox(height: 32),
            Text('Günlük hedefin', style: t.titleLarge),
            const SizedBox(height: 12),
            GoalPicker(value: _goal, onChanged: (v) => setState(() => _goal = v)),
            const SizedBox(height: 32),
            const PrivacyNote(),
            const SizedBox(height: 24),
            FilledButton(onPressed: _band == null ? null : _start, child: const Text('Başla')),
          ],
        ),
      ),
    );
  }
}

void showSaveError(BuildContext context) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Kaydedilemedi. Lütfen tekrar dene.')));

class AgePicker extends StatelessWidget {
  const AgePicker({super.key, required this.value, required this.onChanged});
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (i, b) in ageBands.indexed)
        ChoiceChip(label: Text(b), selected: value == i, onSelected: (_) => onChanged(i)),
    ],
  );
}

class GoalPicker extends StatelessWidget {
  const GoalPicker({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final m in const [5, 10, 15])
        ChoiceChip(label: Text('$m dakika'), selected: value == m, onSelected: (_) => onChanged(m)),
    ],
  );
}

class PrivacyNote extends StatelessWidget {
  const PrivacyNote({super.key});

  @override
  Widget build(BuildContext context) => const Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(child: Icon(Icons.lock_outline)),
      SizedBox(width: 12),
      Expanded(
        child: Text(
          'Hesap gerekmez. Sonuçların bu cihazda tutulur, bize gönderilmez. '
          'Uygulamayı silersen sonuçların da silinebilir.',
        ),
      ),
    ],
  );
}
