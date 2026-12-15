import 'package:flutter/widgets.dart';

/// Yalnızca uygulama öndeyken ilerleyen süre. Arka plana geçince durur;
/// kullanıcı kendisi devam ettirir.
class ActiveTimer {
  ActiveTimer(this.onChange) {
    _watch.start();
    _listener = AppLifecycleListener(
      onStateChange: (s) {
        if (s != AppLifecycleState.resumed) pause();
      },
    );
  }

  final VoidCallback onChange;
  final _watch = Stopwatch();
  late final AppLifecycleListener _listener;

  bool get running => _watch.isRunning;
  int get ms => _watch.elapsedMilliseconds;

  void pause() {
    if (!running) return;
    _watch.stop();
    onChange();
  }

  void resume() {
    _watch.start();
    onChange();
  }

  void dispose() {
    _watch.stop();
    _listener.dispose();
  }
}
