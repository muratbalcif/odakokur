import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'texts.dart';

const ageBands = ['6–8', '9–12', '13–17', '18+'];

enum StopKind { oku, kelime, sira, harf }

/// Günlük antrenmanın adımları.
enum TrainStep { isinma, hiz, okuma }

/// Hız çalışmaları.
enum Drill {
  tempo,
  grup;

  String get stop => 'calisma/$name';
}

/// Dikkat oyunları; ad, serbest oyunun kayıttaki adıdır.
enum AttentionGame {
  sayi,
  harf,
  renk,
  farkli,
  hafiza;

  static const maxStage = 5;
}

/// Okuma denemesi. Skorlar ham ölçümlerden türetilir.
class Attempt {
  const Attempt({
    required this.textId,
    required this.level,
    required this.words,
    required this.activeMs,
    required this.correct,
    required this.total,
    required this.repeat,
    required this.at,
  });

  final String textId;
  final int level, words, activeMs, correct, total;

  /// Aynı metnin tekrarı gelişim grafiğine girmez.
  final bool repeat;
  final DateTime at;

  /// Dakikadaki kelime; süre gerçekçi bir okumaya uymuyorsa null.
  int? get wpm {
    if (activeMs <= 0) return null;
    final v = words * 60000 / activeMs;
    // shortcut: sabit sınırlar, pilot verisiyle kalibre edilmeli.
    return v < 10 || v > 700 ? null : v.round();
  }

  int get comprehension => (correct * 100 / total).round();

  /// Yıldız hıza değil anlamaya verilir.
  int get stars => comprehension == 100 ? 3 : (comprehension >= 50 ? 2 : 1);

  Map<String, dynamic> toJson() => {
    'textId': textId,
    'level': level,
    'words': words,
    'activeMs': activeMs,
    'correct': correct,
    'total': total,
    'repeat': repeat,
    'at': at.toIso8601String(),
  };

  factory Attempt.fromJson(Map<String, dynamic> j) => Attempt(
    textId: j['textId'],
    level: j['level'],
    words: j['words'],
    activeMs: j['activeMs'],
    correct: j['correct'],
    total: j['total'],
    repeat: j['repeat'],
    at: DateTime.parse(j['at']),
  );
}

class GameResult {
  const GameResult({
    this.stop,
    this.stage,
    required this.errors,
    required this.activeMs,
    required this.at,
  });

  /// Dünyadaki durak ("orman-v1/kelime"); serbest oyunda null.
  final String? stop;

  /// Oynanan aşama; aşamasız oyunlarda ve eski kayıtlarda null.
  final int? stage;
  final int errors, activeMs;
  final DateTime at;

  int get stars => errors == 0 ? 3 : (errors <= 2 ? 2 : 1);

  /// Haritadaki harf durağı ve ilk sürümün adsız oyunu da harf oyunudur.
  AttentionGame? get attention => stop == null || stop!.endsWith('/${StopKind.harf.name}')
      ? AttentionGame.harf
      : AttentionGame.values.where((g) => g.name == stop).firstOrNull;
  bool get isDrill => Drill.values.any((d) => d.stop == stop);

  Map<String, dynamic> toJson() => {
    'stop': stop,
    'stage': stage,
    'errors': errors,
    'activeMs': activeMs,
    'at': at.toIso8601String(),
  };

  factory GameResult.fromJson(Map<String, dynamic> j) => GameResult(
    stop: j['stop'],
    stage: j['stage'],
    errors: j['errors'],
    activeMs: j['activeMs'],
    at: DateTime.parse(j['at']),
  );
}

late Store store;

class Store extends ChangeNotifier {
  Store._(this._prefs);

  static const _key = 'state-v1';
  final SharedPreferences _prefs;

  int? ageBand;
  int goalMinutes = 10;
  double fontSize = 20;
  ThemeMode themeMode = ThemeMode.system;
  bool sound = true;
  List<Attempt> attempts = [];
  List<GameResult> games = [];

  static Future<Store> load() async {
    final s = Store._(await SharedPreferences.getInstance());
    final raw = s._prefs.getString(_key);
    if (raw != null) {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      s.ageBand = j['ageBand'];
      s.goalMinutes = j['goalMinutes'];
      s.fontSize = (j['fontSize'] as num).toDouble();
      s.themeMode = ThemeMode.values.byName(j['themeMode']);
      s.sound = j['sound'] ?? true; // Eski kayıtlarda yok.
      s.attempts = [for (final a in j['attempts']) Attempt.fromJson(a)];
      s.games = [for (final g in j['games']) GameResult.fromJson(g)];
    }
    return s;
  }

  /// 6–8 → 1, 9–12 → 2, 13 ve üstü → 3.
  int get level => ((ageBand ?? 1) + 1).clamp(1, 3);

  /// 6–8 yaşta hız hiçbir yerde gösterilmez.
  bool get showSpeed => ageBand != 0;

  int get todayMs {
    return attempts.where((a) => _today(a.at)).fold(0, (s, a) => s + a.activeMs) +
        games.where((g) => _today(g.at)).fold(0, (s, g) => s + g.activeMs);
  }

  bool _today(DateTime d) => DateUtils.isSameDay(d, DateTime.now());

  Iterable<Attempt> get _own => attempts.where((a) => a.level == level);

  static const minPace = 60, maxPace = 350;

