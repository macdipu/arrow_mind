import 'package:arrow_mind/widgets/game_ui/game_button.dart';
import 'package:arrow_mind/widgets/game_ui/game_panel.dart';
import 'package:material_ui/material_ui.dart';

enum PauseAction { resume, restart, home }

/// BRD 4.10. Dismissing it counts as resume.
class PauseDialog extends StatelessWidget {
  const PauseDialog({super.key});

  static Future<PauseAction> show(BuildContext context) async =>
      await showDialog<PauseAction>(
        context: context,
        builder: (_) => const PauseDialog(),
      ) ??
      PauseAction.resume;

  @override
  Widget build(BuildContext context) {
    void pop(PauseAction a) => Navigator.of(context).pop(a);
    return GamePanel(
      title: 'Paused',
      children: [
        GameButton(
          key: const Key('pause_resume'),
          icon: Icons.play_arrow_rounded,
          label: 'Resume',
          onPressed: () => pop(PauseAction.resume),
        ),
        const SizedBox(height: 12),
        GameButton(
          key: const Key('pause_restart'),
          icon: Icons.refresh_rounded,
          label: 'Restart',
          kind: GameButtonKind.neutral,
          onPressed: () => pop(PauseAction.restart),
        ),
        const SizedBox(height: 12),
        GameButton(
          key: const Key('pause_home'),
          icon: Icons.home_rounded,
          label: 'Home',
          kind: GameButtonKind.neutral,
          onPressed: () => pop(PauseAction.home),
        ),
      ],
    );
  }
}
