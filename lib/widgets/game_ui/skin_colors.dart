import 'package:material_ui/material_ui.dart';

/// Colours one skin gives the whole game for one brightness (T6.6):
/// screen gradient, panels and the board ink. Carried on [ThemeData] so
/// every screen and the Flame board read the same values.
@immutable
class SkinColors extends ThemeExtension<SkinColors> {
  const SkinColors({
    required this.top,
    required this.bottom,
    required this.speckle,
    required this.surface,
    required this.surfaceEdge,
    required this.onSurface,
    required this.ink,
    required this.dot,
    required this.wall,
    required this.wallLine,
  });

  /// The original night look.
  static const classicDark = SkinColors(
    top: Color(0xFF2A1E6B),
    bottom: Color(0xFF0D2A4A),
    speckle: Color(0x1AFFFFFF),
    surface: Color(0xFF3B3F8F),
    surfaceEdge: Color(0xFF23265F),
    onSurface: Colors.white,
    ink: Color(0xFFF2F5FF),
    dot: Color(0x40C9D6FF),
    wall: Color(0xFF3B3F7A),
    wallLine: Color(0xFF5C61A8),
  );

  /// Bright blue-violet game sky with white ink (default look).
  static const classicLight = SkinColors(
    top: Color(0xFF4C8DFF),
    bottom: Color(0xFF6A3FD6),
    speckle: Color(0x26FFFFFF),
    surface: Color(0xFF5468F0),
    surfaceEdge: Color(0xFF2E3AA6),
    onSurface: Colors.white,
    ink: Color(0xFFFFFFFF),
    dot: Color(0x59FFFFFF),
    wall: Color(0xFF3A45B0),
    wallLine: Color(0xFF8E9BFF),
  );

  /// Screen gradient, top to bottom.
  final Color top;
  final Color bottom;

  /// Faint dots scattered over the gradient.
  final Color speckle;

  /// Panels and secondary buttons: face and raised edge.
  final Color surface;
  final Color surfaceEdge;

  /// Text and icons on [surface] and on the gradient.
  final Color onSurface;

  /// Board: arrow ink, empty-cell dots, walls.
  final Color ink;
  final Color dot;
  final Color wall;
  final Color wallLine;

  @override
  SkinColors copyWith({
    Color? top,
    Color? bottom,
    Color? speckle,
    Color? surface,
    Color? surfaceEdge,
    Color? onSurface,
    Color? ink,
    Color? dot,
    Color? wall,
    Color? wallLine,
  }) => SkinColors(
    top: top ?? this.top,
    bottom: bottom ?? this.bottom,
    speckle: speckle ?? this.speckle,
    surface: surface ?? this.surface,
    surfaceEdge: surfaceEdge ?? this.surfaceEdge,
    onSurface: onSurface ?? this.onSurface,
    ink: ink ?? this.ink,
    dot: dot ?? this.dot,
    wall: wall ?? this.wall,
    wallLine: wallLine ?? this.wallLine,
  );

  @override
  SkinColors lerp(SkinColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return SkinColors(
      top: l(top, other.top),
      bottom: l(bottom, other.bottom),
      speckle: l(speckle, other.speckle),
      surface: l(surface, other.surface),
      surfaceEdge: l(surfaceEdge, other.surfaceEdge),
      onSurface: l(onSurface, other.onSurface),
      ink: l(ink, other.ink),
      dot: l(dot, other.dot),
      wall: l(wall, other.wall),
      wallLine: l(wallLine, other.wallLine),
    );
  }
}