  /// Hız çalışmasının temposu: son üç ölçümün ortalaması, son anlama sonucuna
  /// göre artar ya da azalır. Ölçüm yoksa ve 6–8 yaşta null.
  int? get pace {
    if (!showSpeed) return null;
    final reads = _own.where((a) => !a.repeat && a.wpm != null).toList();
    if (reads.isEmpty) return null;
    final recent = reads.skip(reads.length - 3 < 0 ? 0 : reads.length - 3);
    final mean = recent.fold(0, (s, a) => s + a.wpm!) / recent.length;
    final c = reads.last.comprehension;
    // shortcut: katsayılar tahmini, pilot verisiyle kalibre edilmeli.
    return (mean * (c >= 75 ? 1.1 : (c <= 50 ? 0.9 : 1))).round().clamp(minPace, maxPace);
  }

  /// İlk gün önce ölçüm yapılır; hız çalışması o ölçüme ve okunmuş metne dayanır.
  bool get firstDay => _own.every((a) => _today(a.at));

  List<TrainStep> get steps =>
      firstDay ? const [TrainStep.isinma, TrainStep.okuma, TrainStep.hiz] : TrainStep.values;

  /// Adımlar bugünkü kayıtlardan anlaşılır; yarım kalan antrenman kaldığı yerden sürer.
  bool stepDone(TrainStep s) => switch (s) {
    TrainStep.isinma => games.any((g) => _today(g.at) && g.attention != null),
    TrainStep.hiz => games.any((g) => _today(g.at) && g.isDrill),
    TrainStep.okuma => _own.any((a) => _today(a.at)),
  };

  TrainStep? get nextStep => steps.where((s) => !stepDone(s)).firstOrNull;

  /// Isınmada en uzun süredir oynanmayan oyun gelir.
  AttentionGame get nextGame {
    int last(AttentionGame g) => games.lastIndexWhere((r) => r.attention == g);
    return AttentionGame.values.reduce((a, b) => last(b) < last(a) ? b : a);
  }

  /// Tamamlanan aşama bir sonrakini açar; eski bir aşamayı tekrarlamak ilerletmez.
  int stageOf(AttentionGame game) => games
      .where((g) => g.attention == game)
      .fold(1, (s, g) => max(s, (g.stage ?? s) + 1).clamp(1, AttentionGame.maxStage));

  /// Hız çalışmasında iki yöntem dönüşümlü gelir.
  Drill get nextDrill =>
      games.where((g) => g.isDrill).lastOrNull?.stop == Drill.tempo.stop ? Drill.grup : Drill.tempo;

  /// Hız çalışması en son okunan metinle yapılır.
  ReadingText? get drillText {
    final id = _own.lastOrNull?.textId;
    return texts.where((t) => t.id == id).firstOrNull;
  }

  /// Sıradaki yeni metin; hepsi okunduysa en eski okunan.
  ReadingText get trainingText {
    final own = _levelTexts;
    int last(ReadingText t) => attempts.lastIndexWhere((a) => a.textId == t.id);
    return own.reduce((a, b) => last(b) < last(a) ? b : a);
  }

  bool hasRead(String textId) => attempts.any((a) => a.textId == textId);

  List<ReadingText> get _levelTexts => texts.where((t) => t.level == level).toList();

  /// Haritadaki altı bölgenin metinleri.
  List<ReadingText> get worldTexts => _levelTexts.take(6).toList();

  /// Duraktaki en iyi yıldız; 0 ise durak tamamlanmadı.
  int starsOf(String textId, StopKind kind) => [
    0,
    if (kind == StopKind.oku)
      for (final a in attempts)
        if (a.textId == textId) a.stars,
    for (final g in games)
      if (g.stop == '$textId/${kind.name}') g.stars,
  ].reduce((a, b) => a > b ? a : b);

  bool regionDone(String textId) => StopKind.values.every((k) => starsOf(textId, k) > 0);

  /// Bölge bir öncekini bitirince ya da metni antrenmanda okununca açılır.
  bool isOpen(String textId, StopKind kind) {
    if (hasRead(textId)) return true;
    final i = worldTexts.indexWhere((t) => t.id == textId);
    return kind == StopKind.oku && (i <= 0 || regionDone(worldTexts[i - 1].id));
  }

  (ReadingText, StopKind)? get nextStop {
    for (final t in worldTexts) {
      for (final k in StopKind.values) {
        if (starsOf(t.id, k) == 0) return (t, k);
      }
    }
    return null;
  }

  Future<void> addAttempt(Attempt a) => _add(attempts, a);
  Future<void> addGame(GameResult g) => _add(games, g);

  Future<void> _add<T>(List<T> list, T item) async {
    list.add(item);
    try {
      await save();
    } catch (_) {
      list.remove(item); // Yeniden denemede çift kayıt olmasın.
      rethrow;
    }
  }

  Future<void> save() async {
    final ok = await _prefs.setString(
      _key,
      jsonEncode({
        'ageBand': ageBand,
        'goalMinutes': goalMinutes,
        'fontSize': fontSize,
        'themeMode': themeMode.name,
        'sound': sound,
        'attempts': attempts,
        'games': games,
      }),
    );
    if (!ok) throw StateError('Kayıt yazılamadı');
    notifyListeners();
  }

  Future<void> clear() async {
    if (!await _prefs.remove(_key)) throw StateError('Kayıt silinemedi');
    ageBand = null;
    goalMinutes = 10;
    fontSize = 20;
    themeMode = ThemeMode.system;
    sound = true;
    attempts = [];
    games = [];
    notifyListeners();
  }
}
