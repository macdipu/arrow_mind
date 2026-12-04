/// Small xorshift32 PRNG owned by the engine so a seed produces the same
/// level on every platform and Dart version (`dart:math` Random gives no
/// such promise). Used for generated levels and the daily challenge.
class SeededRandom {
  SeededRandom(int seed) : _state = _mix(seed);

  static const _mask = 0xFFFFFFFF;

  int _state;

  static int _mix(int seed) {
    final s = (seed * 2654435761 + 0x9E3779B9) & _mask;
    return s == 0 ? 1 : s;
  }

  /// Next raw 32-bit value.
  int nextUint32() {
    var x = _state;
    x ^= (x << 13) & _mask;
    x ^= x >> 17;
    x ^= (x << 5) & _mask;
    return _state = x & _mask;
  }

  /// Uniform-enough int in `[0, max)`.
  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max', 'must be positive');
    return nextUint32() % max;
  }

  double nextDouble() => nextUint32() / 4294967296.0;

  T pick<T>(List<T> items) => items[nextInt(items.length)];

  void shuffle<T>(List<T> items) {
    for (var i = items.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final t = items[i];
      items[i] = items[j];
      items[j] = t;
    }
  }
}
