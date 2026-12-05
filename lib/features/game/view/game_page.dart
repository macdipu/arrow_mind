import 'dart:async';

import 'package:arrow_mind/data/models/active_game.dart';
import 'package:arrow_mind/data/models/level_library.dart';
import 'package:arrow_mind/features/achievements/achievements.dart';
import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/game/cubit/active_game_cubit.dart';
import 'package:arrow_mind/features/game/flame/arrow_mind_game.dart';
import 'package:arrow_mind/features/game/flame/board_palette.dart';
import 'package:arrow_mind/features/game/widgets/board_semantics.dart';
import 'package:arrow_mind/features/game/widgets/game_controls.dart';
import 'package:arrow_mind/features/game/widgets/game_top_bar.dart';
import 'package:arrow_mind/features/game/widgets/hud_metrics.dart';
import 'package:arrow_mind/features/game/widgets/pause_dialog.dart';
import 'package:arrow_mind/features/game/widgets/result_dialog.dart';
import 'package:arrow_mind/features/game/widgets/tutorial_banner.dart';
import 'package:arrow_mind/features/levels/cubit/level_pack_cubit.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/settings/cubit/settings_cubit.dart';
import 'package:arrow_mind/features/stats/cubit/stats_cubit.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/services/analytics_service.dart';
import 'package:arrow_mind/services/audio_service.dart';
import 'package:arrow_mind/services/haptics_service.dart';
import 'package:arrow_mind/widgets/game_ui/game_background.dart';
import 'package:arrow_mind/widgets/game_ui/game_button.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:arrow_mind/widgets/game_ui/game_panel.dart';
import 'package:flame/game.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Plays one level: a pack level (with a next level) or a daily challenge.
class GamePage extends StatelessWidget {
  const GamePage({
    required this.level,
    this.pack,
    this.index,
    this.saved,
    super.key,
  });

  final Level level;

  /// A half-played attempt to continue (T5.7).
  final ActiveGame? saved;

  /// Set for pack levels so "Next level" can continue; null for dailies.
  final LevelPack? pack;
  final int? index;

  bool get isDaily => pack == null;

  static Future<void> open(
    BuildContext context, {
    required LevelPack pack,
    required int index,
    bool replace = false,
    ActiveGame? saved,
  }) {
    final route = MaterialPageRoute<void>(
      builder: (_) => GamePage(
        level: pack.levels[index],
        pack: pack,
        index: index,
        saved: saved,
      ),
    );
    final nav = Navigator.of(context);
    return replace ? nav.pushReplacement(route) : nav.push(route);
  }

  static Future<void> openDaily(BuildContext context, DateTime day) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GamePage(level: DailyChallenge.forDay(day)),
        ),
      );

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GameBloc()
      ..add(
        GameStarted(
          level,
          rules: context.read<SettingsCubit>().state.mode.rulesFor(level),
          saved: saved?.resume(level),
          revived: saved?.revived ?? false,
        ),
      ),
    child: GameView(page: this),
  );
}

class GameView extends StatefulWidget {
  const GameView({required this.page, super.key});

