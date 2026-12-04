import 'package:material_ui/material_ui.dart';

/// One-line lesson for tutorial levels (BRD 4.2).
class TutorialBanner extends StatelessWidget {
  const TutorialBanner({required this.text, super.key});

  static const height = 64.0;

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      child: Card(
        color: scheme.secondaryContainer,
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(Icons.school_rounded, color: scheme.onSecondaryContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  key: const Key('tutorial_text'),
                  style: TextStyle(color: scheme.onSecondaryContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
