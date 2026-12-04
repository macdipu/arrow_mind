import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  String id(int y, int m, int d) => DailyChallenge.idFor(DateTime(y, m, d));

  group('streak', () {
    test('counts consecutive days ending today', () {
      final wins = {id(2026, 12, 3), id(2026, 12, 4), id(2026, 12, 5)};
      expect(DailyChallenge.streak(wins, DateTime(2026, 12, 5, 23)), 3);
    });

    test('keeps yesterday\'s streak until today is over', () {
      final wins = {id(2026, 12, 3), id(2026, 12, 4)};
      expect(DailyChallenge.streak(wins, DateTime(2026, 12, 5)), 2);
    });

    test('a missed day resets it', () {
      final wins = {id(2026, 12, 2), id(2026, 12, 3)};
      expect(DailyChallenge.streak(wins, DateTime(2026, 12, 5)), 0);
    });

    test('crosses month and year ends', () {
      final wins = {id(2026, 12, 31), id(2027, 1, 1), id(2027, 2, 28)};
      expect(DailyChallenge.streak(wins, DateTime(2027, 1, 1)), 2);
      expect(
        DailyChallenge.streak({
          id(2027, 2, 28),
          id(2027, 3, 1),
        }, DateTime(2027, 3, 1)),
        2,
      );
    });

    test('best streak finds the longest run', () {
      final wins = {
        id(2026, 11, 1),
        id(2026, 11, 2),
        id(2026, 11, 3),
        id(2026, 11, 5),
        'p1-001',
      };
      expect(DailyChallenge.bestStreak(wins), 3);
      expect(DailyChallenge.bestStreak({}), 0);
    });

    test('dayOf parses daily ids only', () {
      expect(DailyChallenge.dayOf('daily-2026-12-05'), DateTime(2026, 12, 5));
      expect(DailyChallenge.dayOf('p1-001'), isNull);
    });
  });
}
