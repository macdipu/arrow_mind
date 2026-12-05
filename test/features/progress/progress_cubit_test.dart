import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/models/level_library.dart';
import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/data/progress_repository.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/progress/progression.dart';
import 'package:arrow_mind/features/skins/skin.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

import '../../helpers/test_pack.dart';

void main() {
  late InMemoryKeyValueStore store;
  late ProgressRepository repo;

  setUp(() {
    store = InMemoryKeyValueStore();
    repo = ProgressRepository(store);
  });

  blocTest<ProgressCubit, PlayerProgress>(
    'load restores saved progress',
    setUp: () => repo.save(const PlayerProgress(coins: 7)),
    build: () => ProgressCubit(repo),
    act: (c) => c.load(),
    expect: () => [const PlayerProgress(coins: 7)],
  );

  test('a win pays coins once and saves immediately', () async {
    final cubit = ProgressCubit(repo);
    expect(await cubit.recordWin('a', 2), 20);
    expect(await cubit.recordWin('a', 2), 0);
    expect(await cubit.recordWin('a', 1), 0);
    expect(cubit.state.starsFor('a'), 2);
    expect(await cubit.recordWin('a', 3), 10);
    expect(repo.load(), cubit.state);
    expect(cubit.state.coins, 30);
  });

  test('hints use free hints first, then coins, then refuse', () async {
    final cubit = ProgressCubit(repo)
      ..emit(const PlayerProgress(freeHints: 1, coins: Rewards.hintCost));
    expect(cubit.canAffordHint, isTrue);
    expect(await cubit.spendHint(), isTrue);
    expect(cubit.state.freeHints, 0);
    expect(cubit.state.coins, Rewards.hintCost);
    expect(await cubit.spendHint(), isTrue);
    expect(cubit.state.coins, 0);
    expect(cubit.canAffordHint, isFalse);
    expect(await cubit.spendHint(), isFalse);
  });

  test('skins: fixed price, bought once, never below zero', () async {
    final cubit = ProgressCubit(repo)
      ..emit(PlayerProgress(coins: Skin.neon.price + 10));
    expect(cubit.owns(Skin.classic), isTrue);
    expect(cubit.owns(Skin.neon), isFalse);
    expect(await cubit.buySkin(Skin.neon), isTrue);
    expect(cubit.owns(Skin.neon), isTrue);
    expect(cubit.state.coins, 10);
    // Already owned: no second charge.
    expect(await cubit.buySkin(Skin.neon), isFalse);
    // Too poor: nothing spent.
    expect(await cubit.buySkin(Skin.paper), isFalse);
    expect(cubit.state.coins, 10);
    expect(repo.load()!.skins, {'neon'});
    expect(PlayerProgress.fromJson(cubit.state.toJson()), cubit.state);
  });

  test('daily win pays once per day', () async {
    final cubit = ProgressCubit(repo);
    expect(await cubit.recordDailyWin('daily-1'), Rewards.dailyCoins);
    expect(await cubit.recordDailyWin('daily-1'), 0);
    expect(cubit.state.freeHints, PlayerProgress.startingHints + 1);
  });

  test('a 7-day daily streak earns a bonus hint', () async {
    final cubit = ProgressCubit(repo);
    for (var d = 1; d <= 7; d++) {
      await cubit.recordDailyWin(DailyChallenge.idFor(DateTime(2026, 12, d)));
    }
    expect(cubit.dailyStreak(DateTime(2026, 12, 7)), 7);
    // One hint per daily win, plus one for the streak.
    expect(cubit.state.freeHints, PlayerProgress.startingHints + 7 + 1);
  });

  group('progression', () {
    final pack = testPack();

    test('first level open, next unlocks on win', () {
      const fresh = PlayerProgress();
      expect(fresh.isUnlocked(pack, 0), isTrue);
      expect(fresh.isUnlocked(pack, 1), isFalse);
      expect(fresh.continueIndex(pack), 0);
      const one = PlayerProgress(bestStars: {'t1': 1});
      expect(one.isUnlocked(pack, 1), isTrue);
      expect(one.isUnlocked(pack, 2), isFalse);
      expect(one.continueIndex(pack), 1);
      expect(one.completedCount(pack.levels), 1);
    });

    test('a second pack opens at its gate level; continue follows', () {
      final second = LevelPack(
        id: 'two',
        name: 'Two',
        version: 1,
        levels: [
          Level(id: 'u1', number: 1, board: Board.parse(const ['>.'])),
          Level(id: 'u2', number: 2, board: Board.parse(const ['.<'])),
        ],
      );
      final library = LevelLibrary([pack, second], unlockAfter: {'two': 't2'});
      expect(library.levels, hasLength(5));
      expect(library.locate('u2'), (second, 1));
      expect(library.locate('nope'), isNull);
      expect(library.gateOf(second)!.id, 't2');
      expect(library.gateOf(pack), isNull);

      const fresh = PlayerProgress();
      expect(fresh.isPackUnlocked(library, pack), isTrue);
      expect(fresh.isPackUnlocked(library, second), isFalse);
      expect(fresh.continueTarget(library), (pack, 0));

      // Gate cleared: pack two is open, but pack one still comes first.
      const gate = PlayerProgress(bestStars: {'t1': 3, 't2': 3});
      expect(gate.isPackUnlocked(library, second), isTrue);
      expect(gate.continueTarget(library), (pack, 2));

      const packOne = PlayerProgress(bestStars: {'t1': 3, 't2': 3, 't3': 3});
      expect(packOne.continueTarget(library), (second, 0));
      const all = PlayerProgress(
        bestStars: {'t1': 3, 't2': 3, 't3': 3, 'u1': 3, 'u2': 3},
      );
      expect(all.continueTarget(library), (second, 1));
    });

    test('continue points at the last level when all are done', () {
      const all = PlayerProgress(bestStars: {'t1': 3, 't2': 3, 't3': 3});
      expect(all.continueIndex(pack), 2);
    });
  });
}
