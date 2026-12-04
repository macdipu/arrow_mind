import 'dart:math' as math;
import 'dart:ui';

import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/game/flame/arrow_component.dart';
import 'package:arrow_mind/features/game/flame/arrow_mind_game.dart';
import 'package:arrow_mind/features/game/flame/board_palette.dart';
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
  final List<RRect> _slots = [];
  RRect _panel = RRect.zero;
  double _tile = 0;
  int _attempt = -1;
  int _feedbackSerial = -1;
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
        entry.value.flyOut(game.size.length + _tile * 2);
      }
    }
    for (final arrow in board.arrows.values) {
      final existing = _arrows[arrow.id];
      if (existing == null || existing.isFlying) {
        existing?.removeFromParent();
        final c = _createArrow(arrow);
        if (_tile > 0) c.layout(_center(arrow.cell), _tile);
        c.popIn();
      }
    }
    for (final c in _arrows.values) {
      c.hinted = c.arrow.id == state.hintArrowId;
    }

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

    final pad = _tile * 0.18;
    _panel = RRect.fromLTRBR(
      -pad,
      -pad,
      size.x + pad,
      size.y + pad,
      Radius.circular(_tile * 0.3),
    );
    _slots
      ..clear()
      ..addAll([
        for (var r = 0; r < board.rows; r++)
          for (var c = 0; c < board.cols; c++)
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset((c + 0.5) * _tile, (r + 0.5) * _tile),
                width: _tile * 0.84,
                height: _tile * 0.84,
              ),
              Radius.circular(_tile * 0.2),
            ),
      ]);

    final walls = board.walls.toList();
    for (var i = 0; i < walls.length; i++) {
      _walls[i].layout(_center(walls[i]), _tile);
    }
    for (final c in _arrows.values) {
      c.layout(_center(c.arrow.cell), _tile);
    }
  }

  Vector2 _center(Cell cell) =>
      Vector2((cell.col + 0.5) * _tile, (cell.row + 0.5) * _tile);

  @override
  void render(Canvas canvas) {
    canvas.drawRRect(_panel, palette.panelPaint);
    for (final s in _slots) {
      canvas.drawRRect(s, palette.slotPaint);
    }
  }
}
