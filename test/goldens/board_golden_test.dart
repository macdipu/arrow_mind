@Tags(['golden'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/game/flame/arrow_mind_game.dart';
import 'package:arrow_mind/features/game/flame/board_palette.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Board look regressions (T5.6). Pixels differ by OS, so compare on the
/// machine that made them: `bash scripts/golden.sh [--update]`.
void main() {
  final pack = LevelPack.fromJson(
    jsonDecode(File('assets/levels/pack_01.json').readAsStringSync())
        as Map<String, Object?>,
  );
  final boards = {
    'beginner': pack.levels.first,
    'walls': pack.levels.firstWhere((l) => l.board.walls.isNotEmpty),
    'expert': pack.levels.last,
  };

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Level level, {
    required bool dark,
    bool hint = false,
  }) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = GameBloc()..add(GameStarted(level));
    addTearDown(bloc.close);
    final game = ArrowMindGame(
      gameBloc: bloc,
      palette: dark ? BoardPalette.dark() : BoardPalette.light(),
      hudTop: 80,
      hudBottom: 100,
    );
    await tester.pumpWidget(
      ColoredBox(
        color: dark ? const Color(0xFF16224A) : const Color(0xFFE2ECFA),
        child: GameWidget(game: game),
      ),
    );
    await tester.pump();
    if (hint) bloc.add(const HintRequested());
    // Let pop-ins settle; 0.4 s lands in the hint glow's visible phase.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await expectLater(
      find.byType(ColoredBox).first,
      matchesGoldenFile('board_$name.png'),
    );
  }

  for (final MapEntry(key: name, value: level) in boards.entries) {
    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';
      testWidgets('$name board, $theme', (tester) async {
        await shoot(tester, '${name}_$theme', level, dark: dark);
      });
    }
  }

  testWidgets('hint glow on an expert board', (tester) async {
    await shoot(
      tester,
      'expert_hint',
      pack.levels.last,
      dark: true,
      hint: true,
    );
  });
}
