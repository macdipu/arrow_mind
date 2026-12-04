import 'package:material_ui/material_ui.dart';

enum ResultAction { next, replay, home }

/// Win (BRD 4.11) and fail (BRD 4.12) screens in one dialog.
class ResultDialog extends StatelessWidget {
  const ResultDialog.win({
    required this.stars,
    required this.coins,
    required this.hasNext,
    super.key,
  }) : won = true;

  const ResultDialog.fail({super.key})
    : won = false,
      stars = 0,
      coins = 0,
      hasNext = false;

  final bool won;
  final int stars;
  final int coins;
  final bool hasNext;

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
    final text = Theme.of(context).textTheme;
    void pop(ResultAction a) => Navigator.of(context).pop(a);
    return AlertDialog(
      title: Text(
        won ? 'Board cleared!' : 'Out of hearts',
        key: const Key('result_title'),
        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (won) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 48,
                    color: Colors.amber,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              coins > 0 ? '+$coins coins' : 'No new coins',
              style: text.titleMedium,
            ),
          ] else
            const Text(
              'Every blocked tap costs a heart. Look along each arrow '
              'before tapping, and try again.',
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 20),
          if (won && hasNext) ...[
            FilledButton(
              key: const Key('result_next'),
              onPressed: () => pop(ResultAction.next),
              child: const Text('Next level'),
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton(
            key: const Key('result_replay'),
            onPressed: () => pop(ResultAction.replay),
            child: Text(won ? 'Replay' : 'Retry'),
          ),
          const SizedBox(height: 10),
          TextButton(
            key: const Key('result_home'),
            onPressed: () => pop(ResultAction.home),
            child: const Text('Home'),
          ),
        ],
      ),
    );
  }
}
