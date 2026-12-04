import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Dialog card with a ribbon title, used instead of plain alert dialogs
/// so pop-ups match the game (ADR-0007). Scrolls on short screens.
class GamePanel extends StatelessWidget {
  const GamePanel({
    required this.title,
    required this.children,
    this.titleKey,
    this.ribbon = GameColors.teal,
    super.key,
  });

  final String title;
  final Key? titleKey;
  final List<Widget> children;
  final Color ribbon;

  @override
  Widget build(BuildContext context) {
    final (face, edge) = GameColors.surface(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          decoration: BoxDecoration(
            color: face,
            borderRadius: BorderRadius.circular(28),
            border: Border(bottom: BorderSide(color: edge, width: 6)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: ribbon,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Text(
                      title,
                      key: titleKey,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: GameColors.onSurface(context)),
                    textAlign: TextAlign.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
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
}
