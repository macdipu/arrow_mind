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
      top: Color(0xFFFFF0FB),
      bottom: Color(0xFFE9D9FF),
      speckle: Color(0x1AB000FF),
      surface: Colors.white,
      surfaceEdge: Color(0xFFD8C2F5),
      onSurface: Color(0xFF3A0D6B),
      ink: Color(0xFFB0129E),
      dot: Color(0x40B0129E),
      wall: Color(0xFFC7A6E8),
      wallLine: Color(0xFFE0C9F5),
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
      top: Color(0xFFFBF6EA),
      bottom: Color(0xFFEFE3C8),
      speckle: Color(0x148A6A3A),
      surface: Color(0xFFFFFDF6),
      surfaceEdge: Color(0xFFD9C9A3),
      onSurface: Color(0xFF3E2F1C),
      ink: Color(0xFF3E2F1C),
      dot: Color(0x403E2F1C),
      wall: Color(0xFFB9A57E),
      wallLine: Color(0xFFD6C59F),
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
      top: Color(0xFFEEF9F0),
      bottom: Color(0xFFCDEBD6),
      speckle: Color(0x14205A40),
      surface: Colors.white,
      surfaceEdge: Color(0xFFB5D9C0),
      onSurface: Color(0xFF1D4A35),
      ink: Color(0xFF1D4A35),
      dot: Color(0x401D4A35),
      wall: Color(0xFF8DB8A0),
      wallLine: Color(0xFFB5D6C3),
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
