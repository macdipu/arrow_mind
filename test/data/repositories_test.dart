import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/models/game_settings.dart';
import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/data/progress_repository.dart';
import 'package:arrow_mind/data/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProgressRepository', () {
    test('round-trips progress', () async {
      final repo = ProgressRepository(InMemoryKeyValueStore());
      expect(repo.load(), isNull);
      const p = PlayerProgress(
        bestStars: {'a': 3, 'b': 1},
        coins: 40,
        freeHints: 1,
        dailyWins: {'daily-2026-12-04'},
      );
      await repo.save(p);
      expect(repo.load(), p);
    });

    test('corrupt data reads as null instead of throwing', () {
      expect(
        ProgressRepository(InMemoryKeyValueStore({'progress.v1': '{not json'}))
            .load(),
        isNull,
      );
      expect(
        ProgressRepository(InMemoryKeyValueStore({'progress.v1': '[1]'}))
            .load(),
        isNull,
      );
    });

    test('bad fields fall back to safe defaults', () {
      final p = PlayerProgress.fromJson(const {
        'bestStars': {'a': 9, 'b': 'x', 'c': 0},
        'coins': -5,
        'freeHints': 'many',
        'dailyWins': [1, 'daily-x'],
      });
      expect(p.bestStars, {'a': 3, 'c': 1});
      expect(p.coins, 0);
      expect(p.freeHints, PlayerProgress.startingHints);
      expect(p.dailyWins, {'daily-x'});
      expect(p.totalStars, 4);
    });
  });

  group('SettingsRepository', () {
    test('round-trips settings', () async {
      final repo = SettingsRepository(InMemoryKeyValueStore());
      const s = GameSettings(
        music: false,
        vibration: false,
        theme: ThemeChoice.dark,
      );
      await repo.save(s);
      expect(repo.load(), s);
    });

    test('unknown values use defaults', () {
      expect(
        GameSettings.fromJson(const {'music': 'no', 'theme': 'neon'}),
        const GameSettings(),
      );
    });
  });
}
