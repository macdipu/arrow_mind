import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// One-line lesson for tutorial levels (BRD 4.2).
class TutorialBanner extends StatelessWidget {
  const TutorialBanner({required this.text, this.height = 64, super.key});

  final String text;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GameColors.gold,
          borderRadius: BorderRadius.circular(16),
          border: const Border(
            bottom: BorderSide(color: GameColors.goldEdge, width: 4),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              const Icon(Icons.school_rounded, color: Color(0xFF4A3000)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  key: const Key('tutorial_text'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF4A3000),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
