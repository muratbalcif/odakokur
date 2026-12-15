import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'active_timer.dart';
import 'motion.dart';
import 'onboarding.dart';
import 'palette.dart';
import 'sounds.dart';
import 'store.dart';

/// Yarım kalan çalışmadan çıkmadan önce sorar.
class LeaveGuard extends StatelessWidget {
  const LeaveGuard({super.key, this.active = true, this.timer, required this.child});
  final bool active;

  /// Soru ekrandayken durur; kalınırsa devam eder.
  final ActiveTimer? timer;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !active,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      final wasRunning = timer?.running ?? false;
      timer?.pause();
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Çalışmadan çıkılsın mı?'),
          content: const Text('Bu çalışma kaydedilmez.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Devam et'),
            ),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Çık')),
          ],
        ),
      );
      if (!context.mounted) return;
      if (leave == true) {
        Navigator.of(context).pop();
      } else if (wasRunning) {
        timer!.resume();
      }
    },
    child: child,
  );
}

class Centered extends StatelessWidget {
  const Centered(this.children, {super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );
}

class StarRow extends StatelessWidget {
  const StarRow(this.stars, {super.key, this.size = 40, this.pop = false});
  final int stars;
  final double size;

  /// Yıldızlar sırayla belirir.
  final bool pop;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '3 yıldızdan $stars',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          if (_star(context, i < stars) case final star)
            pop ? PopIn(delay: i * 0.2, child: star) : star,
      ],
    ),
  );

  Widget _star(BuildContext context, bool full) {
    // Açık zeminde sarı tek başına seçilmez; kontur onu görünür kılar.
    final light = Theme.of(context).brightness == Brightness.light;
    return Stack(
      children: [
        if (full) Icon(Icons.star_rounded, size: size, color: sun),
        Icon(Icons.star_outline_rounded, size: size, color: light ? petrol : sun),
      ],
    );
  }
}

/// Okunur süre: "42 saniye", "1 dakika 5 saniye".
String durationText(int ms) {
  final s = max(1, (ms / 1000).round());
  return [if (s >= 60) '${s ~/ 60} dakika', if (s % 60 > 0) '${s % 60} saniye'].join(' ');
}

/// Oyunların ortak çerçevesi: süre, duraklama, hata sayısı, kayıt ve sonuç.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({
    super.key,
    required this.title,
    this.stop,
    this.reward,
    this.mascot,
    this.game,
    this.color,
    required this.builder,
  });
  final String title;
  final String? stop;

  /// Kayıttan sonra sonuç ekranında gösterilecek ödül metni.
  final String? Function()? reward;

  /// Sonuç ekranında sevinen karakter.
  final Widget? mascot;

  /// Aşaması olan dikkat oyunu; harita duraklarında null.
  final AttentionGame? game;

  /// Ekran zemininin üstüne karışan renk.
  final Color? color;
  final Widget Function(ActivityControl) builder;

  @override
  State<ActivityScreen> createState() => ActivityControl();
}

class ActivityControl extends State<ActivityScreen> {
  late ActiveTimer _timer;
  int _round = 0, _errors = 0, _streak = 0, _best = 0;
  double _progress = 0;
  bool _touched = false, _done = false, _saving = false, _saved = false, _unlocked = false;

  /// Oyun başlarkenki aşama; oyun sürerken değişmez.
  late int stage = _stageNow;
  int get _stageNow => widget.game == null ? 1 : store.stageOf(widget.game!);

  bool get running => _timer.running;

  @override
  void initState() {
    super.initState();
    _timer = ActiveTimer(() => setState(() {}));
  }

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  /// Her cevapta çağrılır; [finished] son doğru cevapta true olur.
  /// [sound] doğru cevabın sesidir.
  void answer({
    required bool correct,
    bool finished = false,
    required double progress,
    String sound = 'dogru',
  }) {
    playSound(finished ? 'bitti' : (correct ? sound : 'yanlis'));
    (correct ? HapticFeedback.selectionClick() : HapticFeedback.mediumImpact()).ignore();
    setState(() {
      _touched = true;
      if (!correct) _errors++;
      _streak = correct ? _streak + 1 : 0;
      _best = max(_best, _streak);
      _progress = finished ? 1 : progress;
      _done = finished;
    });
    if (finished) {
      _timer.pause();
      _save();
    }
  }

  GameResult get _result => GameResult(
    stop: widget.stop,
    stage: widget.game == null ? null : stage,
    errors: _errors,
    activeMs: _timer.ms,
    at: DateTime.now(),
  );

  Future<void> _save() async {
    final before = _stageNow;
    setState(() => _saving = true);
    try {
      await store.addGame(_result);
      _saved = true;
      _unlocked = _stageNow > before;
    } catch (_) {
      if (mounted) showSaveError(context);
    }
    if (mounted) setState(() => _saving = false);
  }

