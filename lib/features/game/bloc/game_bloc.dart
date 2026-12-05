import 'package:arrow_mind/features/game/bloc/game_event.dart';
import 'package:arrow_mind/features/game/bloc/game_state.dart';
import 'package:bloc/bloc.dart';
import 'package:game_engine/game_engine.dart';

export 'game_event.dart';
export 'game_state.dart';

/// Orchestrates one level. Rules live in [PuzzleSession]; this bloc only
/// routes input to it and exposes the result to Flame and Flutter.
class GameBloc extends Bloc<GameEvent, GameState> {
  GameBloc() : super(const GameState()) {
    on<GameStarted>(_onStarted);
    on<ArrowTapped>(_onTapped);
    on<UndoRequested>(_onUndo);
    on<HintRequested>(_onHint);
    on<RestartRequested>(_onRestart);
    on<PauseChanged>(_onPause);
    on<ReviveRequested>(_onRevive);
  }

  int _serial = 0;

  void _onStarted(GameStarted event, Emitter<GameState> emit) {
    emit(
      GameState(
        level: event.level,
        session:
            event.saved ??
            PuzzleSession.start(
              event.level.board,
              rules: event.rules ?? event.level.rules,
            ),
        attempt: state.attempt + 1,
        revived: event.saved != null && event.revived,
      ),
    );
  }

  void _onTapped(ArrowTapped event, Emitter<GameState> emit) {
    if (!state.isPlaying) return;
    final (session, result) = state.session!.tap(event.arrowId);
    if (result is MoveIgnored) return;
    final removedHint =
        result is ArrowRemoved && result.arrow.id == state.hintArrowId;
    emit(
      state.copyWith(
        session: session,
        feedback: () => MoveFeedback(result, ++_serial),
        hintArrowId: removedHint ? () => null : null,
      ),
    );
  }

  void _onUndo(UndoRequested event, Emitter<GameState> emit) {
    if (!state.isPlaying) return;
    final session = state.session!.undo();
    if (session == null) return;
    emit(state.copyWith(session: session, hintArrowId: () => null));
  }

  void _onHint(HintRequested event, Emitter<GameState> emit) {
    if (!state.canHint) return;
    final (session, arrow) = state.session!.useHint();
    emit(state.copyWith(session: session, hintArrowId: () => arrow?.id));
  }

  void _onRestart(RestartRequested event, Emitter<GameState> emit) {
    final session = state.session;
    if (session == null) return;
    emit(
      GameState(
        level: state.level,
        session: session.restart(),
        attempt: state.attempt + 1,
      ),
    );
  }

  void _onPause(PauseChanged event, Emitter<GameState> emit) {
    if (state.session == null) return;
    emit(state.copyWith(paused: event.paused));
  }

  void _onRevive(ReviveRequested event, Emitter<GameState> emit) {
    final session = state.session?.revive();
    if (session == null) return;
    emit(state.copyWith(session: session, revived: true));
  }
}
