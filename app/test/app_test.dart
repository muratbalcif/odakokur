import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odakokur/active_timer.dart';
import 'package:odakokur/activity.dart';
import 'package:odakokur/focus_games.dart';
import 'package:odakokur/friends.dart';
import 'package:odakokur/game.dart';
import 'package:odakokur/games_tab.dart';
import 'package:odakokur/main.dart';
import 'package:odakokur/reading.dart';
import 'package:odakokur/scenes.dart';
import 'package:odakokur/sounds.dart';
import 'package:odakokur/store.dart';
import 'package:odakokur/texts.dart';
import 'package:odakokur/training.dart';
import 'package:odakokur/world.dart';
import 'package:shared_preferences/shared_preferences.dart';

Attempt attempt({int words = 150, int ms = 60000}) => Attempt(
  textId: 'orman-v1',
  level: 2,
  words: words,
  activeMs: ms,
  correct: 3,
  total: 4,
  repeat: false,
  at: DateTime.now(),
);

void main() {
  final played = <String>[];
  setUp(() async {
    played.clear();
    soundPlayer = played.add;
    SharedPreferences.setMockInitialValues({});
    store = await Store.load();
  });

  test('hız, anlama ve kelime sayısı', () {
    expect(attempt().wpm, 150);
    expect(attempt(ms: 90000).wpm, 100);
    expect(attempt().comprehension, 75);
    expect(attempt(ms: 0).wpm, isNull);
    expect(attempt(ms: 1000).wpm, isNull);
    expect(countWords('Şu ağaç – 3 "çınar" mı?\n\nEvet.'), 6);
  });

  test('metinler tutarlı', () {
    expect(texts.map((t) => t.id).toSet().length, texts.length);
    for (final t in texts) {
      for (final q in t.questions) {
        expect(q.answer, inInclusiveRange(0, q.options.length - 1));
        expect(q.options.toSet().length, q.options.length);
      }
    }
    // Metni okumadan en uzun seçeneği ya da hep aynı sırayı seçmek işe yaramamalı.
    for (var level = 1; level <= 3; level++) {
      final own = [
        for (final t in texts)
          if (t.level == level) ...t.questions,
      ];
      final longest = own.where((q) {
        final answer = q.options[q.answer].length;
        return q.options.every((o) => o == q.options[q.answer] || o.length < answer);
      });
      expect(longest.length / own.length, lessThan(0.45), reason: 'seviye $level');
      for (var i = 0; i < 3; i++) {
        expect(own.where((q) => q.answer == i).length / own.length, lessThan(0.45));
      }
    }
    for (var band = 0; band < ageBands.length; band++) {
      store.ageBand = band;
      // Her bölgeye bir metin düşer.
      expect(store.worldTexts.length, regions.length);
      for (final t in store.worldTexts) {
        expect(t.words.values.toSet().length, 4);
        expect(t.order.toSet().length, 4);
      }
    }
  });

  test('kayıt yeniden açılınca korunur, silinince kalkar', () async {
    store.ageBand = 1;
    await store.addAttempt(attempt());
    await store.addGame(
      GameResult(stop: 'orman-v1/kelime', errors: 2, activeMs: 5000, at: DateTime.now()),
    );
    final again = await Store.load();
    expect(again.ageBand, 1);
    expect(again.attempts.single.wpm, 150);
    expect(again.games.single.errors, 2);
    expect(again.starsOf('orman-v1', StopKind.kelime), 2);
    expect(again.todayMs, 65000);
    await again.clear();
    expect((await Store.load()).attempts, isEmpty);
  });

  test('kelime grupları metni eksiksiz böler', () {
    for (final t in texts) {
      final groups = [for (final s in groupSpans(t.body)) t.body.substring(s.start, s.end)];
      expect(groups.join(' '), t.body.split(RegExp(r'\s+')).join(' '));
      for (final g in groups) {
        expect(g.split(' ').length, lessThanOrEqualTo(3));
        expect(g, isNot(contains('\n')));
      }
    }
    expect(groupSpans('Can dün eve geldi. Uyudu.').length, 3);
  });

  Attempt read(String id, {int wpm = 200, int correct = 4, int daysAgo = 0, bool repeat = false}) =>
      Attempt(
        textId: id,
        level: 2,
        words: wpm,
        activeMs: 60000,
        correct: correct,
        total: 4,
        repeat: repeat,
        at: DateTime.now().subtract(Duration(days: daysAgo)),
      );

  test('tempo anlamaya göre değişir, tekrarlar ölçüm sayılmaz', () {
    store.ageBand = 1;
    expect(store.pace, isNull);
    store.attempts = [read('orman-v1')];
    expect(store.pace, 220);
    store.attempts = [read('orman-v1', correct: 2)];
    expect(store.pace, 180);
    store.attempts = [read('orman-v1'), read('orman-v1', wpm: 600, repeat: true)];
    expect(store.pace, 220);
    store.attempts = [
      read('orman-v1', wpm: 100),
      for (final id in ['harita-v1', 'yildiz-v1', 'ruzgar-v1']) read(id),
    ];
    expect(store.pace, 220);
    store.ageBand = 0;
    expect(store.pace, isNull);
  });

  test('antrenman adımları bugünkü kayıtlardan bulunur', () {
    store.ageBand = 1;
    expect(store.steps, [TrainStep.isinma, TrainStep.okuma, TrainStep.hiz]);
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    store.attempts = [read('orman-v1', daysAgo: 1)];
    store.games = [
      GameResult(stop: AttentionGame.sayi.name, errors: 0, activeMs: 1, at: yesterday),
      GameResult(stop: Drill.tempo.stop, errors: 0, activeMs: 1, at: yesterday),
    ];
    expect(store.steps, TrainStep.values);
    expect(store.nextStep, TrainStep.isinma);
    expect(store.nextGame, AttentionGame.harf);
    expect(store.nextDrill, Drill.grup);
    expect(store.drillText!.id, 'orman-v1');
    expect(store.trainingText, store.worldTexts[1]);
    // Antrenmanda önden okunan metin haritada kilitli kalmaz.
    store.attempts.add(read(store.worldTexts[1].id));
    expect(store.isOpen(store.worldTexts[1].id, StopKind.harf), isTrue);
    expect(store.nextStop, (store.worldTexts[0], StopKind.kelime));
    // Harita metinleri bitince antrenman yeni metinlerle sürer.
    store.attempts = [for (final t in store.worldTexts) read(t.id, daysAgo: 1)];
    expect(store.trainingText.id, 'ari-v1');
    // Hepsi okununca en eski okunan gelir.
    store.attempts = [
      for (final t in texts)
        if (t.level == 2) read(t.id, daysAgo: 1),
    ];
    expect(store.trainingText, store.worldTexts.first);
  });

  for (final drill in Drill.values) {
    testWidgets('${drill.name} çalışması tempoda ilerler, duraklar ve kaydeder', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 480);
      addTearDown(tester.view.reset);
      store.ageBand = 1;
      final text = store.worldTexts.first;
      await tester.pumpWidget(
        MaterialApp(
          home: DrillScreen(text: text, drill: drill, pace: 200),
        ),
      );
      await tester.tap(find.text('Çalışmaya başla'));
      await tester.pump();
      final total = Duration(milliseconds: text.wordCount * 60000 ~/ 200);
      double progress() =>
          tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value!;
      Future<void> run(Duration d) async {
        for (var ms = 0; ms < d.inMilliseconds; ms += 50) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      await run(total * 0.5);
      expect(progress(), closeTo(0.5, 0.08));
      if (drill == Drill.tempo) {
        final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
        expect(scroll.position.pixels, greaterThan(50));
      }
      final before = progress();
      await tester.tap(find.byTooltip('Duraklat'));
      await tester.pump(const Duration(minutes: 1));
      await tester.tap(find.text('Devam et'));
      await tester.pump();
      expect(progress(), before);
      await run(total * 0.6);
      expect(find.text('Çalışma tamam!'), findsOneWidget);
      expect(store.games.single.stop, drill.stop);
      expect(store.attempts, isEmpty);
    });
  }

  test('aynı seed aynı tahtayı üretir, her tahtada 5 hedef var', () {
    for (var seed = 0; seed < 50; seed++) {
      final b = Board(Random(seed));
      expect(b.cells, Board(Random(seed)).cells);
      expect(b.cells.where((c) => c == b.target).length, 5);
    }
  });

  testWidgets('arka plana geçince süre durur ve kendiliğinden devam etmez', (tester) async {
    final timer = ActiveTimer(() {});
    addTearDown(timer.dispose);
    expect(timer.running, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(timer.running, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(timer.running, isFalse);
    timer.resume();
    expect(timer.running, isTrue);
  });

  // Haritadaki sürekli animasyonlar pumpAndSettle'ı bitirmez.
  void stillWorld(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  }

  testWidgets('dünya canlanır, hareket azaltma açıkken durur', (tester) async {
    store.ageBand = 1;
    await tester.pumpWidget(const OdakOkurApp());
    await tester.pump(const Duration(seconds: 4));
    expect(find.byType(FriendView), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);
    stillWorld(tester);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('her bölgenin sahnesi ve karakteri gündüz ve gece çizilir', (tester) async {
    expect(regions.map((r) => r.scene).toSet().length, regions.length);
    expect(regions.map((r) => r.draw).toSet().length, regions.length);
    for (final brightness in Brightness.values) {
      for (final r in regions) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness),
            home: Stack(
              children: [
                Positioned.fill(child: SceneView(r.scene)),
                FriendView(r.draw),
                FriendView(r.draw, happy: true),
              ],
            ),
          ),
        );
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(seconds: 5));
        }
        expect(tester.takeException(), isNull);
      }
    }
  });

  Future<void> tapText(WidgetTester tester, String s) async {
    if (find.text(s).evaluate().isEmpty) {
      // Uzun listede ekran altındaki öğeler henüz kurulmamış olabilir.
      await tester.scrollUntilVisible(find.text(s), 200, scrollable: find.byType(Scrollable).first);
    }
    await tester.ensureVisible(find.text(s).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(s).last);
    await tester.pumpAndSettle();
  }

  for (final (band, speed) in const [('9–12', true), ('6–8', false)]) {
    testWidgets('kayıttan sonuca tam akış ($band)', (tester) async {
      stillWorld(tester);
      await tester.pumpWidget(const OdakOkurApp());
      await tapText(tester, band);
      await tapText(tester, 'Başla');
      final text = store.worldTexts.first;
      await tapText(tester, 'Antrenmana başla');
      for (var n = 1; n <= pow(store.level + 2, 2); n++) {
        final cell = find.byKey(ValueKey('sayi-$n'));
        await tester.ensureVisible(cell);
        await tester.tap(cell);
        await tester.pumpAndSettle();
      }
      await tapText(tester, 'Tamam');
      await tapText(tester, 'Devam et: ${speed ? 'Başlangıç ölçümü' : 'Metin ve sorular'}');
      await tapText(tester, 'Okumaya başla');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -60));
      await tester.pumpAndSettle();
      final place = tester.getTopLeft(find.text(text.body));
      await tester.tap(find.byTooltip('Duraklat'));
      await tester.pumpAndSettle();
      expect(find.text(text.body), findsNothing);
      await tapText(tester, 'Devam et');
      expect(tester.getTopLeft(find.text(text.body)), place);
      await tapText(tester, 'Bitirdim, sorulara geç');
      for (final (i, q) in text.questions.indexed) {
        await tapText(tester, q.options[q.answer]);
        await tapText(tester, i == text.questions.length - 1 ? 'Bitir' : 'Sonraki soru');
      }
      expect(find.text('%100'), findsOneWidget);
      expect(find.text('Okuma hızı'), speed ? findsOneWidget : findsNothing);
      expect(store.attempts.length, 1);
      expect(store.starsOf(text.id, StopKind.oku), 3);
      expect(store.nextStop, (text, StopKind.kelime));

      await tapText(tester, 'Tamam');
      // Testte saat işlemediği için hız ölçülemez; çalışma kendi hızında yapılır.
      await tapText(tester, 'Devam et: ${speed ? 'Hız çalışması' : 'Akıcı okuma'}');
      expect(find.textContaining('kelime/dk'), findsNothing);
      await tapText(tester, 'Çalışmaya başla');
      final groups = groupSpans(text.body).length;
      for (var i = 1; i < groups; i++) {
        await tapText(tester, 'Sonraki');
      }
      await tapText(tester, 'Bitir');
      await tapText(tester, 'Tamam');
      expect(find.text('Bugünkü antrenman tamam!'), findsOneWidget);
      expect(store.attempts.length, 1);
    });
  }

  testWidgets('çıkış sorusunda süre durur, düğme gezinme çubuğunun üstünde kalır', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 600);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    final text = texts.first;
    await tester.pumpWidget(MaterialApp(home: ReadingScreen(text: text)));
    await tapText(tester, 'Okumaya başla');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Çalışmadan çıkılsın mı?'), findsOneWidget);
    expect(find.text('Duraklatıldı'), findsOneWidget);
    await tapText(tester, 'Devam et');
    expect(find.text(text.body), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await tester.pumpAndSettle();
    final button = tester.getRect(find.widgetWithText(FilledButton, 'Bitirdim, sorulara geç'));
    expect(button.bottom, lessThanOrEqualTo(600 - 48));
    final area = tester.getRect(find.byType(SingleChildScrollView));
    expect(area.bottom, 600 - 48);
  });

  testWidgets('oyun biter, hata sayılır ve bir kez kaydedilir', (tester) async {
    final board = Board(Random(7));
    await tester.pumpWidget(
      MaterialApp(
        home: ActivityScreen(
          title: 'Oyun',
          builder: (c) => LetterGame(c, random: Random(7)),
        ),
      ),
    );
    await tester.tap(
      find.byKey(ValueKey('cell-${board.cells.indexWhere((c) => c != board.target)}')),
    );
    await tester.pump();
    for (var i = 0; i < 25; i++) {
      if (board.cells[i] != board.target) continue;
      await tester.ensureVisible(find.byKey(ValueKey('cell-$i')));
      await tester.tap(find.byKey(ValueKey('cell-$i')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(store.games.single.errors, 1);
    expect(played, ['yanlis', for (var i = 0; i < 4; i++) 'dogru', 'bitti']);
    await tester.scrollUntilVisible(
      find.text('Tekrar oyna'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Tekrar oyna'));
    await tester.pumpAndSettle();
    expect(find.text('Tekrar oyna'), findsNothing);
    expect(store.games.length, 1);
  });

  test('renkler okunur kontrastta', () {
    double contrast(Color a, Color b) {
      final (x, y) = (a.computeLuminance(), b.computeLuminance());
      return (max(x, y) + 0.05) / (min(x, y) + 0.05);
    }

    for (final b in Brightness.values) {
      final c = appTheme(b).colorScheme;
      for (final (back, front) in [
        (c.surface, c.onSurface),
        (c.surface, c.primary),
        (c.surfaceContainerLow, c.onSurface),
        (c.surface, c.onSurfaceVariant),
        (c.primary, c.onPrimary),
        (c.primaryContainer, c.onSurface),
        (c.secondaryContainer, c.onSecondaryContainer),
        (c.tertiary, c.onTertiary),
      ]) {
        expect(contrast(back, front), greaterThanOrEqualTo(4.5), reason: '$b $back $front');
      }
    }
    for (final g in games.values) {
      for (final back in g.colors) {
        expect(contrast(back, g.front), greaterThanOrEqualTo(4.5), reason: g.title);
      }
    }
  });

  test('süre okunur yazılır', () {
    expect(durationText(200), '1 saniye');
    expect(durationText(42400), '42 saniye');
    expect(durationText(59700), '1 dakika');
    expect(durationText(65000), '1 dakika 5 saniye');
  });

  testWidgets('oyun bitince süre görünür ve sonraki aşamaya geçilir', (tester) async {
    stillWorld(tester);
    store.ageBand = 1;
    await store.save();
    await tester.pumpWidget(const OdakOkurApp());
    await tapText(tester, 'Oyunlar');
    await tapText(tester, 'Sayı tablosu');
    Future<void> play() async {
      final count = find.byType(GameCell).evaluate().length;
      for (var n = 1; n <= count; n++) {
        await tester.ensureVisible(find.byKey(ValueKey('sayi-$n')));
        await tester.tap(find.byKey(ValueKey('sayi-$n')));
        await tester.pumpAndSettle();
      }
    }

    await play();
    expect(find.textContaining('Süren:'), findsOneWidget);
    await tapText(tester, 'Sonraki aşama: 2');
    expect(find.text('Aşama 2'), findsOneWidget);
    expect(find.text('Hata: 0'), findsOneWidget);
    await play();
    expect([for (final g in store.games) g.stage], [1, 2]);
    expect(store.stageOf(AttentionGame.sayi), 3);
    // Tekrar, aynı aşamayı açar ve ilerletmez.
    await tapText(tester, 'Tekrar oyna');
    expect(find.text('Aşama 2'), findsOneWidget);
    await play();
    expect(find.text('Aşama 3 açıldı!'), findsNothing);
    expect((await Store.load()).stageOf(AttentionGame.sayi), 3);
  });

  test('tamamlanan aşama sonrakini açar; oyunlar dönüşümlü gelir', () {
    GameResult result(AttentionGame g, int? stage) =>
        GameResult(stop: g.name, stage: stage, errors: 5, activeMs: 1, at: DateTime.now());
    store.games = [
      for (final s in [null, 2, 1, 1]) result(AttentionGame.renk, s),
    ];
    expect(store.stageOf(AttentionGame.renk), 3);
    expect(store.stageOf(AttentionGame.harf), 1);
    store.games = [for (var i = 1; i <= 5; i++) result(AttentionGame.renk, i)];
    expect(store.stageOf(AttentionGame.renk), AttentionGame.maxStage);
    store.games = [];
    final seen = <AttentionGame>[];
    for (var i = 0; i < 10; i++) {
      seen.add(store.nextGame);
      store.games.add(result(store.nextGame, 1));
    }
    expect(seen, [...AttentionGame.values, ...AttentionGame.values]);
  });

  for (final stage in [1, AttentionGame.maxStage]) {
    Future<void> open(WidgetTester tester, Widget Function(ActivityControl) builder) async {
      stillWorld(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: ActivityScreen(title: 'Oyun', stop: 'renk', builder: builder),
        ),
      );
    }

    Future<void> tapKey(WidgetTester tester, String key) async {
      final cell = find.byKey(ValueKey(key));
      await tester.ensureVisible(cell);
      await tester.tap(cell);
      await tester.pump();
    }

    testWidgets('renk tuzağı doğru kuralla biter (aşama $stage)', (tester) async {
      await open(tester, (c) => ColorGame(c, stage: stage, random: Random(5)));
      final rounds = colorRounds(Random(5), stage);
      expect(rounds.every((q) => q.word != q.ink), isTrue);
      await tapKey(tester, 'renk-${rounds.first.askInk ? rounds.first.word : rounds.first.ink}');
      for (final q in rounds) {
        await tapKey(tester, 'renk-${q.askInk ? q.ink : q.word}');
      }
      await tester.pumpAndSettle();
      expect(store.games.single.errors, 1);
    });

    testWidgets('farklı olanı bul biter (aşama $stage)', (tester) async {
      await open(tester, (c) => OddGame(c, stage: stage, random: Random(5)));
      for (final q in oddRounds(Random(5), stage)) {
        await tapKey(tester, 'fark-${q.odd}');
      }
      await tester.pumpAndSettle();
      expect(store.games.single.errors, 0);
    });

    testWidgets('ışık sırası gösterilir, yanlışta ve duraklamada yinelenir (aşama $stage)', (
      tester,
    ) async {
      await open(tester, (c) => MemoryGame(c, stage: stage, random: Random(5)));
      final r = Random(5);
      Future<void> watch(List<int> sequence) async {
        await tester.pump(const Duration(milliseconds: 850));
        for (final n in sequence) {
          expect(tester.widget<GameCell>(find.byKey(ValueKey('kutu-$n'))).lit, isTrue);
          await tester.pump(const Duration(milliseconds: 600));
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(find.text('Şimdi aynı sırayla dokun'), findsOneWidget);
      }

      for (var round = 0; round < memoryRounds; round++) {
        final sequence = memorySequence(r, memoryLength(stage, round));
        if (round == 1) {
          await tester.pump(const Duration(milliseconds: 900));
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
          await tester.pump(const Duration(seconds: 30));
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
          await tester.pump();
          await tester.tap(find.text('Devam et'));
          await tester.pump();
        }
        await watch(sequence);
        if (round == 0) {
          await tapKey(tester, 'kutu-${(sequence.first + 1) % 9}');
          await watch(sequence);
        }
        for (final n in sequence) {
          await tapKey(tester, 'kutu-$n');
        }
      }
      await tester.pumpAndSettle();
      expect(store.games.single.errors, 1);
    });
  }

  testWidgets('ses ayarı kapanınca ses çıkmaz ve ayar kalıcıdır', (tester) async {
    for (final name in soundNames) {
      expect(File('assets/sounds/$name.wav').existsSync(), isTrue, reason: name);
    }
    stillWorld(tester);
    store.ageBand = 1;
    await store.save();
    await tester.pumpWidget(const OdakOkurApp());
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Ses efektleri');
    playSound('dogru');
    expect(played, isEmpty);
    expect((await Store.load()).sound, isFalse);
    await tapText(tester, 'Ses efektleri');
    expect(played, ['dogru']);
  });

  testWidgets('duraklar sırayla açılır, bölge bitince sonraki bölge açılır', (tester) async {
    stillWorld(tester);
    store.ageBand = 1;
    await store.save();
    final [first, second, ...] = store.worldTexts;
    expect(store.isOpen(first.id, StopKind.kelime), isFalse);
    await store.addAttempt(attempt());
    for (final stop in [AttentionGame.sayi.name, Drill.tempo.stop]) {
      await store.addGame(GameResult(stop: stop, errors: 0, activeMs: 0, at: DateTime.now()));
    }
    expect(store.isOpen(first.id, StopKind.kelime), isTrue);
    expect(store.isOpen(second.id, StopKind.oku), isFalse);
    await tester.pumpWidget(const OdakOkurApp());

    await tapText(tester, 'Sıradaki: Kelime avı');
    for (var i = 0; i < 4; i++) {
      final word = first.words.keys.firstWhere((w) => find.text(w).evaluate().isNotEmpty);
      if (i == 0) {
        final wrong = first.words.values.firstWhere((m) => m != first.words[word]);
        await tapText(tester, wrong);
      }
      await tapText(tester, first.words[word]!);
    }
    expect(find.text('1 hata yaptın.'), findsOneWidget);
    await tapText(tester, 'Tamam');
    expect(store.starsOf(first.id, StopKind.kelime), 2);

    await tapText(tester, 'Sıradaki: Sıraya koy');
    for (final item in first.order) {
      await tapText(tester, item);
    }
    await tapText(tester, 'Tamam');
    expect(store.starsOf(first.id, StopKind.sira), 3);

    await store.addGame(
      GameResult(stop: '${first.id}/harf', errors: 9, activeMs: 1000, at: DateTime.now()),
    );
    expect(store.isOpen(second.id, StopKind.oku), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Oku: ${second.title}'), findsOneWidget);
    expect(find.textContaining('Tilki Fındık'), findsWidgets);
  });

  test('önceki sürümün kaydı açılır', () async {
    SharedPreferences.setMockInitialValues({
      'state-v1':
          '{"ageBand":1,"goalMinutes":10,"fontSize":20.0,"themeMode":"system",'
          '"attempts":[{"textId":"orman-v1","level":2,"words":121,"activeMs":60000,"correct":4,'
          '"total":4,"repeat":false,"at":"2026-12-15T21:00:00.000"}],'
          '"games":[{"errors":1,"activeMs":9000,"at":"2026-12-15T21:05:00.000"}]}',
    });
    final s = await Store.load();
    expect(s.starsOf('orman-v1', StopKind.oku), 3);
    expect(s.games.single.stop, isNull);
    expect(s.sound, isTrue);
    expect(s.nextStop!.$2, StopKind.kelime);
  });

  testWidgets('büyük sistem yazısında dar ekran taşmaz', (tester) async {
    stillWorld(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    store.ageBand = 1;
    await store.addAttempt(attempt());
    await tester.pumpWidget(const OdakOkurApp());
    await tapText(tester, 'Oku');
    await tapText(tester, 'Gelişim');
    expect(find.text('%75'), findsOneWidget);
    for (final info in games.values) {
      await tapText(tester, 'Oyunlar');
      await tapText(tester, info.title);
      await tester.pump(const Duration(seconds: 4));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
  });
}