  void _restart(int next) {
    _timer.dispose();
    setState(() {
      _timer = ActiveTimer(() => setState(() {}));
      _round++;
      _errors = _streak = _best = 0;
      _progress = 0;
      stage = next;
      _touched = _done = _saved = _unlocked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final paused = !_timer.running && !_done;
    final base = Theme.of(context);
    final theme = widget.color == null
        ? base
        : base.copyWith(
            colorScheme: base.colorScheme.copyWith(
              primaryContainer: Color.alphaBlend(
                widget.color!.withValues(alpha: 0.35),
                base.colorScheme.surface,
              ),
            ),
          );
    return Theme(
      data: theme,
      child: Builder(builder: (context) => _screen(context, paused)),
    );
  }

  Widget _screen(BuildContext context, bool paused) {
    final c = Theme.of(context).colorScheme;
    return LeaveGuard(
      active: _touched && !_saved,
      timer: _timer,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text(widget.title),
          backgroundColor: Colors.transparent,
          // Saydam çubukta durum simgelerinin rengi kendiliğinden bulunamaz.
          systemOverlayStyle: c.brightness == Brightness.light
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light,
          scrolledUnderElevation: 0,
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [c.primaryContainer, c.surface],
            ),
          ),
          child: Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    if (!_done) _status(context),
                    // Listenin dışında durur; yoksa oyunun yeri kayar ve tahta sıfırlanır.
                    if (paused)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: FilledButton(
                          onPressed: _timer.resume,
                          child: const Text('Devam et'),
                        ),
                      ),
                    Expanded(
                      key: const ValueKey('oyun'),
                      child: ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          if (_done)
                            ..._ending(context)
                          else
                            Visibility(
                              visible: !paused,
                              maintainState: true,
                              child: Shake(
                                trigger: _errors,
                                child: KeyedSubtree(
                                  key: ValueKey(_round),
                                  child: widget.builder(this),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_done) const Positioned.fill(child: Confetti()),
            ],
          ),
        ),
      ),
    );
  }

  /// İlerleme, aşama, doğru serisi ve hata sayısı.
  Widget _status(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    Widget chip(IconData icon, String text, {Color? back, Color? front}) => DecoratedBox(
      decoration: BoxDecoration(color: back ?? c.surface, borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: front ?? c.primary),
            const SizedBox(width: 6),
            Text(text, style: Theme.of(context).textTheme.labelLarge!.copyWith(color: front)),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: _progress),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 14,
                backgroundColor: c.surface,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (widget.game != null) chip(Icons.trending_up, 'Aşama $stage'),
              Semantics(liveRegion: true, child: chip(Icons.close, 'Hata: $_errors')),
              if (_streak >= 3)
                PopIn(
                  key: ValueKey(_streak),
                  child: chip(Icons.bolt, 'Seri: $_streak', back: sun, front: petrol),
                ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _ending(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final reward = _saved ? widget.reward?.call() : null;
    return [
      const SizedBox(height: 32),
      if (widget.mascot != null) Center(child: widget.mascot),
      Center(child: StarRow(_result.stars, size: 64, pop: true)),
      const SizedBox(height: 16),
      Text('Tamamladın!', textAlign: TextAlign.center, style: t.headlineMedium),
      const SizedBox(height: 8),
      Text(
        _errors == 0 ? 'Hiç hata yapmadın.' : '$_errors hata yaptın.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 8),
      // Yalnızca bilgi verir; yıldızı ve aşamayı etkilemez.
      Text('Süren: ${durationText(_timer.ms)}', textAlign: TextAlign.center, style: t.titleMedium),
      if (_best >= 3) Text('En uzun doğru serin: $_best', textAlign: TextAlign.center),
      if (_unlocked) ...[
        const SizedBox(height: 24),
        PopIn(
          child: Text(
            'Aşama $_stageNow açıldı!',
            textAlign: TextAlign.center,
            style: t.titleLarge!.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
      if (reward != null) ...[
        const SizedBox(height: 24),
        Text(reward, textAlign: TextAlign.center, style: t.titleLarge),
      ],
      const SizedBox(height: 32),
      if (_saved) ...[
        if (widget.game != null && stage < AttentionGame.maxStage) ...[
          FilledButton(
            onPressed: () => _restart(stage + 1),
            child: Text('Sonraki aşama: ${stage + 1}'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(64, 52)),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ] else
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Tamam')),
        const SizedBox(height: 8),
        TextButton(onPressed: () => _restart(stage), child: const Text('Tekrar oyna')),
      ] else
        FilledButton(onPressed: _saving ? null : _save, child: const Text('Sonucu kaydet')),
    ];
  }
}
