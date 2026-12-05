import 'package:arrow_mind/features/skins/skin.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Dark brown text on the gold of selected controls.
const _onGold = Color(0xFF4A3000);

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
    // Every skin puts light text on a saturated gradient, so Material
    // controls take their colours from the skin, not the colour scheme.
    listTileTheme: ListTileThemeData(
      iconColor: colors.onSurface,
      textColor: colors.onSurface,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surface,
      selectedColor: GameColors.gold,
      checkmarkColor: _onGold,
      side: BorderSide(color: colors.surfaceEdge, width: 2),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w800,
        color: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected) ? _onGold : colors.onSurface,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? GameColors.gold : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? _onGold : colors.onSurface,
        ),
        side: WidgetStatePropertyAll(
          BorderSide(color: colors.onSurface.withValues(alpha: 0.5)),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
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
