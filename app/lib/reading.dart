import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'active_timer.dart';
import 'activity.dart';
import 'onboarding.dart';
import 'store.dart';
import 'texts.dart';

class ReadingScreen extends StatefulWidget {
  const ReadingScreen({super.key, required this.text});
  final ReadingText text;

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  late final _timer = ActiveTimer(() => setState(() {}));
  bool _started = false;

  void _start() {
    // Uzun metinde dokunma olmayınca ekran kilitlenip süreyi kesmesin.
    WakelockPlus.enable().ignore();
    setState(() {
      _started = true;
      _timer;
    });
  }

  @override
  void dispose() {
    if (_started) {
      _timer.dispose();
      WakelockPlus.disable().ignore();
    }
    super.dispose();
  }

  void _font(double delta) {
    setState(() => store.fontSize = (store.fontSize + delta).clamp(16, 32));
    store.save().ignore(); // Yazı boyutu kaydı okumayı bölmemeli.
  }

  void _finish() {
    _timer.pause();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(text: widget.text, activeMs: _timer.ms),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    if (!_started) {
      return Scaffold(
        appBar: AppBar(),
        body: Centered([
          Text(
            text.title,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text('${text.wordCount} kelime • ${text.questions.length} soru'),
          const SizedBox(height: 12),
          Text(
            store.showSpeed && store.firstDay && !store.hasRead(text.id)
                ? 'Bu ilk ölçümün. Her zamanki gibi, anlayarak oku; ardından sorular gelecek.'
                : 'Kendi hızında oku. Bitirince metinle ilgili sorular gelecek.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _start, child: const Text('Okumaya başla')),
        ]),
      );
    }
    return LeaveGuard(
      timer: _timer,
      child: Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              tooltip: 'Yazıyı küçült',
              icon: const Icon(Icons.text_decrease),
              onPressed: store.fontSize > 16 ? () => _font(-2) : null,
            ),
            IconButton(
              tooltip: 'Yazıyı büyüt',
              icon: const Icon(Icons.text_increase),
              onPressed: store.fontSize < 32 ? () => _font(2) : null,
            ),
            if (_timer.running)
              IconButton(
                tooltip: 'Duraklat',
                icon: const Icon(Icons.pause),
                onPressed: _timer.pause,
              ),
          ],
        ),
        // Duraklatınca metin gizlenir; yoksa süre işlemeden okunabilir.
        body: SafeArea(
          top: false,
          child: !_timer.running
              ? Centered([
                  const Text('Duraklatıldı'),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: _timer.resume, child: const Text('Devam et')),
                ])
              : SingleChildScrollView(
                  // Devam edince kalınan yere döner.
                  key: const PageStorageKey('metin'),
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(text.title, style: Theme.of(context).textTheme.headlineSmall),
                          const SizedBox(height: 16),
                          Text(text.body, style: TextStyle(fontSize: store.fontSize, height: 1.7)),
                          const SizedBox(height: 32),
                          FilledButton(
                            onPressed: _finish,
                            child: const Text('Bitirdim, sorulara geç'),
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

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.text, required this.activeMs});
  final ReadingText text;
  final int activeMs;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _answers = <int>[];
  int? _choice;
  bool _saving = false;

  Future<void> _next() async {
    final questions = widget.text.questions;
    if (_answers.length < questions.length - 1) {
      setState(() {
        _answers.add(_choice!);
        _choice = null;
      });
      return;
    }
    final answers = [..._answers, _choice!];
    final attempt = Attempt(
      textId: widget.text.id,
      level: widget.text.level,
      words: widget.text.wordCount,
      activeMs: widget.activeMs,
      correct: [
        for (final (i, q) in questions.indexed)
          if (q.answer == answers[i]) i,
      ].length,
      total: questions.length,
      repeat: store.hasRead(widget.text.id),
      at: DateTime.now(),
    );
    setState(() => _saving = true);
    try {
      await store.addAttempt(attempt);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSaveError(context);
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(text: widget.text, attempt: attempt, answers: answers),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final i = _answers.length;
    final questions = widget.text.questions;
    final q = questions[i];
    final c = Theme.of(context).colorScheme;
    return LeaveGuard(
      child: Scaffold(
        appBar: AppBar(title: Text('Soru ${i + 1} / ${questions.length}')),
        body: SafeArea(
          top: false,
          child: ListView(
            key: ValueKey(i),
            padding: const EdgeInsets.all(24),
            children: [
              Text(q.prompt, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 24),
              for (final (n, option) in q.options.indexed)
                Card(
                  color: _choice == n ? c.primaryContainer : null,
                  child: ListTile(
                    selected: _choice == n,
                    leading: Icon(
                      _choice == n ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    ),
                    title: Text(option),
                    onTap: _saving ? null : () => setState(() => _choice = n),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _choice == null || _saving ? null : _next,
                child: Text(i == questions.length - 1 ? 'Bitir' : 'Sonraki soru'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.text, required this.attempt, required this.answers});
  final ReadingText text;
  final Attempt attempt;
  final List<int> answers;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final wpm = attempt.wpm;
    return Scaffold(
      appBar: AppBar(title: const Text('Sonuç')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            StarRow(attempt.stars),
            const SizedBox(height: 16),
            Text('Anlama', style: t.titleMedium),
            Text('%${attempt.comprehension}', style: t.displaySmall),
            Text('${attempt.total} sorudan ${attempt.correct} doğru'),
            if (store.showSpeed) ...[
              const SizedBox(height: 24),
              Text('Okuma hızı', style: t.titleMedium),
              if (wpm == null)
                const Text('Süre bu metin için çok kısa ya da çok uzun; hız hesaplanmadı.')
              else
                Text('$wpm kelime/dk', style: t.displaySmall),
            ],
            if (attempt.repeat) ...[
              const SizedBox(height: 16),
              const Text('Bu metni daha önce okuduğun için sonuç gelişim grafiğine eklenmez.'),
            ],
            const SizedBox(height: 24),
            for (final (i, q) in text.questions.indexed)
              Card(
                child: ListTile(
                  leading: Icon(
                    answers[i] == q.answer ? Icons.check_circle_outline : Icons.cancel_outlined,
                    semanticLabel: answers[i] == q.answer ? 'Doğru' : 'Yanlış',
                  ),
                  title: Text(q.prompt),
                  subtitle: Text('Doğru cevap: ${q.options[q.answer]}'),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Tamam')),
          ],
        ),
      ),
    );
  }
}
