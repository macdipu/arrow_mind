import 'package:arrow_mind/app/app.dart';
import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/level_repository.dart';
import 'package:arrow_mind/data/models/game_settings.dart';
import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/data/progress_repository.dart';
import 'package:arrow_mind/data/settings_repository.dart';
import 'package:arrow_mind/data/stats_repository.dart';
import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/game/view/game_page.dart';
import 'package:arrow_mind/features/skins/skin.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/services/analytics_service.dart';
import 'package:arrow_mind/services/audio_service.dart';
import 'package:arrow_mind/services/haptics_service.dart';
import 'package:arrow_mind/services/link_service.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_pack.dart';

void main() {
  late InMemoryKeyValueStore store;
  late FakeHapticsService haptics;
  late FakeAudioService audio;
  late FakeAdsService ads;
  late FakeLinkService links;
  late FakeAnalyticsService analytics;

  setUp(() {
    store = InMemoryKeyValueStore();
    haptics = FakeHapticsService();
    audio = FakeAudioService();
    ads = FakeAdsService();
    links = FakeLinkService(result: false);
    analytics = FakeAnalyticsService();
  });

  Future<void> boot(WidgetTester tester, {LevelRepository? levels}) async {
    await tester.pumpWidget(
      App(
        store: store,
        levels: levels ?? FakeLevelRepository(testPack()),
        haptics: haptics,
        audio: audio,
        ads: ads,
        links: links,
        analytics: analytics,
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
    // Start-up catches up on achievements already earned: +10 +10.
    expect(find.text('50 coins'), findsOneWidget);
    expect(ProgressRepository(store).load()!.achievements, {
      'first_clear',
      'perfect_1',
    });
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
    expect(audio.played, [Sfx.remove, Sfx.win]);
    expect(audio.music, isTrue);
    expect(ProgressRepository(store).load()!.starsFor('t1'), 3);
    final stats = StatsRepository(store).load()!;
    expect(stats.wins, 1);
    // First clear with 3 stars unlocks two achievements, paid in coins.
    expect(find.text('First steps'), findsOneWidget);
    expect(find.text('Clean sweep'), findsOneWidget);
    final saved = ProgressRepository(store).load()!;
    expect(saved.achievements, {'first_clear', 'perfect_1'});
    expect(saved.coins, 30 + 10 + 10);
    expect(stats.forLevel('t1').attempts, 1);
    expect(stats.forLevel('t1').bestMoves, 1);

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
    expect(analytics.names, ['level_start', 'level_fail']);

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
    Finder hintBadge(String n) => find.descendant(
      of: find.byKey(const Key('game_hint')),
      matching: find.text(n),
    );
    expect(hintBadge('3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('game_hint')));
    await tester.pump();
    expect(hintBadge('2'), findsOneWidget);
    expect(gameBloc(tester).state.hintArrowId, 0);
  });

  testWidgets('level select locks unfinished levels; settings persist', (
    tester,
  ) async {
    await boot(tester);
    await tester.ensureVisible(find.byKey(const Key('home_levels')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home_levels')));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('screen_back')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home_settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings_vibration')));
    await tester.pumpAndSettle();
    expect(store.values['settings.v1'], contains('"vibration":false'));
    await tester.dragUntilVisible(
      find.text('Privacy policy'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    // No browser: the short in-app text, which mentions ads truthfully.
    expect(find.textContaining('Google AdMob'), findsOneWidget);
    expect(links.opened.single.path, '/arrow_mind/privacy.html');
  });

  testWidgets('legal links open the hosted pages; ad privacy when required', (
    tester,
  ) async {
    links = FakeLinkService();
    ads = FakeAdsService(privacyOptionsRequired: true);
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_settings')));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('Terms and conditions'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terms and conditions'));
    await tester.pumpAndSettle();
    expect(links.opened.single.toString(), endsWith('/terms.html'));
    expect(find.byType(Dialog), findsNothing);
    await tester.dragUntilVisible(
      find.byKey(const Key('settings_ad_privacy')),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings_ad_privacy')));
    await tester.pump();
    expect(ads.privacyShown, 1);
  });

  testWidgets('screen readers find each arrow and can remove it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final node = find.bySemanticsLabel('Arrow pointing up, row 1, column 2');
    expect(node, findsOneWidget);
    // The node sits over the board, not in a corner.
    final rect = tester.getRect(find.byKey(const Key('arrow_semantics_0')));
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(rect.center.dx, closeTo(screen.width / 2, rect.width));
    tester.semantics.tap(
      find.semantics.byLabel('Arrow pointing up, row 1, column 2'),
    );
    await tester.pump();
    expect(gameBloc(tester).state.session!.board.arrows, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Board cleared!'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a half-played level survives a restart and continues', (
    tester,
  ) async {
    await ProgressRepository(store)
        .save(const PlayerProgress(bestStars: {'t1': 3}));
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    gameBloc(tester)
      ..add(const ArrowTapped(0)) // blocked: -1 heart
      ..add(const ArrowTapped(1));
    await tester.pump();
    expect(store.values['active.v1'], contains('"levelId":"t2"'));

    // Simulate the app being killed and reopened on the same storage.
    await tester.pumpWidget(const SizedBox());
    await boot(tester);
    expect(find.text('Continue level 2'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final session = gameBloc(tester).state.session!;
    expect(session.board.arrows.keys, [0]);
    expect(session.lives, 2);
    expect(session.moves, 1);

    // Home from pause abandons it.
    await tester.tap(find.byKey(const Key('game_pause')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pause_home')));
    await tester.pumpAndSettle();
    expect(find.text('Play level 2'), findsOneWidget);
    expect(store.values['active.v1'], 'null');
  });

  testWidgets('play mode sets hearts; a save keeps its own mode', (
    tester,
  ) async {
    await ProgressRepository(store)
        .save(const PlayerProgress(bestStars: {'t1': 3}));
    await SettingsRepository(store)
        .save(const GameSettings(mode: PlayMode.easy));
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(gameBloc(tester).state.session!.rules, PlayMode.easy.rules);
    gameBloc(tester).add(const ArrowTapped(0)); // blocked: -1 heart
    await tester.pump();
    expect(gameBloc(tester).state.session!.lives, 4);

    // Switching to expert later does not change the saved attempt.
    await tester.pumpWidget(const SizedBox());
    await SettingsRepository(store)
        .save(const GameSettings(mode: PlayMode.expert));
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final session = gameBloc(tester).state.session!;
    expect(session.rules, PlayMode.easy.rules);
    expect(session.lives, 4);

    // Replay keeps the mode this level was opened with.
    gameBloc(tester).add(const RestartRequested());
    await tester.pump();
    expect(gameBloc(tester).state.session!.lives, 5);
  });

  testWidgets('expert mode: one mistake ends the level', (tester) async {
    await ProgressRepository(store)
        .save(const PlayerProgress(bestStars: {'t1': 3}));
    await SettingsRepository(store)
        .save(const GameSettings(mode: PlayMode.expert));
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    gameBloc(tester).add(const ArrowTapped(0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Out of hearts'), findsOneWidget);
  });

  testWidgets('difficulty is chosen in settings', (tester) async {
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_settings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('mode_hard')));
    await tester.tap(find.byKey(const Key('mode_hard')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        '2 hearts, 1 undo. Stars count in every mode; tutorials stay '
        'relaxed. Applies to the next level you start.',
      ),
      findsOneWidget,
    );
    expect(SettingsRepository(store).load()!.mode, PlayMode.hard);
  });

  testWidgets('a theme is bought with coins and recolours the game', (
    tester,
  ) async {
    await ProgressRepository(
      store,
    ).save(PlayerProgress(bestStars: const {'t1': 3}, coins: Skin.neon.price));
    await boot(tester);
    // Start-up achievement catch-up may pay a few coins first.
    final start = ProgressRepository(store).load()!.coins;
    await tester.tap(find.byKey(const Key('home_settings')));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.byKey(const Key('settings_skins')),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings_skins')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('skin_classic_equipped')), findsOneWidget);

    // Cancelling the confirm spends nothing.
    await tester.tap(find.byKey(const Key('skin_neon_buy')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(ProgressRepository(store).load()!.coins, start);

    await tester.tap(find.byKey(const Key('skin_neon_buy')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('skin_confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('skin_neon_equipped')), findsOneWidget);
    expect(ProgressRepository(store).load()!.coins, start - Skin.neon.price);
    expect(SettingsRepository(store).load()!.skin, Skin.neon);
    final context = tester.element(find.byKey(const Key('skin_neon')));
    expect(
      GameColors.skin(context),
      Skin.neon.colors(Theme.of(context).brightness),
    );

    // Out of coins: the next theme cannot be bought.
    await tester.scrollUntilVisible(
      find.byKey(const Key('skin_forest_buy')),
      200,
    );
    await tester.tap(find.byKey(const Key('skin_forest_buy')));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);

    // Switching back to an owned theme is free.
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('skin_classic_use')));
    await tester.pumpAndSettle();
    expect(SettingsRepository(store).load()!.skin, Skin.classic);
  });

  testWidgets('a second pack opens at its gate; continue moves on', (
    tester,
  ) async {
    final two = LevelPack(
      id: 'two',
      name: 'Knots',
      version: 1,
      levels: [
        Level(id: 'u1', number: 1, board: Board.parse(const ['>.'])),
        Level(id: 'u2', number: 2, board: Board.parse(const ['.<'])),
      ],
    );
    final levels = FakeLevelRepository(
      testPack(),
      more: [two],
      unlockAfter: {'two': 't2'},
    );
    await ProgressRepository(store)
        .save(const PlayerProgress(bestStars: {'t1': 3}));
    await boot(tester, levels: levels);
    expect(find.text('1/5'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('home_levels')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home_levels')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pack_tab_two')));
    await tester.pumpAndSettle();
    expect(find.text('Clear level 2 of Test to open Knots.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('screen_back')));
    await tester.pumpAndSettle();

    // Clear all of pack one: Continue moves to the new pack.
    await tester.pumpWidget(const SizedBox());
    await ProgressRepository(store)
        .save(const PlayerProgress(bestStars: {'t1': 3, 't2': 3, 't3': 3}));
    await boot(tester, levels: levels);
    expect(find.text('Play Knots 1'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('home_levels')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home_levels')));
    await tester.pumpAndSettle();
    // Opens on the pack Continue points at.
    expect(find.byKey(const Key('level_tile_two_1')), findsOneWidget);
    expect(find.byKey(const Key('pack_locked')), findsNothing);
    await tester.tap(find.byKey(const Key('level_tile_two_1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(gameBloc(tester).state.level!.id, 'u1');
  });

  testWidgets('analytics logs level events unless the player opts out', (
    tester,
  ) async {
    await ProgressRepository(store)
        .save(const PlayerProgress(bestStars: {'t1': 3}));
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    // t2: arrow 0 is blocked by arrow 1 until arrow 1 leaves.
    gameBloc(tester)
      ..add(const ArrowTapped(1))
      ..add(const UndoRequested())
      ..add(const ArrowTapped(1))
      ..add(const ArrowTapped(0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(analytics.names, ['level_start', 'undo_used', 'level_win']);
    expect(
      analytics.events.last,
      // The undone move still counts as a move.
      AnalyticsEvent.levelWin('t2', stars: 3, moves: 3, mistakes: 0, hints: 0),
    );
    expect(analytics.events.first.params, {'level_id': 't2', 'mode': 'normal'});

    // Opt out in Settings: nothing more is logged.
    await tester.tap(find.byKey(const Key('result_home')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home_settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings_analytics')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('screen_back')));
    await tester.pumpAndSettle();
    final before = analytics.events.length;
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    // t3: both arrows are free.
    gameBloc(tester)
      ..add(const ArrowTapped(0))
      ..add(const ArrowTapped(1));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Board cleared!'), findsOneWidget);
    expect(analytics.events, hasLength(before));
  });

  testWidgets('no opt-out switch when nothing is collected', (tester) async {
    analytics = FakeAnalyticsService(collects: false);
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_settings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings_analytics')), findsNothing);
  });

  testWidgets('daily challenge opens a generated level', (tester) async {
    // Won yesterday and the day before: a 2-day streak still open today.
    final today = DateTime.now();
    String daysAgo(int n) =>
        DailyChallenge.idFor(DateTime(today.year, today.month, today.day - n));
    await ProgressRepository(store)
        .save(PlayerProgress(dailyWins: {daysAgo(1), daysAgo(2)}));
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_daily')));
    await tester.pumpAndSettle();
    expect(find.text('2-day streak'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('daily_play')));
    await tester.tap(find.byKey(const Key('daily_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(gameBloc(tester).state.level!.id, daysAgo(0));

    // Winning today extends the streak, shown in the win dialog.
    final bloc = gameBloc(tester);
    for (final arrow in Solver.solve(bloc.state.session!.board).sequence) {
      bloc.add(ArrowTapped(arrow.id));
    }
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('3-day streak'), findsOneWidget);
  });

  // The Flame game ticks forever, so pumpAndSettle never settles on it.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openLevel2(WidgetTester tester) async {
    await ProgressRepository(store)
        .save(const PlayerProgress(bestStars: {'t1': 3}, freeHints: 0));
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> loseLevel(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      gameBloc(tester).add(const ArrowTapped(0));
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('out of hints offers an opt-in ad; reward only if earned', (
    tester,
  ) async {
    await openLevel2(tester);
    ads.nextReward = false;
    await tester.tap(find.byKey(const Key('game_hint')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('hint_watch_ad')));
    await settle(tester);
    expect(gameBloc(tester).state.hintArrowId, isNull);

    ads.nextReward = true;
    await tester.tap(find.byKey(const Key('game_hint')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('hint_watch_ad')));
    await settle(tester);
    expect(gameBloc(tester).state.hintArrowId, 1);
    expect(ads.shown, 2);
  });

  testWidgets('rewarded revive gives one heart, once per attempt', (
    tester,
  ) async {
    await openLevel2(tester);
    await loseLevel(tester);
    expect(audio.played.last, Sfx.lose);
    await tester.tap(find.byKey(const Key('result_revive')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final s = gameBloc(tester).state;
    expect(s.session!.status, SessionStatus.playing);
    expect(s.session!.lives, 1);

    gameBloc(tester).add(const ArrowTapped(0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Out of hearts'), findsOneWidget);
    expect(find.byKey(const Key('result_revive')), findsNothing);
  });

  testWidgets('a skipped revive ad gives nothing', (tester) async {
    await openLevel2(tester);
    await loseLevel(tester);
    ads.nextReward = false;
    await tester.tap(find.byKey(const Key('result_revive')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(gameBloc(tester).state.session!.status, SessionStatus.lost);
    expect(find.text('Out of hearts'), findsOneWidget);
  });

  testWidgets('sound switch mutes effects', (tester) async {
    await boot(tester);
    await tester.tap(find.byKey(const Key('home_settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings_sound')));
    await tester.tap(find.byKey(const Key('settings_music')));
    await tester.pumpAndSettle();
    expect(audio.sound, isFalse);
    expect(audio.music, isFalse);
  });
}