  final GamePage page;

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> {
  // Created once so rebuilds never restart the game.
  ArrowMindGame? _game;
  late final AppLifecycleListener _lifecycle;

  // Statistics (T6.2): time counts only while actually playing.
  late final StatsCubit _stats = context.read<StatsCubit>();
  final Stopwatch _playClock = Stopwatch();
  GameState? _seen;
  bool _pauseOpen = false;

  Level get _level => widget.page.level;

  String get _title => widget.page.isDaily
      ? (_level.name ?? 'Daily challenge')
      : 'Level ${_level.number}';

  @override
  void initState() {
    super.initState();
    // Leaving the app mid-level pauses it (BRD 4.10).
    _lifecycle = AppLifecycleListener(onHide: _openPause);
  }

  @override
  void dispose() {
    _flushPlayTime();
    _lifecycle.dispose();
    super.dispose();
  }

  ArrowMindGame _gameFor(BuildContext context) {
    final media = MediaQuery.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final hud = HudMetrics.of(context);
    final banner = _level.tutorial != null ? hud.bannerHeight : 0;
    return _game ??= ArrowMindGame(
      gameBloc: context.read<GameBloc>(),
      palette: BoardPalette.fromSkin(GameColors.skin(context), dark: dark),
      hudTop: media.padding.top + hud.barHeight + banner + 8,
      hudBottom: media.padding.bottom + hud.controlsHeight + 8,
      reduceMotion: media.disableAnimations,
    );
  }

  /// Keeps the half-played pack level on disk after every change, and
  /// forgets it once the attempt ends (T5.7). Dailies are not saved.
  void _persist(BuildContext context, GameState state) {
    final pack = widget.page.pack;
    final session = state.session;
    if (pack == null || session == null) return;
    final saves = context.read<ActiveGameCubit>();
    if (session.isOver) {
      unawaited(saves.clear());
    } else if (session.moves > 0 || session.mistakes > 0) {
      unawaited(
        saves.save(
          ActiveGame(
            levelId: _level.id,
            packVersion: pack.version,
            session: session.toJson(),
            rules: session.rules,
            revived: state.revived,
          ),
        ),
      );
    }
  }

  /// Leaving on purpose abandons the attempt.
  void _goHome() {
    unawaited(context.read<ActiveGameCubit>().clear());
    Navigator.of(context).pop();
  }

  /// Unlocks achievements this win completed and pays their coins (T6.3).
  Future<List<Achievement>> _unlockAchievements(
    ProgressCubit progress,
    LevelLibrary? library,
  ) async {
    if (library == null) return const [];
    return await unlockEarnedAchievements(
      progress: progress,
      stats: _stats,
      levels: library.levels,
    );
  }

  /// Counts attempts and hints, and runs the play clock while the board
  /// is live (not paused, not over).
  void _track(BuildContext context, GameState state) {
    final prev = _seen;
    _seen = state;
    final session = state.session;
    if (session == null) return;
    if (prev == null || prev.attempt != state.attempt) {
      unawaited(_stats.attemptStarted(_level.id));
      _log(
        AnalyticsEvent.levelStart(
          _level.id,
          mode: context.read<SettingsCubit>().state.mode.name,
        ),
      );
    } else {
      if (session.hintsUsed > (prev.session?.hintsUsed ?? 0)) {
        unawaited(_stats.hintUsed());
        _log(AnalyticsEvent.hintUsed(_level.id));
      }
      if (session.undosUsed > (prev.session?.undosUsed ?? 0)) {
        _log(AnalyticsEvent.undoUsed(_level.id));
      }
    }
    if (state.isPlaying) {
      _playClock.start();
    } else {
      _flushPlayTime();
    }
  }

  void _flushPlayTime() {
    if (!_playClock.isRunning && _playClock.elapsed == Duration.zero) return;
    _playClock.stop();
    unawaited(_stats.addPlayTime(_playClock.elapsed));
    _playClock.reset();
  }

  bool get _vibrate => context.read<SettingsCubit>().state.vibration;

  /// Logs only if the player has not opted out (T7.3).
  void _log(AnalyticsEvent event) {
    if (context.read<SettingsCubit>().state.analytics) {
      context.read<AnalyticsService>().log(event);
    }
  }

  AudioService get _audio => context.read<AudioService>();

  void _onFeedback(BuildContext context, GameState state) {
    final haptics = _vibrate ? context.read<HapticsService>() : null;
    switch (state.feedback?.result) {
      case ArrowRemoved():
        unawaited(_stats.arrowCleared());
        _audio.play(Sfx.remove);
        haptics?.tap();
      case ArrowBlocked():
        unawaited(_stats.mistakeMade());
        _audio.play(Sfx.block);
        haptics?.mistake();
      case MoveIgnored() || null:
        break;
    }
  }

  Future<void> _onStatus(BuildContext context, GameState state) async {
    final session = state.session!;
    final progress = context.read<ProgressCubit>();
    switch (session.status) {
      case SessionStatus.playing:
        return;
      case SessionStatus.won:
        final packs = context.read<LevelPackCubit>();
        _audio.play(Sfx.win);
        if (_vibrate) context.read<HapticsService>().success();
        await _stats.attemptWon(
          _level.id,
          moves: session.moves,
          mistakes: session.mistakes,
        );
        final stars = Rewards.stars(
          mistakes: session.mistakes,
          hintsUsed: session.hintsUsed,
        );
        final coins = widget.page.isDaily
            ? await progress.recordDailyWin(_level.id)
            : await progress.recordWin(_level.id, stars);
        _log(
          AnalyticsEvent.levelWin(
            _level.id,
            stars: stars,
            moves: session.moves,
            mistakes: session.mistakes,
            hints: session.hintsUsed,
          ),
        );
        if (DailyChallenge.dayOf(_level.id) case final day?) {
          _log(
            AnalyticsEvent.dailyWin(
              _level.id,
              streak: progress.dailyStreak(day),
            ),
          );
        }
        final earned = await _unlockAchievements(progress, packs.state);
        // Let the last arrow finish flying before covering the board.
        await Future<void>.delayed(const Duration(milliseconds: 450));
        if (!mounted) return;
        final pack = widget.page.pack;
        final index = widget.page.index;
        final hasNext = pack != null && index! + 1 < pack.levels.length;
        final action = await ResultDialog.show(
          this.context,
          ResultDialog.win(
            stars: stars,
            coins: coins,
            hasNext: hasNext,
            streak: switch (DailyChallenge.dayOf(_level.id)) {
              final day? => progress.dailyStreak(day),
              null => null,
            },
            achievements: [for (final a in earned) a.title],
          ),
        );
        if (!mounted) return;
        _onResult(action);
      case SessionStatus.lost:
        unawaited(_stats.attemptLost());
        _log(AnalyticsEvent.levelFail(_level.id, moves: session.moves));
        _audio.play(Sfx.lose);
        await Future<void>.delayed(const Duration(milliseconds: 350));
        await _showFail();
    }
  }

  /// Fail dialog with an opt-in rewarded revive, once per attempt
  /// (ADR-0005). No reward unless the ad reports it was earned.
  Future<void> _showFail() async {
    final ads = context.read<AdsService>();
    while (mounted) {
      final bloc = context.read<GameBloc>();
      final action = await ResultDialog.show(
        context,
        ResultDialog.fail(canRevive: !bloc.state.revived),
      );
      if (!mounted) return;
      if (action != ResultAction.revive) return _onResult(action);
      if (await ads.showRewarded()) {
        _log(AnalyticsEvent.adReward('revive'));
        bloc.add(const ReviveRequested());
        return;
      }
      if (!mounted) return;
      _snack('No ad finished, so no extra heart. Try again or retry.');
    }
  }

  void _onResult(ResultAction action) {
    switch (action) {
      case ResultAction.next:
        unawaited(
          GamePage.open(
            context,
            pack: widget.page.pack!,
            index: widget.page.index! + 1,
            replace: true,
          ),
        );
      case ResultAction.replay:
        context.read<GameBloc>().add(const RestartRequested());
      case ResultAction.home:
        _goHome();
      case ResultAction.revive:
        break;
    }
  }

  Future<void> _openPause() async {
    final bloc = context.read<GameBloc>();
    if (_pauseOpen || !bloc.state.isPlaying) return;
    _pauseOpen = true;
    bloc.add(const PauseChanged(paused: true));
    _game?.pauseEngine();
    final action = await PauseDialog.show(context);
    _pauseOpen = false;
    if (!mounted) return;
    _game?.resumeEngine();
    bloc.add(const PauseChanged(paused: false));
    switch (action) {
      case PauseAction.resume:
        break;
      case PauseAction.restart:
        bloc.add(const RestartRequested());
      case PauseAction.home:
        _goHome();
    }
  }

  /// Free hint, else coins, else an opt-in rewarded ad (ADR-0005).
  Future<void> _onHint() async {
    final bloc = context.read<GameBloc>();
    if (!bloc.state.canHint) return;
    final progress = context.read<ProgressCubit>();
    if (progress.canAffordHint) {
      if (await progress.spendHint()) bloc.add(const HintRequested());
      if (mounted) _audio.play(Sfx.hint);
      return;
    }
    final watch = await showDialog<bool>(
      context: context,
      builder: (context) => GamePanel(
        title: 'Out of hints',
        ribbon: GameColors.goldEdge,
        children: [
          const Text(
            'Watch a short ad for a free hint? '
            'You can also win levels to earn coins.',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          GameButton(
            key: const Key('hint_watch_ad'),
            icon: Icons.ondemand_video_rounded,
            kind: GameButtonKind.gold,
            label: 'Watch ad',
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 12),
          GameButton(
            label: 'No thanks',
            kind: GameButtonKind.neutral,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
    if (watch != true || !mounted) return;
    if (await context.read<AdsService>().showRewarded()) {
      _log(AnalyticsEvent.adReward('hint'));
      bloc.add(const HintRequested());
      if (mounted) _audio.play(Sfx.hint);
    } else if (mounted) {
      _snack('No ad available right now. Try again later.');
    }
  }

  // Floats above the control bar so it never covers Undo or Hint.
  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.paddingOf(context).bottom +
              HudMetrics.of(context).controlsHeight +
              12,
        ),
      ),
    );

  @override
  Widget build(BuildContext context) {
    final tutorial = _level.tutorial;
    final hud = HudMetrics.of(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<GameBloc, GameState>(
          listenWhen: (a, b) =>
              a.session != b.session || a.revived != b.revived,
          listener: _persist,
        ),
        BlocListener<GameBloc, GameState>(listener: _track),
        BlocListener<GameBloc, GameState>(
          listenWhen: (a, b) => a.feedback != b.feedback && b.feedback != null,
          listener: _onFeedback,
        ),
        BlocListener<GameBloc, GameState>(
          listenWhen: (a, b) =>
              b.session != null &&
              (a.session?.status != b.session!.status ||
                  a.attempt != b.attempt),
          listener: (context, state) => unawaited(_onStatus(context, state)),
        ),
      ],
      child: Scaffold(
        backgroundColor: GameColors.background(context).last,
        body: Stack(
          children: [
            // The board draws on a transparent Flame background over the
            // shared gradient (ADR-0007).
            const Positioned.fill(child: GameBackground(child: SizedBox())),
            Positioned.fill(child: GameWidget(game: _gameFor(context))),
            Positioned.fill(
              child: BoardSemantics(geometry: _gameFor(context).geometry),
            ),
            SafeArea(
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: HudMetrics.maxTextScale,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      GameTopBar(
                        title: _title,
                        onPause: _openPause,
                        height: hud.barHeight,
                      ),
                      if (tutorial != null)
                        TutorialBanner(
                          text: tutorial,
                          height: hud.bannerHeight,
                        ),
                      const Spacer(),
                      GameControls(onHint: _onHint, metrics: hud),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
