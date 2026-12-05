import 'dart:async';

import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/settings/cubit/settings_cubit.dart';
import 'package:arrow_mind/features/skins/skin.dart';
import 'package:arrow_mind/widgets/board_preview.dart';
import 'package:arrow_mind/widgets/game_ui/game_button.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:arrow_mind/widgets/game_ui/game_panel.dart';
import 'package:arrow_mind/widgets/game_ui/game_screen.dart';
import 'package:arrow_mind/widgets/menu_width.dart';
import 'package:arrow_mind/widgets/stat_chip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Pick or buy a skin (T6.6). Prices are fixed and shown before buying;
/// every skin is reachable with coins earned by playing.
class SkinsPage extends StatelessWidget {
  const SkinsPage({super.key});

  /// Shown in each card: one long snake and a few short arrows.
  static final _sample = Board(
    rows: 4,
    cols: 4,
    arrows: [
      Arrow.decode(0, '3,0 3,1 3,2 2,2 1,2 ^'),
      Arrow.decode(1, '0,0 1,0 v'),
      Arrow.decode(2, '1,3 2,3 v'),
      Arrow.decode(3, '1,1 >'),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressCubit>().state;
    final equipped = context.select<SettingsCubit, Skin>((c) => c.state.skin);
    return GameScreen(
      title: 'Themes',
      actions: [
        StatChip(
          key: const Key('skins_coins'),
          icon: Icons.monetization_on_rounded,
          value: '${progress.coins}',
          color: GameColors.gold,
          label: 'Coins',
        ),
      ],
      child: MenuWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            for (final skin in Skin.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _SkinCard(
                  skin: skin,
                  board: _sample,
                  progress: progress,
                  equipped: skin == equipped,
                ),
              ),
            Text(
              'Earn coins by clearing levels, daily challenges and '
              'achievements. Themes change colours only.',
              textAlign: TextAlign.center,
              style: TextStyle(color: GameColors.onSurface(context)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkinCard extends StatelessWidget {
  const _SkinCard({
    required this.skin,
    required this.board,
    required this.progress,
    required this.equipped,
  });

  final Skin skin;
  final Board board;
  final PlayerProgress progress;
  final bool equipped;

  @override
  Widget build(BuildContext context) {
    final colors = skin.colors(Theme.of(context).brightness);
    final owned = skin.free || progress.skins.contains(skin.name);
    final affordable = progress.coins >= skin.price;
    final (face, edge) = GameColors.surface(context);
    final ink = GameColors.onSurface(context);
    // Raised card: the edge colour shows below the face.
    return DecoratedBox(
      key: Key('skin_${skin.name}'),
      decoration: BoxDecoration(
        color: edge,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: face,
          borderRadius: BorderRadius.circular(22),
          border: equipped
              ? Border.all(color: GameColors.teal, width: 3)
              : null,
        ),
        child: Row(
          children: [
            // Preview in the skin's own colours, whatever skin is equipped.
            Container(
              width: 92,
              height: 92,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [colors.top, colors.bottom],
                ),
              ),
              child: BoardPreview(board: board, ink: colors.ink),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    skin.label,
                    style: TextStyle(
                      color: ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (equipped)
                    GameButton(
                      key: Key('skin_${skin.name}_equipped'),
                      label: 'In use',
                      icon: Icons.check_rounded,
                      kind: GameButtonKind.neutral,
                      height: 44,
                      onPressed: null,
                    )
                  else if (owned)
                    GameButton(
                      key: Key('skin_${skin.name}_use'),
                      label: 'Use',
                      height: 44,
                      onPressed: () => unawaited(
                        context.read<SettingsCubit>().setSkin(skin),
                      ),
                    )
                  else
                    GameButton(
                      key: Key('skin_${skin.name}_buy'),
                      label: '${skin.price}',
                      icon: Icons.monetization_on_rounded,
                      kind: GameButtonKind.gold,
                      height: 44,
                      onPressed: affordable ? () => _buy(context) : null,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _buy(BuildContext context) async {
    final progress = context.read<ProgressCubit>();
    final settings = context.read<SettingsCubit>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => GamePanel(
        title: 'Unlock ${skin.label}?',
        children: [
          Text(
            'Spend ${skin.price} of your ${progress.state.coins} coins. '
            'Yours to keep.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          GameButton(
            key: const Key('skin_confirm'),
            label: 'Unlock',
            kind: GameButtonKind.gold,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 10),
          GameButton(
            label: 'Not now',
            kind: GameButtonKind.neutral,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
    if (yes != true) return;
    if (await progress.buySkin(skin)) await settings.setSkin(skin);
  }
}
