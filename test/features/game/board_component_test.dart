import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/game/flame/arrow_component.dart';
import 'package:arrow_mind/features/game/flame/arrow_mind_game.dart';
import 'package:arrow_mind/features/game/flame/board_palette.dart';
import 'package:arrow_mind/features/game/flame/celebration_component.dart';
import 'package:arrow_mind/features/game/flame/wall_component.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  final level = Level(
    id: 'b',
    number: 1,
    board: Board.parse(const ['>.v', '#..']),
  );
  late GameBloc bloc;

  ArrowMindGame build() {
    bloc = GameBloc()..add(GameStarted(level));
    return ArrowMindGame(
      gameBloc: bloc,
      palette: BoardPalette.dark(),
      hudTop: 0,
      hudBottom: 0,
    );
  }

  Future<void> settle(ArrowMindGame game) async {
    await Future<void>.delayed(Duration.zero);
    await game.ready();
    game.update(0);
  }

  testWithGame<ArrowMindGame>(
    'builds one component per arrow and wall, sized to fit',
    build,
    (game) async {
      await settle(game);
      final board = game.board;
      expect(board.liveArrows, hasLength(2));
      expect(board.children.whereType<WallComponent>(), hasLength(1));
      final tile = board.liveArrows.first.tile;
      expect(tile, greaterThan(0));
      expect(board.size, Vector2(3 * tile, 2 * tile));
      expect(board.liveArrows.first.size, board.size);
    },
  );

  testWithGame<ArrowMindGame>(
    'a removed arrow flies away and is then dropped',
    build,
    (game) async {
      await settle(game);
      bloc.add(const ArrowTapped(1));
      await settle(game);
      expect(game.board.liveArrows.map((a) => a.arrow.id), [0]);
      game.update(1);
      await settle(game);
      expect(
        game.board.children.whereType<ArrowComponent>().map((a) => a.arrow.id),
        [0],
      );
    },
  );

  testWithGame<ArrowMindGame>(
    'undo brings the arrow back; hint marks one arrow',
    build,
    (game) async {
      await settle(game);
      bloc
        ..add(const ArrowTapped(1))
        ..add(const UndoRequested());
      await settle(game);
      expect(game.board.liveArrows, hasLength(2));
      bloc.add(const HintRequested());
      await settle(game);
      final hinted = game.board.liveArrows.where((a) => a.hinted);
      expect(hinted.single.arrow.id, 1);
    },
  );

  testWithGame<ArrowMindGame>(
    'a blocked tap bumps the arrow and returns it home',
    build,
    (game) async {
      await settle(game);
      final arrow = game.board.liveArrows.firstWhere((a) => a.arrow.id == 0);
      bloc.add(const ArrowTapped(0));
      await settle(game);
      game.update(0.05);
      expect(arrow.slide, greaterThan(0));
      game.update(1);
      expect(arrow.slide, 0);
      expect(bloc.state.session!.mistakes, 1);
    },
  );

  testWithGame<ArrowMindGame>(
    'reduce motion: a blocked tap flashes without moving',
    () {
      bloc = GameBloc()..add(GameStarted(level));
      return ArrowMindGame(
        gameBloc: bloc,
        palette: BoardPalette.dark(),
        hudTop: 0,
        hudBottom: 0,
        reduceMotion: true,
      );
    },
    (game) async {
      await settle(game);
      final arrow = game.board.liveArrows.firstWhere((a) => a.arrow.id == 0);
      bloc.add(const ArrowTapped(0));
      await settle(game);
      game.update(0.05);
      expect(arrow.slide, 0);
      expect(game.geometry.value!.tile, arrow.tile);
    },
  );

  testWithGame<ArrowMindGame>('tapping a component sends the event', build, (
    game,
  ) async {
    await settle(game);
    game.board.liveArrows
        .firstWhere((a) => a.arrow.id == 1)
        .onTapDown(createTapDownEvents(game: game));
    await settle(game);
    expect(bloc.state.session!.board.arrows.keys, [0]);
  });

  testWithGame<ArrowMindGame>(
    'clearing the board bursts confetti, which then goes away',
    build,
    (game) async {
      await settle(game);
      bloc
        ..add(const ArrowTapped(1))
        ..add(const ArrowTapped(0));
      await settle(game);
      final burst = game.board.children.whereType<CelebrationComponent>();
      expect(burst, hasLength(1));
      game.update(2);
      await settle(game);
      expect(game.board.children.whereType<CelebrationComponent>(), isEmpty);
    },
  );

  testWithGame<ArrowMindGame>(
    'losing shakes and dims the arrows left; restart restores them',
    build,
    (game) async {
      await settle(game);
      for (var i = 0; i < 3; i++) {
        bloc.add(const ArrowTapped(0));
        await settle(game);
      }
      expect(bloc.state.session!.status, SessionStatus.lost);
      final arrows = game.board.liveArrows.toList();
      expect(arrows.every((a) => a.isShaking && a.dimmed), isTrue);
      bloc.add(const RestartRequested());
      await settle(game);
      expect(game.board.liveArrows.any((a) => a.dimmed), isFalse);
    },
  );

  group('long arrows', () {
    final longLevel = Level(
      id: 'l',
      number: 1,
      board: Board(
        rows: 3,
        cols: 3,
        arrows: [Arrow.decode(0, '2,0 2,1 2,2 1,2 ^')],
      ),
    );

    testWithGame<ArrowMindGame>(
      'any body cell is tappable, empty cells are not',
      () {
        bloc = GameBloc()..add(GameStarted(longLevel));
        return ArrowMindGame(
          gameBloc: bloc,
          palette: BoardPalette.light(),
          hudTop: 0,
          hudBottom: 0,
        );
      },
      (game) async {
        await settle(game);
        final arrow = game.board.liveArrows.single;
        final t = arrow.tile;
        expect(arrow.containsLocalPoint(Vector2(0.5 * t, 2.5 * t)), isTrue);
        expect(arrow.containsLocalPoint(Vector2(2.5 * t, 1.5 * t)), isTrue);
        expect(arrow.containsLocalPoint(Vector2(0.5 * t, 0.5 * t)), isFalse);
        bloc.add(const ArrowTapped(0));
        await settle(game);
        game.update(0.1);
        expect(arrow.isFlying, isTrue);
        expect(arrow.slide, greaterThan(0));
        expect(arrow.containsLocalPoint(Vector2(0.5 * t, 2.5 * t)), isFalse);
      },
    );
  });
}
