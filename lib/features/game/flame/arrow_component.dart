import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:arrow_mind/features/game/flame/board_palette.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:game_engine/game_engine.dart';

/// front (ADR-0006, ADR-0007). Renders state and reports taps; it never
/// decides whether a move is legal (ADR-0001).
///
/// The component covers the whole board so the body can slide along its
/// own track: everything is drawn from [_offset], the distance in tiles
/// the arrow has moved along its path and then straight out of the head.
class ArrowComponent extends PositionComponent with TapCallbacks {
  ArrowComponent({
    required this.arrow,
    required this.palette,
    required this.onTapped,
    this.reduceMotion = false,
  }) : _xs = Float64List(arrow.length),
       _ys = Float64List(arrow.length),
       _cells = arrow.cells.toSet(),
       _color = palette.ink {
    final cells = arrow.cells;
    for (var i = 0; i < cells.length; i++) {
      _xs[i] = cells[i].col + 0.5;
      _ys[i] = cells[i].row + 0.5;
    }
    _body.color = _color;
    _headPaint.color = _color;
  }

  final Arrow arrow;
  final BoardPalette palette;
  final void Function(int arrowId) onTapped;
  final bool reduceMotion;

  static const _flashTime = 0.35;
  static const _popTime = 0.18;
  static const _shakeTime = 0.4;
  static const _width = 0.13;

  /// How far a one-cell arrow's tail sticks out behind its head.
  static const _stub = 0.36;

  final Float64List _xs;
  final Float64List _ys;
  final Set<Cell> _cells;
  final Color _color;

  final Path _path = Path();
  final Path _head = Path();
  final Paint _body = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint _headPaint = Paint();

  double _tile = 0;
  double _offset = 0;

  // Fly out.
  bool _flying = false;
  double _flyTarget = 0;
  double _speed = 0;

  // Bump toward a blocker and back.
  double _bumpReach = 0;
  double _bumpTime = 0;
  double _bumpLeft = 0;

  bool hinted = false;
  double _flash = 0;
  double _grow = 1;
  double _clock = 0;
  double _shake = 0;
  bool _dimmed = false;

  // Scratch point written by [_pointAt]; avoids allocating per frame.
  double _px = 0;
  double _py = 0;

  bool get isFlying => _flying;

  /// Tiles slid along the track (0 at rest). For tests.
  double get slide => _offset;

  double get tile => _tile;

  bool get isShaking => _shake > 0;

  bool get dimmed => _dimmed;

  /// Fades the arrow back when the level is lost (BRD 4.12).
  set dimmed(bool value) {
    if (_dimmed == value) return;
    _dimmed = value;
    _body.color = value ? _color.withValues(alpha: 0.35) : _color;
  }

  double get _angle => switch (arrow.direction) {
    Direction.up => 0,
    Direction.right => math.pi / 2,
    Direction.down => math.pi,
    Direction.left => -math.pi / 2,
  };

