import 'package:arrow_mind/app/app.dart';
import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/level_repository.dart';
import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/data/progress_repository.dart';
import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/game/view/game_page.dart';
import 'package:arrow_mind/services/haptics_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_pack.dart';

void main() {
  late InMemoryKeyValueStore store;
  late FakeHapticsService haptics;

  setUp(() {
    store = InMemoryKeyValueStore();
    haptics = FakeHapticsService();
  });

  Future<void> boot(WidgetTester tester) async {
    await tester.pumpWidget(
      App(
        store: store,
        levels: FakeLevelRepository(testPack()),
        haptics: haptics,
        splashDuration: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();
  }

  GameBloc gameBloc(WidgetTester tester) =>
      tester.element(find.byType(GameView)).read<GameBloc>();

  testWidgets('splash leads to home with progress', (tester) async {
    await ProgressRepository(store)
        .save(const PlayerProgress(bestStars: {'t1': 3}, coins: 30));
    await boot(tester);
    expect(find.text('Play level 2'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
  });

  testWidgets('play the first level to the win dialog and save it', (
    tester,
  ) async {
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('Tap the arrow'), findsOneWidget);

    gameBloc(tester).add(const ArrowTapped(0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Board cleared!'), findsOneWidget);
    expect(find.text('+30 coins'), findsOneWidget);
    expect(haptics.calls, ['tap', 'success']);
    expect(ProgressRepository(store).load()!.starsFor('t1'), 3);

    await tester.tap(find.byKey(const Key('result_next')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Level 2'), findsOneWidget);
    expect(find.byKey(const Key('game_lives')), findsOneWidget);
  });

  testWidgets('losing all hearts shows the fail dialog', (tester) async {
    await ProgressRepository(store)
        .save(const PlayerProgress(bestStars: {'t1': 3}));
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    for (var i = 0; i < 3; i++) {
      gameBloc(tester).add(const ArrowTapped(0));
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Out of hearts'), findsOneWidget);
    expect(haptics.calls, ['mistake', 'mistake', 'mistake']);

    await tester.tap(find.byKey(const Key('result_replay')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(gameBloc(tester).state.session!.lives, 3);
  });

  testWidgets('pause dialog resumes and goes home', (tester) async {
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byKey(const Key('game_pause')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(gameBloc(tester).state.paused, isTrue);
    await tester.tap(find.byKey(const Key('pause_resume')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(gameBloc(tester).state.paused, isFalse);

    await tester.tap(find.byKey(const Key('game_pause')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('pause_home')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('home_play')), findsOneWidget);
  });

  testWidgets('hint spends a free hint', (tester) async {
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Hint (3)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('game_hint')));
    await tester.pump();
    expect(find.text('Hint (2)'), findsOneWidget);
    expect(gameBloc(tester).state.hintArrowId, 0);
  });

  testWidgets('level select locks unfinished levels; settings persist', (
    tester,
  ) async {
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_levels')));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(2));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home_settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings_vibration')));
    await tester.pumpAndSettle();
    expect(store.values['settings.v1'], contains('"vibration":false'));
    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    expect(find.textContaining('fully offline'), findsOneWidget);
  });

  testWidgets('daily challenge opens a generated level', (tester) async {
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_daily')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Daily challenge'), findsOneWidget);
    expect(gameBloc(tester).state.level!.id, startsWith('daily-'));
  });
}
