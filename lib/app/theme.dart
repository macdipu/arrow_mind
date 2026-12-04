import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Material theme behind the game widgets (ADR-0007): seeded from the
/// brand teal, bold type, backgrounds matching the screen gradients.
ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: GameColors.teal,
    brightness: brightness,
    primary: dark ? GameColors.teal : GameColors.tealEdge,
  );
  final base = ThemeData(colorScheme: scheme, brightness: brightness);
  return base.copyWith(
    scaffoldBackgroundColor: dark
        ? GameColors.nightBottom
        : GameColors.skyBottom,
    textTheme: base.textTheme.apply(
      bodyColor: dark ? Colors.white : GameColors.ink,
      displayColor: dark ? Colors.white : GameColors.ink,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? GameColors.teal : null,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: GameColors.ink,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    tooltipTheme: const TooltipThemeData(waitDuration: Duration(seconds: 1)),
  );
}