  /// Sizes the component to the board; rebuilds the head shape only when
  /// the tile size changes.
  void layout(double tile, Vector2 boardSize) {
    size.setFrom(boardSize);
    if (_tile == tile) return;
    _tile = tile;
    _head
      ..reset()
      ..moveTo(0, -tile * 0.3)
      ..lineTo(tile * 0.2, tile * 0.02)
      ..lineTo(-tile * 0.2, tile * 0.02)
      ..close();
    palette.hintPaint.strokeWidth = tile * (_width + 0.22);
    palette.errorPaint.strokeWidth = tile * (_width + 0.04);
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    if (_flying || _tile <= 0) return false;
    final cell = Cell((point.y / _tile).floor(), (point.x / _tile).floor());
    return _cells.contains(cell);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!_flying) onTapped(arrow.id);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    if (_flash > 0) _flash = math.max(0, _flash - dt);
    if (_shake > 0) _shake = math.max(0, _shake - dt);
    if (_grow < 1) _grow = math.min(1, _grow + dt / _popTime);
    if (_flying) {
      // Starts brisk and speeds up so long arrows do not drag.
      _speed += 60 * dt;
      _offset += _speed * dt;
      if (_offset >= _flyTarget) removeFromParent();
    } else if (_bumpLeft > 0) {
      _bumpLeft = math.max(0, _bumpLeft - dt);
      final t = 1 - _bumpLeft / _bumpTime;
      _offset = _bumpLeft == 0 ? 0 : _bumpReach * math.sin(math.pi * t);
    }
  }

  @override
  void render(Canvas canvas) {
    if (_tile <= 0) return;
    final shaking = _shake > 0;
    if (shaking) {
      // Side-to-side wobble that dies out.
      final k = _shake / _shakeTime;
      canvas
        ..save()
        ..translate(math.sin(_shake * 50) * _tile * 0.1 * k, 0);
    }
    _tracePath();
    final width = _tile * _width * (0.4 + 0.6 * _grow);
    if (hinted && math.sin(_clock * 8) > -0.3) {
      canvas.drawPath(_path, palette.hintPaint);
    }
    _body.strokeWidth = width;
    canvas.drawPath(_path, _body);
    if (_flash > 0) canvas.drawPath(_path, palette.errorPaint);

    _pointAt(_offset + arrow.length - 1);
    canvas
      ..save()
      ..translate(_px * _tile, _py * _tile)
      ..rotate(_angle)
      ..scale(0.4 + 0.6 * _grow);
    _headPaint.color = _flash > 0 ? palette.errorColor : _body.color;
    canvas
      ..drawPath(_head, _headPaint)
      ..restore();
    if (shaking) canvas.restore();
  }

  /// Builds the visible body: from [_offset] along the path to the head.
  void _tracePath() {
    final headAt = _offset + arrow.length - 1;
    final start = arrow.length == 1 ? _offset - _stub : _offset;
    _path.reset();
    _pointAt(start);
    _path.moveTo(_px * _tile, _py * _tile);
    for (var j = start.floor() + 1; j < headAt; j++) {
      _pointAt(j.toDouble());
      _path.lineTo(_px * _tile, _py * _tile);
    }
    _pointAt(headAt);
    _path.lineTo(_px * _tile, _py * _tile);
  }

  /// Point [s] tiles along the path, in tile units: inside the body it
  /// follows the cells; past the head it continues straight out; before
  /// the tail (one-cell arrows only) it extends backward.
  void _pointAt(double s) {
    final last = arrow.length - 1;
    if (s >= last || last == 0) {
      final e = s - last;
      _px = _xs[last] + arrow.direction.dCol * e;
      _py = _ys[last] + arrow.direction.dRow * e;
      return;
    }
    if (s <= 0) {
      _px = _xs[0];
      _py = _ys[0];
      return;
    }
    final i = s.floor();
    final f = s - i;
    _px = _xs[i] + (_xs[i + 1] - _xs[i]) * f;
    _py = _ys[i] + (_ys[i + 1] - _ys[i]) * f;
  }

  /// Slides out along its own track and off the board, then removes
  /// itself (GP-006). [tiles] is how far the head travels.
  void flyOut(double tiles) {
    _flying = true;
    hinted = false;
    _bumpLeft = 0;
    _speed = reduceMotion ? 60 : 10;
    _flyTarget = _offset + tiles + arrow.length;
  }

  /// Slides toward the blocker and back, flashing red (GP-007).
  void bump(int cellsToBlocker) {
    if (_flying) return;
    _flash = _flashTime;
    if (reduceMotion) return;
    _bumpReach = math.max(0, cellsToBlocker - 1) + 0.25;
    _bumpTime = 0.14 + 0.06 * cellsToBlocker;
    _bumpLeft = _bumpTime;
  }

  /// One wobble when the level is lost; skipped under reduce motion.
  void shake() {
    if (!reduceMotion) _shake = _shakeTime;
  }

  /// Flashes without moving: used on the arrow that caused a block.
  void flash() => _flash = _flashTime;

  /// Grows in when the arrow comes back (undo, restart).
  void popIn() => _grow = reduceMotion ? 1 : 0;
}
