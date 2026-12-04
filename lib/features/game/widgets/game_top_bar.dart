import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:arrow_mind/widgets/game_ui/round_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Pause, level title, moves and lives above the board (BRD 7.2).
class GameTopBar extends StatelessWidget {
  const GameTopBar({
    required this.title,
    required this.onPause,
    this.height = 64,
    super.key,
  });

  final String title;
  final VoidCallback onPause;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ink = GameColors.onSurface(context);
    return BlocBuilder<GameBloc, GameState>(
      builder: (context, state) {
        final session = state.session;
        if (session == null) return SizedBox(height: height);
        final rules = session.rules;
        return SizedBox(
          height: height,
          child: Row(
            children: [
              RoundButton(
                key: const Key('game_pause'),
                tooltip: 'Pause',
                icon: Icons.pause_rounded,
                size: height * 0.72,
                onPressed: onPause,
              ),
              const SizedBox(width: 12),
              // Shrinks rather than overflows with large system text.
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: ink,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Moves ${session.moves}',
                        key: const Key('game_moves'),
                        style: TextStyle(
                          color: ink.withValues(alpha: 0.7),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (rules.hasLives)
                Semantics(
                  label: '${session.lives} of ${rules.maxLives} hearts left',
                  child: Row(
                    key: const Key('game_lives'),
                    children: [
                      for (var i = 0; i < rules.maxLives; i++)
                        Icon(
                          i < session.lives
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: GameColors.coral,
                          size: 28,
                        ),
                    ],
                  ),
                )
              else
                Tooltip(
                  message: 'Practice: mistakes cost nothing',
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: GameColors.teal,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.all_inclusive_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Practice',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
