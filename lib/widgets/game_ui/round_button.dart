import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Round raised icon button for the HUD and screen headers, with an
/// optional count badge (ADR-0007).
class RoundButton extends StatefulWidget {
  const RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 52,
    this.badge,
    this.accent,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  /// Small text in a corner bubble, e.g. hints left.
  final String? badge;

  /// Icon colour; defaults to the surface text colour.
  final Color? accent;

  @override
  State<RoundButton> createState() => _RoundButtonState();
}

class _RoundButtonState extends State<RoundButton> {
  bool _down = false;

  void _set(bool down) {
    if (widget.onPressed != null && _down != down) {
      setState(() => _down = down);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (face, edge) = GameColors.surface(context);
    final enabled = widget.onPressed != null;
    final depth = widget.size * 0.08;
    final sunk = _down ? depth : 0.0;
    final iconColor = enabled
        ? (widget.accent ?? GameColors.onSurface(context))
        : GameColors.onSurface(context).withValues(alpha: 0.35);
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: widget.tooltip,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _set(true),
          onTapUp: (_) => _set(false),
          onTapCancel: () => _set(false),
          onTap: widget.onPressed,
          child: SizedBox(
            width: widget.size,
            height: widget.size + depth,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: depth,
                  height: widget.size,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: edge,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: sunk,
                  height: widget.size,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: enabled ? face : Color.lerp(face, edge, 0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.icon,
                      color: iconColor,
                      size: widget.size * 0.5,
                    ),
                  ),
                ),
                if (widget.badge != null)
                  Positioned(
                    right: -4,
                    top: -4 + sunk,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: GameColors.coral,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        widget.badge!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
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
