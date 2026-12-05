import 'package:arrow_mind/features/skins/skin.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Material theme behind the game widgets (ADR-0007): seeded from the
/// brand teal, bold type, backgrounds matching the screen gradients.
ThemeData buildTheme(Brightness brightness, {Skin skin = Skin.classic}) {
  final dark = brightness == Brightness.dark;
  final colors = skin.colors(brightness);
  final scheme = ColorScheme.fromSeed(
    seedColor: GameColors.teal,
    brightness: brightness,
    primary: dark ? GameColors.teal : GameColors.tealEdge,
  );
  final base = ThemeData(colorScheme: scheme, brightness: brightness);
  return base.copyWith(
    extensions: [colors],
    scaffoldBackgroundColor: colors.bottom,
    textTheme: base.textTheme.apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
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
