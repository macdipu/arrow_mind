// Plays the first shipped levels through real taps on the Flame board
// (T8.3). Run on a device or emulator:
//   flutter test integration_test -d <device>
import 'dart:async';

import 'package:arrow_mind/app/app.dart';
import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/level_repository.dart';
import 'package:arrow_mind/features/game/flame/arrow_mind_game.dart';
import 'package:arrow_mind/features/game/view/game_page.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/services/audio_service.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  ArrowMindGame game(WidgetTester tester) => tester
      .widget<GameWidget<ArrowMindGame>>(find.byType(GameWidget<ArrowMindGame>))
      .game!;

  /// Lets arrows fly and dialogs open without waiting on endless
  /// animations (the hint glow, the game loop).
  Future<void> settle(WidgetTester tester, [int ms = 900]) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('levels 1-3 are cleared by tapping the board', (tester) async {
    final store = InMemoryKeyValueStore();
    await tester.pumpWidget(
      App(
        store: store,
        levels: AssetLevelRepository(rootBundle),
        audio: FakeAudioService(),
        ads: FakeAdsService(),
        splashDuration: Duration.zero,
      ),
    );
    await settle(tester, 2000);
    final library = await AssetLevelRepository(rootBundle).loadLibrary();
    final pack = library.packs.first;

    await tester.tap(find.byKey(const Key('home_play')));
    await settle(tester);

    for (var i = 0; i < 3; i++) {
      final level = pack.levels[i];
      expect(find.byType(GameView), findsOneWidget, reason: level.id);
      final geometry = game(tester).geometry.value!;
      final solution = Solver.solve(level.board).sequence;
      for (final arrow in solution) {
        final rect = geometry.cellRect(arrow.cell.row, arrow.cell.col);
        await tester.tapAt(rect.center);
        await settle(tester, 700);
      }
      await settle(tester, 1200);
      expect(
        find.byKey(const Key('result_next')),
        findsOneWidget,
        reason: '${level.id} should be won',
      );
      expect(store.values['progress.v1'], contains('"${level.id}":3'));
      await tester.tap(find.byKey(const Key('result_next')));
      await settle(tester);
    }
  });

  testWidgets('a blocked tap costs a heart on a normal level', (tester) async {
    final library = await AssetLevelRepository(rootBundle).loadLibrary();
    final pack = library.packs.first;
    // First level with hearts and a blocked arrow at the start.
    final index = pack.levels.indexWhere(
      (l) =>
          l.rules.hasLives &&
          l.board.arrows.values.any((a) => !l.board.isFree(a)),
    );
    final level = pack.levels[index];
    final store = InMemoryKeyValueStore();
    await tester.pumpWidget(
      App(
        store: store,
        levels: AssetLevelRepository(rootBundle),
        audio: FakeAudioService(),
        ads: FakeAdsService(),
        splashDuration: Duration.zero,
      ),
    );
    await settle(tester, 2000);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    // Not awaited: the future completes only when the route pops.
    unawaited(GamePage.open(nav.context, pack: pack, index: index));
    await settle(tester);
    final blocked = level.board.arrows.values.firstWhere(
      (a) => !level.board.isFree(a),
    );
    final rect = game(tester).geometry.value!
        .cellRect(blocked.cell.row, blocked.cell.col);
    await tester.tapAt(rect.center);
    await settle(tester);
    expect(find.bySemanticsLabel(RegExp('2 of 3 hearts')), findsOneWidget);
  });
}
