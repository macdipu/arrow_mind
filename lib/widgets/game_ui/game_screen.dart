import 'package:arrow_mind/widgets/game_ui/game_background.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:arrow_mind/widgets/game_ui/round_button.dart';
import 'package:material_ui/material_ui.dart';

/// Page shell for menu screens: gradient background, a round back button
/// and a bold title instead of a Material app bar (ADR-0007).
class GameScreen extends StatelessWidget {
  const GameScreen({
    required this.child,
    this.title,
    this.actions = const [],
    this.bottom,
    this.showBack = true,
    super.key,
  });

  final Widget child;
  final String? title;
  final List<Widget> actions;
  final Widget? bottom;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final canPop = showBack && Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: GameColors.background(context).last,
      bottomNavigationBar: bottom,
      body: GameBackground(
        child: SafeArea(
          bottom: bottom == null,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: SizedBox(
                  height: 60,
                  child: Row(
                    children: [
                      // Keeps the title centred when the right side has
                      // more buttons than the left.
                      if (canPop)
                        RoundButton(
                          key: const Key('screen_back'),
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Back',
                          size: 46,
                          onPressed: () => Navigator.of(context).maybePop(),
                        )
                      else
                        SizedBox(
                          width:
                              46.0 +
                              (actions.length > 1
                                  ? (actions.length - 1) * 56
                                  : 0),
                        ),
                      Expanded(
                        child: title == null
                            ? const SizedBox()
                            : FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  title!,
                                  style: TextStyle(
                                    color: GameColors.onSurface(context),
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                      ),
                      if (actions.isEmpty)
                        const SizedBox(width: 46)
                      else
                        // Shrinks rather than overflows with large text.
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: actions,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
