import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

/// Every shipped level must be solvable and unique (BRD 13.2, 17).
void main() {
  final pack = LevelPack.decode(
    File('assets/levels/pack_01.json').readAsStringSync(),
  );

  test('pack passes validation', () {
    expect(pack.validate(), isEmpty);
  });

  test('has the planned size and order of difficulty', () {
    expect(pack.levels, hasLength(80));
    final bands = pack.levels.map((l) => l.difficulty.index).toList();
    for (var i = 1; i < bands.length; i++) {
      expect(bands[i], greaterThanOrEqualTo(bands[i - 1]), reason: 'level $i');
    }
  });

  test('tutorial levels come first and each teaches one thing', () {
    final tutorials = pack.levels.takeWhile((l) => l.tutorial != null);
    expect(tutorials, hasLength(6));
    expect(pack.levels.skip(6).where((l) => l.tutorial != null), isEmpty);
  });

  test('boards fit a phone: at most 8 columns and 10 rows', () {
    for (final l in pack.levels) {
      expect(l.board.cols, lessThanOrEqualTo(8), reason: l.id);
      expect(l.board.rows, lessThanOrEqualTo(10), reason: l.id);
    }
  });
}
