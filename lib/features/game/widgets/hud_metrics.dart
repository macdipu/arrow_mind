import 'package:material_ui/material_ui.dart';

/// Sizes of the HUD around the board. Short phones get a compact HUD so
/// the board keeps its room (owner decision: every phone size).
class HudMetrics {
  const HudMetrics._({
    required this.barHeight,
    required this.bannerHeight,
    required this.controlsHeight,
    required this.iconSize,
    required this.buttonPadding,
  });

  factory HudMetrics.of(BuildContext context) =>
      MediaQuery.sizeOf(context).height < shortScreen ? compact : regular;

  static const compact = HudMetrics._(
    barHeight: 56,
    bannerHeight: 56,
    controlsHeight: 76,
    iconSize: 24,
    buttonPadding: 10,
  );

  static const regular = HudMetrics._(
    barHeight: 64,
    bannerHeight: 64,
    controlsHeight: 96,
    iconSize: 30,
    buttonPadding: 14,
  );

  /// Screens shorter than this (logical pixels) use [compact].
  static const shortScreen = 700.0;

  /// HUD text follows the system size up to this factor. The HUD has fixed
  /// heights so the game can lay out the board; larger text would push
  /// the board off small screens, and labels shrink to fit instead.
  static const maxTextScale = 1.3;

  final double barHeight;
  final double bannerHeight;
  final double controlsHeight;
  final double iconSize;
  final double buttonPadding;
}
