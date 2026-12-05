import 'dart:math' as math;
import 'dart:ui';

import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/game/flame/arrow_component.dart';
import 'package:arrow_mind/features/game/flame/arrow_mind_game.dart';
import 'package:arrow_mind/features/game/flame/board_geometry.dart';
import 'package:arrow_mind/features/game/flame/board_palette.dart';
import 'package:arrow_mind/features/game/flame/celebration_component.dart';
import 'package:arrow_mind/features/game/flame/wall_component.dart';
import 'package:flame/components.dart';
import 'package:flame_bloc/flame_bloc.dart';
import 'package:game_engine/game_engine.dart';

/// Renders the bloc's board: keeps one [ArrowComponent] per arrow id and
/// turns state changes into animations (fly out, bump, pop back in).
class BoardComponent extends PositionComponent
    with
        HasGameReference<ArrowMindGame>,
        FlameBlocListenable<GameBloc, GameState> {
  BoardComponent({required this.palette}) : super(anchor: Anchor.center);

  final BoardPalette palette;

  static const _maxTile = 112.0;
  static const _margin = 16.0;

  final Map<int, ArrowComponent> _arrows = {};
  final List<WallComponent> _walls = [];
  final List<Offset> _dots = [];
  double _tile = 0;
  RRect _tray = RRect.zero;
  int _attempt = -1;
  int _feedbackSerial = -1;
  SessionStatus? _status;
  Board? _board;

  /// Arrow components still on the board (not flying away). For tests.
  Iterable<ArrowComponent> get liveArrows =>
      _arrows.values.where((a) => !a.isFlying);

  @override
  void onInitialState(GameState state) => _sync(state);

  @override
  void onNewState(GameState state) => _sync(state);

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (_board != null) _layout();
  }

  void _sync(GameState state) {
    final session = state.session;
    if (session == null) return;
    final board = session.board;

    if (state.attempt != _attempt) {
      final fresh =
          _board == null ||
          _board!.rows != board.rows ||
          _board!.cols != board.cols ||
          _board!.walls != board.walls;
      _attempt = state.attempt;
      _board = board;
      if (fresh) _rebuild(board);
    }
    _board = board;

    // Arrows gone from the state fly away; arrows back in it (undo,
    // restart) are recreated, replacing any copy still mid-flight.
    for (final entry in _arrows.entries.toList()) {
      if (!board.arrows.containsKey(entry.key) && !entry.value.isFlying) {
        entry.value.flyOut(_tile > 0 ? game.size.length / _tile + 2 : 20);
      }
    }
    for (final arrow in board.arrows.values) {
      final existing = _arrows[arrow.id];
      if (existing == null || existing.isFlying) {
        existing?.removeFromParent();
        final c = _createArrow(arrow);
        if (_tile > 0) c.layout(_tile, size);
        c.popIn();
      }
    }
    for (final c in _arrows.values) {
      c.hinted = c.arrow.id == state.hintArrowId;
    }
    _placeDots();
    _onStatus(session.status);

    final feedback = state.feedback;
    if (feedback != null && feedback.serial != _feedbackSerial) {
      _feedbackSerial = feedback.serial;
      if (feedback.result case ArrowBlocked(:final arrow, :final blocker)) {
        final distance =
            (blocker.cell.row - arrow.cell.row).abs() +
            (blocker.cell.col - arrow.cell.col).abs();
        _arrows[arrow.id]?.bump(distance);
        if (blocker.arrowId case final id?) _arrows[id]?.flash();
      }
    }
  }

  /// Win: confetti over the board. Loss: remaining arrows wobble and dim.
  /// Runs before the result dialog's delay (BRD 4.11, 4.12).
  void _onStatus(SessionStatus status) {
    if (status == _status) return;
    final was = _status;
    _status = status;
    for (final c in _arrows.values) {
      c.dimmed = status == SessionStatus.lost;
    }
    if (was != SessionStatus.playing) return;
    switch (status) {
      case SessionStatus.won when !game.reduceMotion:
        add(
          CelebrationComponent(spread: math.max(size.x, size.y) * 1.1)
            ..position = size / 2
            ..priority = 2,
        );
      case SessionStatus.lost:
        for (final c in liveArrows) {
          c.shake();
        }
      case _:
        break;
    }
  }

  void _rebuild(Board board) {
    for (final c in [..._arrows.values, ..._walls]) {
      c.removeFromParent();
    }
    _arrows.clear();
    _walls.clear();
    _tile = 0;
    for (var i = 0; i < board.walls.length; i++) {
      final w = WallComponent(palette: palette)..priority = 0;
      _walls.add(w);
      add(w);
      w.layout(Vector2.zero(), 1);
    }
    board.arrows.values.forEach(_createArrow);
    _layout();
  }

  ArrowComponent _createArrow(Arrow arrow) {
    final c = ArrowComponent(
      arrow: arrow,
      palette: palette,
      onTapped: (id) => bloc.add(ArrowTapped(id)),
      reduceMotion: game.reduceMotion,
    )..priority = 1;
    _arrows[arrow.id] = c;
    add(c);
    return c;
  }

  /// Fits the board between the HUD bars, centred, tiles capped in size.
  void _layout() {
    final board = _board;
    if (board == null) return;
    final view = game.size;
    final top = game.hudTop;
    final bottom = game.hudBottom;
    final availW = view.x - _margin * 2;
    final availH = view.y - top - bottom - _margin * 2;
    if (availW <= 0 || availH <= 0) return;
    _tile = math.min(
      _maxTile,
      math.min(availW / board.cols, availH / board.rows),
    );
    size.setValues(board.cols * _tile, board.rows * _tile);
    position.setValues(0, (top - bottom) / 2);
    final pad = math.min(_tile * 0.3, _margin - 2);
    _tray = RRect.fromRectAndRadius(
      Rect.fromLTWH(-pad, -pad, size.x + pad * 2, size.y + pad * 2),
      Radius.circular(pad + _tile * 0.15),
    );
    // The camera puts world (0, 0) at the screen centre.
    game.geometry.value = BoardGeometry(
      origin: Offset(
        view.x / 2 - size.x / 2,
        view.y / 2 + position.y - size.y / 2,
      ),
      tile: _tile,
    );

    _placeDots();

    final walls = board.walls.toList();
    for (var i = 0; i < walls.length; i++) {
      _walls[i].layout(_center(walls[i]), _tile);
    }
    for (final c in _arrows.values) {
      c.layout(_tile, size);
    }
  }

  /// A quiet dot on each empty cell, so cleared space still shows the
  /// grid. Rebuilt on state changes only, never per frame.
  void _placeDots() {
    final board = _board;
    _dots.clear();
    if (board == null || _tile <= 0) return;
    for (var r = 0; r < board.rows; r++) {
      for (var c = 0; c < board.cols; c++) {
        final cell = Cell(r, c);
        if (board.isOccupied(cell) || board.walls.contains(cell)) continue;
        _dots.add(Offset((c + 0.5) * _tile, (r + 0.5) * _tile));
      }
    }
  }

  Vector2 _center(Cell cell) =>
      Vector2((cell.col + 0.5) * _tile, (cell.row + 0.5) * _tile);

  @override
  void render(Canvas canvas) {
    canvas
      ..drawRRect(_tray, palette.trayPaint)
      ..drawRRect(_tray, palette.trayEdgePaint);
    final r = _tile * 0.06;
    for (final d in _dots) {
      canvas.drawCircle(d, r, palette.dotPaint);
    }
  }
}
