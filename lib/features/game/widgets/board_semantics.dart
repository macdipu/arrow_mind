import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/game/flame/board_geometry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Invisible accessibility nodes over the Flame board: one per arrow, on
/// its head cell, that screen readers announce and can activate (BRD 12).
/// The nodes take no pointer events, so normal taps reach the game.
class BoardSemantics extends StatelessWidget {
  const BoardSemantics({required this.geometry, super.key});

  final ValueListenable<BoardGeometry?> geometry;

  static String labelFor(Arrow a) {
    final cells = a.length == 1 ? '' : ', ${a.length} cells long';
    return 'Arrow pointing ${a.direction.name}, '
        'row ${a.cell.row + 1}, column ${a.cell.col + 1}$cells';
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<BoardGeometry?>(
    valueListenable: geometry,
    builder: (context, g, _) {
      if (g == null) return const SizedBox.shrink();
      return BlocBuilder<GameBloc, GameState>(
        buildWhen: (a, b) => a.session?.board != b.session?.board,
        builder: (context, state) {
          final board = state.session?.board;
          if (board == null) return const SizedBox.shrink();
          final arrows = board.arrows.values.toList()
            ..sort((a, b) => a.cell.compareTo(b.cell));
          return Stack(
            children: [
              for (final a in arrows)
                Positioned.fromRect(
                  rect: g.cellRect(a.cell.row, a.cell.col),
                  child: Semantics(
                    key: Key('arrow_semantics_${a.id}'),
                    button: true,
                    label: labelFor(a),
                    onTap: () =>
                        context.read<GameBloc>().add(ArrowTapped(a.id)),
                    child: const SizedBox.expand(),
                  ),
                ),
            ],
          );
        },
      );
    },
  );
}
