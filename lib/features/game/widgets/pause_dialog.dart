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
  Widget build(BuildContext context) => AlertDialog(
    // Scrolls instead of overflowing on short screens or large text.
    scrollable: true,
    title: const Text('Paused', textAlign: TextAlign.center),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton(
          key: const Key('pause_resume'),
          onPressed: () => Navigator.of(context).pop(PauseAction.resume),
          child: const Text('Resume'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          key: const Key('pause_restart'),
          onPressed: () => Navigator.of(context).pop(PauseAction.restart),
          child: const Text('Restart'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          key: const Key('pause_home'),
          onPressed: () => Navigator.of(context).pop(PauseAction.home),
          child: const Text('Home'),
        ),
      ],
    ),
  );
}
