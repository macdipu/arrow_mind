import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Undo, restart and hint under the board.
class GameControls extends StatelessWidget {
  const GameControls({required this.onHint, super.key});

  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressCubit>().state;
    return BlocBuilder<GameBloc, GameState>(
      builder: (context, state) {
        final session = state.session;
        final undosLeft = session?.undosLeft ?? 0;
        return SizedBox(
          height: 88,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ControlButton(
                key: const Key('game_undo'),
                icon: Icons.undo_rounded,
                label: undosLeft < 0 ? 'Undo' : 'Undo ($undosLeft)',
                onPressed: state.canUndo
                    ? () => context.read<GameBloc>().add(const UndoRequested())
                    : null,
              ),
              _ControlButton(
                key: const Key('game_restart'),
                icon: Icons.refresh_rounded,
                label: 'Restart',
                onPressed: state.isPlaying
                    ? () =>
                          context.read<GameBloc>().add(const RestartRequested())
                    : null,
              ),
              _ControlButton(
                key: const Key('game_hint'),
                icon: Icons.lightbulb_rounded,
                label: _hintLabel(progress),
                onPressed: state.canHint ? onHint : null,
              ),
            ],
          ),
        );
      },
    );
  }

  static String _hintLabel(PlayerProgress p) =>
      p.freeHints > 0 ? 'Hint (${p.freeHints})' : 'Hint ${Rewards.hintCost}c';
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton.filledTonal(
        iconSize: 30,
        padding: const EdgeInsets.all(14),
        icon: Icon(icon),
        onPressed: onPressed,
      ),
      const SizedBox(height: 4),
      Text(label, style: Theme.of(context).textTheme.labelLarge),
    ],
  );
}
