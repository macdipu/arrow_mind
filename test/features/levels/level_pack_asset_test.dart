import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

/// Every shipped level must be solvable and unique (BRD 13.2, 17).
void main() {
  final manifest = (jsonDecode(
    File('assets/levels/packs.json').readAsStringSync(),
  ) as List).cast<Map<String, Object?>>();
  final packs = [
    for (final entry in manifest)
      LevelPack.decode(
        File('assets/levels/${entry['file']}').readAsStringSync(),
      ),
  ];
  final pack = packs.first;
  final all = [for (final p in packs) ...p.levels];

  test('every pack passes validation', () {
    for (final p in packs) {
      expect(p.validate(), isEmpty, reason: p.id);
    }
  });

  test('ids and boards are unique across packs', () {
    expect(all.map((l) => l.id).toSet(), hasLength(all.length));
    expect(all.map((l) => l.board.canonicalKey).toSet(), hasLength(all.length));
  });

  test('gates name a level of an earlier pack', () {
    for (var i = 0; i < manifest.length; i++) {
      final gate = manifest[i]['unlockAfter'];
      if (gate == null) continue;
      final earlier = [for (final p in packs.take(i)) ...p.levels];
      expect(earlier.map((l) => l.id), contains(gate), reason: '$i');
    }
    expect(manifest.first['unlockAfter'], isNull);
  });

  test('pack sizes and order of difficulty', () {
    expect(packs.map((p) => p.levels.length), [80, 60, 100, 100]);
    for (final p in packs) {
      final bands = p.levels.map((l) => l.difficulty.index).toList();
      for (var i = 1; i < bands.length; i++) {
        expect(
          bands[i],
          greaterThanOrEqualTo(bands[i - 1]),
          reason: '${p.id} level $i',
        );
      }
    }
  });

  test('tutorial levels come first and each teaches one thing', () {
    final tutorials = pack.levels.takeWhile((l) => l.tutorial != null);
    expect(tutorials, hasLength(7));
    expect(all.skip(7).where((l) => l.tutorial != null), isEmpty);
  });

  test('boards fit a phone: at most 8 columns and 10 rows', () {
    for (final l in all) {
      expect(l.board.cols, lessThanOrEqualTo(8), reason: l.id);
      expect(l.board.rows, lessThanOrEqualTo(10), reason: l.id);
    }
  });
}
