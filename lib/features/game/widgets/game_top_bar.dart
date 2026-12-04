import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Level title, lives and moves above the board (BRD 7.2).
class GameTopBar extends StatelessWidget {
  const GameTopBar({required this.title, required this.onPause, super.key});

  final String title;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return BlocBuilder<GameBloc, GameState>(
      builder: (context, state) {
        final session = state.session;
        if (session == null) return const SizedBox(height: 64);
        final rules = session.rules;
        return SizedBox(
          height: 64,
          child: Row(
            children: [
              IconButton.filledTonal(
                key: const Key('game_pause'),
                tooltip: 'Pause',
                icon: const Icon(Icons.pause_rounded),
                onPressed: onPause,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title, style: text.titleLarge),
                    Text(
                      'Moves ${session.moves}',
                      key: const Key('game_moves'),
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (rules.hasLives)
                Row(
                  key: const Key('game_lives'),
                  children: [
                    for (var i = 0; i < rules.maxLives; i++)
                      Icon(
                        i < session.lives
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: Colors.redAccent,
                        size: 28,
                      ),
                  ],
                )
              else
                const Tooltip(
                  message: 'Practice: mistakes cost nothing',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.all_inclusive_rounded, size: 24),
                      SizedBox(width: 4),
                      Text('Practice'),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
