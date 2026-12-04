import 'dart:math' as math;
import 'dart:ui';

import 'package:arrow_mind/features/game/flame/board_palette.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/animation.dart' show Curves;
import 'package:game_engine/game_engine.dart';

/// One arrow tile. Renders state and reports taps; it never decides
/// whether a move is legal (ADR-0001).
class ArrowComponent extends PositionComponent with TapCallbacks {
  ArrowComponent({
    required this.arrow,
    required this.palette,
    required this.onTapped,
  }) : super(anchor: Anchor.center);

  final Arrow arrow;
  final BoardPalette palette;
  final void Function(int arrowId) onTapped;

  static const _flashTime = 0.35;
  static const _flyTime = 0.32;

  final Path _glyph = Path();
  late final Paint _fill = palette.arrowPaints[arrow.direction]!;
  RRect _tile = RRect.zero;
  RRect _hintRing = RRect.zero;
  final Vector2 _home = Vector2.zero();

  bool _flying = false;
  bool hinted = false;
  double _flash = 0;
  double _clock = 0;

  bool get isFlying => _flying;

  double get _angle => switch (arrow.direction) {
    Direction.up => 0,
    Direction.right => math.pi / 2,
    Direction.down => math.pi,
    Direction.left => -math.pi / 2,
  };

  /// Places the tile; rebuilds cached shapes only when the size changes.
  void layout(Vector2 center, double tile) {
    _home.setFrom(center);
    if (!_flying) position.setFrom(center);
    if (size.x == tile) return;
    size.setValues(tile, tile);
    final inset = tile * 0.08;
    _tile = RRect.fromLTRBR(
      inset,
      inset,
      tile - inset,
      tile - inset,
      Radius.circular(tile * 0.22),
    );
    _hintRing = _tile.inflate(tile * 0.03);
    palette.hintPaint.strokeWidth = tile * 0.07;

    final s = tile;
    _glyph
      ..reset()
      ..moveTo(0, s * 0.24)
      ..lineTo(0, -s * 0.22)
      ..moveTo(-s * 0.17, -s * 0.05)
      ..lineTo(0, -s * 0.23)
      ..lineTo(s * 0.17, -s * 0.05);
    palette.glyphPaint.strokeWidth = s * 0.1;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    if (_flash > 0) _flash = math.max(0, _flash - dt);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRRect(_tile, _fill);
    if (_flash > 0) canvas.drawRRect(_tile, palette.errorPaint);
    if (hinted && math.sin(_clock * 8) > -0.3) {
      canvas.drawRRect(_hintRing, palette.hintPaint);
    }
    canvas
      ..save()
      ..translate(size.x / 2, size.y / 2)
      ..rotate(_angle)
      ..drawPath(_glyph, palette.glyphPaint)
      ..restore();
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!_flying) onTapped(arrow.id);
  }

  /// Leaves the board in its direction, then removes itself (GP-006).
  void flyOut(double distance) {
    _flying = true;
    hinted = false;
    removeAll(children.whereType<Effect>());
    add(
      MoveEffect.by(
        Vector2(
          arrow.direction.dCol.toDouble(),
          arrow.direction.dRow.toDouble(),
        )..scale(distance),
        EffectController(duration: _flyTime, curve: Curves.easeIn),
        onComplete: removeFromParent,
      ),
    );
  }

  /// Nudges toward the blocker and back, flashing red (GP-007).
  void bump(int cellsToBlocker) {
    if (_flying) return;
    removeAll(children.whereType<Effect>());
    position.setFrom(_home);
    _flash = _flashTime;
    final reach = size.x * (math.max(0, cellsToBlocker - 1) + 0.25);
    final offset = Vector2(
      arrow.direction.dCol.toDouble(),
      arrow.direction.dRow.toDouble(),
    )..scale(reach);
    final duration = 0.06 + 0.03 * cellsToBlocker;
    add(
      SequenceEffect([
        MoveEffect.by(offset, EffectController(duration: duration)),
        MoveEffect.to(_home, EffectController(duration: duration * 1.4)),
      ]),
    );
  }

  /// Flashes without moving: used on the arrow that caused a block.
  void flash() => _flash = _flashTime;

  /// Grows in when the arrow comes back (undo, restart).
  void popIn() {
    scale.setValues(0.2, 0.2);
    add(ScaleEffect.to(Vector2.all(1), EffectController(duration: 0.18)));
  }
}
