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

  /// Background gradient for the current theme.
  static List<Color> background(BuildContext context) => isDark(context)
      ? const [nightTop, nightBottom]
      : const [skyTop, skyBottom];

  /// Neutral surface for panels and secondary buttons: (face, edge).
  static (Color, Color) surface(BuildContext context) => isDark(context)
      ? (const Color(0xFF3B3F8F), const Color(0xFF23265F))
      : (Colors.white, const Color(0xFFBFCBE3));

  /// Text and icons on [surface].
  static Color onSurface(BuildContext context) =>
      isDark(context) ? Colors.white : ink;
}
