/// Star rating and coin payouts (docs/GAME_DESIGN.md).
abstract final class Rewards {
  static const coinsPerStar = 10;
  static const hintCost = 25;
  static const dailyCoins = 20;

  static int stars({required int mistakes, required int hintsUsed}) {
    if (mistakes == 0 && hintsUsed == 0) return 3;
    if (mistakes <= 1) return 2;
    return 1;
  }

  /// Coins for beating the previous best only, so replays cannot farm.
  static int coinsFor({required int stars, required int previousBest}) =>
      stars > previousBest ? (stars - previousBest) * coinsPerStar : 0;
}
