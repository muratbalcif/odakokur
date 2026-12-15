import 'package:audioplayers/audioplayers.dart';

import 'store.dart';

final soundNames = ['dogru', 'yanlis', 'bitti', for (var i = 0; i < 9; i++) 'kutu$i'];

final _pools = <String, Future<AudioPool>>{};

Future<AudioPool> _pool(String name) =>
    _pools[name] ??= AudioPool.createFromAsset(path: 'sounds/$name.wav', maxPlayers: 2);

/// İlk ses gecikmesin diye açılışta çağrılır.
Future<void> loadSounds() async {
  try {
    // Kullanıcının müziğini kesmez; iPhone sessizdeyken çalmaz.
    await AudioPlayer.global.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.none,
        ),
        iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
      ),
    );
    for (final name in soundNames) {
      await _pool(name);
    }
  } catch (_) {
    // Ses çalışmasa da oyun oynanır.
  }
}

/// Testlerde değiştirilebilir.
void Function(String name) soundPlayer = _play;

void playSound(String name) {
  if (store.sound) soundPlayer(name);
}

Future<void> _play(String name) async {
  try {
    await (await _pool(name)).start();
  } catch (_) {
    _pools.remove(name)?.ignore(); // Sonraki seferde yeniden yüklenir.
  }
}
