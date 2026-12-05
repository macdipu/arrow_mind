import 'package:arrow_mind/widgets/game_ui/coin_icon.dart';
import 'package:arrow_mind/widgets/game_ui/game_button.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:arrow_mind/widgets/game_ui/game_panel.dart';
import 'package:material_ui/material_ui.dart';

enum ResultAction { next, replay, home, revive }

/// Win (BRD 4.11) and fail (BRD 4.12) screens in one dialog.
class ResultDialog extends StatelessWidget {
  const ResultDialog.win({
    required this.stars,
    required this.coins,
    required this.hasNext,
    this.streak,
    this.achievements = const [],
    super.key,
  }) : won = true,
       canRevive = false;

  const ResultDialog.fail({this.canRevive = false, super.key})
    : won = false,
      stars = 0,
      coins = 0,
      hasNext = false,
      streak = null,
      achievements = const [];

  final bool won;
  final int stars;
  final int coins;
  final bool hasNext;

  /// Daily streak after this win; null for pack levels.
  final int? streak;

  /// Titles of achievements this win unlocked.
  final List<String> achievements;

  /// Offer "watch an ad for +1 heart" (opt-in, once per attempt).
  final bool canRevive;

  static Future<ResultAction> show(
    BuildContext context,
    ResultDialog dialog,
  ) async =>
      await showDialog<ResultAction>(
        context: context,
        barrierDismissible: false,
        builder: (_) => dialog,
      ) ??
      ResultAction.home;

  @override
  Widget build(BuildContext context) {
    void pop(ResultAction a) => Navigator.of(context).pop(a);
    return GamePanel(
      title: won ? 'Board cleared!' : 'Out of hearts',
      titleKey: const Key('result_title'),
      ribbon: won ? GameColors.teal : GameColors.coral,
      children: [
        if (won) ...[
          Semantics(
            label: '$stars of 3 stars',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Padding(
                    // The middle star sits higher, like a podium.
                    padding: EdgeInsets.only(bottom: i == 1 ? 14 : 0),
                    child: Icon(
                      i < stars
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: i == 1 ? 64 : 50,
                      color: GameColors.gold,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (coins > 0) ...[
                const CoinIcon(size: 26),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  coins > 0 ? '+$coins coins' : 'No new coins',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          for (final title in achievements) ...[
            const SizedBox(height: 6),
            Row(
              key: Key('result_achievement_$title'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.emoji_events_rounded, color: GameColors.gold),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (streak case final days? when days > 0) ...[
            const SizedBox(height: 6),
            Row(
              key: const Key('result_streak'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFFF7A3D),
                ),
                const SizedBox(width: 4),
                Text(
                  '$days-day streak',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ] else
          const Text(
            'Every blocked tap costs a heart. Look along each arrow '
            'before tapping, and try again.',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        const SizedBox(height: 20),
        if (!won && canRevive) ...[
          GameButton(
            key: const Key('result_revive'),
            icon: Icons.ondemand_video_rounded,
            kind: GameButtonKind.gold,
            label: 'Watch ad: +1 heart',
            onPressed: () => pop(ResultAction.revive),
          ),
          const SizedBox(height: 12),
        ],
        if (won && hasNext) ...[
          GameButton(
            key: const Key('result_next'),
            icon: Icons.arrow_forward_rounded,
            label: 'Next level',
            onPressed: () => pop(ResultAction.next),
          ),
          const SizedBox(height: 12),
        ],
        GameButton(
          key: const Key('result_replay'),
          icon: Icons.refresh_rounded,
          kind: won || canRevive
              ? GameButtonKind.neutral
              : GameButtonKind.primary,
          label: won ? 'Replay' : 'Retry',
          onPressed: () => pop(ResultAction.replay),
        ),
        const SizedBox(height: 12),
        GameButton(
          key: const Key('result_home'),
          icon: Icons.home_rounded,
          kind: GameButtonKind.neutral,
          label: 'Home',
          onPressed: () => pop(ResultAction.home),
        ),
      ],
    );
  }
}
