import 'dart:ui';

import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/game/flame/board_component.dart';
import 'package:arrow_mind/features/game/flame/board_geometry.dart';
import 'package:arrow_mind/features/game/flame/board_palette.dart';
import 'package:flame/game.dart';
import 'package:flame_bloc/flame_bloc.dart';
import 'package:flutter/foundation.dart';

/// Flame side of a level: renders [GameBloc] state, sends taps back to it.
class ArrowMindGame extends FlameGame {
  ArrowMindGame({
    required this.gameBloc,
    required this.palette,
    this.hudTop = 150,
    this.hudBottom = 120,
    this.reduceMotion = false,
  });

  final GameBloc gameBloc;
  final BoardPalette palette;

  /// Screen space covered by the Flutter HUD above and below the board.
  final double hudTop;
  final double hudBottom;

  /// Follows the system "remove animations" setting: arrows leave fast and
  /// blocked taps only flash, with no travel.
  final bool reduceMotion;

  /// Board position on screen; null until the first layout.
  final ValueNotifier<BoardGeometry?> geometry = ValueNotifier(null);

  late final BoardComponent board = BoardComponent(palette: palette);

  @override
  Color backgroundColor() => palette.background;

  @override
  Future<void> onLoad() async {
    await world.add(
      FlameBlocProvider<GameBloc, GameState>.value(
        value: gameBloc,
        children: [board],
      ),
    );
  }
}
