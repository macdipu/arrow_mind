import 'package:arrow_mind/widgets/game_ui/skin_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Cosmetic looks bought with coins (T6.6, BRD 6). A fixed price, shown
/// up front: no random draws or any other gambling-like mechanic.
/// Changes colours only, never the puzzle.
enum Skin {
  classic('Classic', 0, SkinColors.classicLight, SkinColors.classicDark),
  neon(
    'Neon',
    300,
    SkinColors(
      top: Color(0xFFFF5FB8),
      bottom: Color(0xFF7B2FF7),
      speckle: Color(0x26FFFFFF),
      surface: Color(0xFF9C3DEB),
      surfaceEdge: Color(0xFF5A14A6),
      onSurface: Colors.white,
      ink: Color(0xFFFFFFFF),
      dot: Color(0x59FFFFFF),
      wall: Color(0xFF6A1FB8),
      wallLine: Color(0xFFD9A8FF),
    ),
    SkinColors(
      top: Color(0xFF0B0620),
      bottom: Color(0xFF1A0B3D),
      speckle: Color(0x2600E5FF),
      surface: Color(0xFF2A1458),
      surfaceEdge: Color(0xFF160A33),
      onSurface: Colors.white,
      ink: Color(0xFF3DF5FF),
      dot: Color(0x5000E5FF),
      wall: Color(0xFF3A1F6E),
      wallLine: Color(0xFF7A3CFF),
    ),
  ),
  paper(
    'Paper',
    300,
    SkinColors(
      top: Color(0xFFFFB04A),
      bottom: Color(0xFFD8622B),
      speckle: Color(0x26FFFFFF),
      surface: Color(0xFFC4581F),
      surfaceEdge: Color(0xFF7F3410),
      onSurface: Colors.white,
      ink: Color(0xFFFFFFFF),
      dot: Color(0x59FFFFFF),
      wall: Color(0xFF97451A),
      wallLine: Color(0xFFFFC98A),
    ),
    SkinColors(
      top: Color(0xFF3A2E22),
      bottom: Color(0xFF241C14),
      speckle: Color(0x14FFF3DA),
      surface: Color(0xFF54432F),
      surfaceEdge: Color(0xFF2E241A),
      onSurface: Color(0xFFFFF3DA),
      ink: Color(0xFFFFF3DA),
      dot: Color(0x40FFF3DA),
      wall: Color(0xFF5C4A36),
      wallLine: Color(0xFF7D6750),
    ),
  ),
  forest(
    'Forest',
    300,
    SkinColors(
      top: Color(0xFF38C97C),
      bottom: Color(0xFF0F8466),
      speckle: Color(0x26FFFFFF),
      surface: Color(0xFF169A6C),
      surfaceEdge: Color(0xFF075C42),
      onSurface: Colors.white,
      ink: Color(0xFFFFFFFF),
      dot: Color(0x59FFFFFF),
      wall: Color(0xFF0B6B4D),
      wallLine: Color(0xFF8BF0BE),
    ),
    SkinColors(
      top: Color(0xFF12352A),
      bottom: Color(0xFF0A1F1A),
      speckle: Color(0x1AB8F5D0),
      surface: Color(0xFF1F5A45),
      surfaceEdge: Color(0xFF103A2C),
      onSurface: Colors.white,
      ink: Color(0xFFE8FFF2),
      dot: Color(0x40B8F5D0),
      wall: Color(0xFF2E5A48),
      wallLine: Color(0xFF4E8A70),
    ),
  );

  Skin(this.label, this.price, this.light, this.dark);

  final String label;

  /// Coins to unlock; 0 means owned from the start.
  final int price;
  final SkinColors light;
  final SkinColors dark;

  bool get free => price == 0;

  SkinColors colors(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  static Skin fromName(Object? name) =>
      values.firstWhere((s) => s.name == name, orElse: () => Skin.classic);
}
