import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

enum GameButtonKind { primary, gold, danger, neutral }

/// Chunky push button with a raised edge that sinks when pressed: the
/// main call to action on menus and dialogs (ADR-0007).
class GameButton extends StatefulWidget {
  const GameButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = GameButtonKind.primary,
    this.height = 58,
    super.key,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final GameButtonKind kind;
  final double height;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  static const _depth = 5.0;
  bool _down = false;

  (Color, Color, Color) _colors(BuildContext context) {
    if (widget.onPressed == null) {
      final dark = GameColors.isDark(context);
      return dark
          ? (const Color(0xFF3A3D5C), const Color(0xFF26283F), Colors.white38)
          : (const Color(0xFFDDE3EE), const Color(0xFFB9C2D3), Colors.black38);
    }
    return switch (widget.kind) {
      GameButtonKind.primary => (
        GameColors.teal,
        GameColors.tealEdge,
        Colors.white,
      ),
      GameButtonKind.gold => (
        GameColors.gold,
        GameColors.goldEdge,
        const Color(0xFF4A3000),
      ),
      GameButtonKind.danger => (
        GameColors.coral,
        GameColors.coralEdge,
        Colors.white,
      ),
      GameButtonKind.neutral => () {
        final (face, edge) = GameColors.surface(context);
        return (face, edge, GameColors.onSurface(context));
      }(),
    };
  }

  void _set(bool down) {
    if (widget.onPressed != null && _down != down) {
      setState(() => _down = down);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (face, edge, text) = _colors(context);
    final radius = BorderRadius.circular(18);
    final sunk = _down ? _depth : 0.0;
    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onPressed,
        child: SizedBox(
          height: widget.height,
          child: Padding(
            padding: EdgeInsets.only(top: sunk),
            child: DecoratedBox(
              decoration: BoxDecoration(color: edge, borderRadius: radius),
              child: Padding(
                padding: EdgeInsets.only(bottom: _depth - sunk),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color.lerp(face, Colors.white, 0.18)!, face],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.icon != null) ...[
                              Icon(widget.icon, color: text, size: 26),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              widget.label,
                              style: TextStyle(
                                color: text,
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
