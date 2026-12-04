import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Where the board sits on screen, so Flutter widgets (accessibility
/// nodes) can line up with the Flame cells.
@immutable
class BoardGeometry {
  const BoardGeometry({required this.origin, required this.tile});

  /// Top-left corner of cell (0, 0) in screen coordinates.
  final Offset origin;
  final double tile;

  Rect cellRect(int row, int col) =>
      Rect.fromLTWH(origin.dx + col * tile, origin.dy + row * tile, tile, tile);

  @override
  bool operator ==(Object other) =>
      other is BoardGeometry && other.origin == origin && other.tile == tile;

  @override
  int get hashCode => Object.hash(origin, tile);
}
