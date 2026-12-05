import 'package:arrow_mind/widgets/game_ui/skin_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Brand colours for the game look (ADR-0007). One place so menus, HUD
/// and the board agree.
abstract final class GameColors {
  static const teal = Color(0xFF2EC4B6);
  static const tealEdge = Color(0xFF16877D);
  static const gold = Color(0xFFFFC83D);
  static const goldEdge = Color(0xFFD08F00);
  static const coral = Color(0xFFFF5A6E);
  static const coralEdge = Color(0xFFC23347);
  static const ink = Color(0xFF22315C);

  static const nightTop = Color(0xFF2A1E6B);
  static const nightBottom = Color(0xFF0D2A4A);
  static const skyTop = Color(0xFFF4F8FF);
  static const skyBottom = Color(0xFFCFE0F7);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// The equipped skin's colours (T6.6); classic when none is set.
  static SkinColors skin(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<SkinColors>() ??
        (theme.brightness == Brightness.dark
            ? SkinColors.classicDark
            : SkinColors.classicLight);
  }

  /// Background gradient for the current theme.
  static List<Color> background(BuildContext context) {
    final s = skin(context);
    return [s.top, s.bottom];
  }

  /// Neutral surface for panels and secondary buttons: (face, edge).
  static (Color, Color) surface(BuildContext context) {
    final s = skin(context);
    return (s.surface, s.surfaceEdge);
  }

  /// Text and icons on [surface].
  static Color onSurface(BuildContext context) => skin(context).onSurface;
}
