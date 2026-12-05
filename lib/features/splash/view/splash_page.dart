import 'dart:async';

import 'package:arrow_mind/app/app_info.dart';
import 'package:arrow_mind/data/models/game_settings.dart';
import 'package:arrow_mind/features/achievements/achievements.dart';
import 'package:arrow_mind/features/game/cubit/active_game_cubit.dart';
import 'package:arrow_mind/features/home/view/home_page.dart';
import 'package:arrow_mind/features/levels/cubit/level_pack_cubit.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/settings/cubit/settings_cubit.dart';
import 'package:arrow_mind/features/stats/cubit/stats_cubit.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/services/audio_service.dart';
import 'package:arrow_mind/widgets/arrow_mind_logo.dart';
import 'package:arrow_mind/widgets/game_ui/game_background.dart';
import 'package:arrow_mind/widgets/game_ui/game_button.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the brand while saved data and the level pack load (BRD 4.1).
class SplashPage extends StatefulWidget {
  const SplashPage({required this.minDuration, super.key});

  final Duration minDuration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_boot());
  }

  Future<void> _boot() async {
    setState(() => _error = null);
    context.read<ProgressCubit>().load();
    context.read<ActiveGameCubit>().load();
    context.read<StatsCubit>().load();
    final settings = context.read<SettingsCubit>()..load();
    final audio = context.read<AudioService>();
    final ads = context.read<AdsService>();
    try {
      await Future.wait([
        context.read<LevelPackCubit>().load(),
        Future<void>.delayed(widget.minDuration),
        _startAudio(audio, settings.state),
        // Consent form (if required) shows here, before any ad request.
        _quietly(ads.init()),
      ]);
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
      return;
    }
    if (!mounted) return;
    await unlockEarnedAchievements(
      progress: context.read<ProgressCubit>(),
      stats: context.read<StatsCubit>(),
      levels: context.read<LevelPackCubit>().state!.levels,
    );
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const HomePage(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  static Future<void> _startAudio(AudioService audio, GameSettings s) =>
      _quietly(() async {
        await audio.init();
        await audio.configure(music: s.music, sound: s.sound);
      }());

  /// Audio and ads are optional extras: a failure must never stop the game
  /// from opening.
  static Future<void> _quietly(Future<void> work) async {
    try {
      await work;
    } on Object catch (e) {
      debugPrint('Optional service failed to start: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ink = GameColors.onSurface(context);
    return Scaffold(
      backgroundColor: GameColors.background(context).last,
      body: GameBackground(
        // Shrinks with very large system text on small phones.
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ArrowMindLogo(size: 130),
                  const SizedBox(height: 24),
                  Text(
                    AppInfo.name,
                    style: TextStyle(
                      color: ink,
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppInfo.tagline,
                    style: TextStyle(
                      color: ink.withValues(alpha: 0.75),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (_error == null)
                    const SizedBox.square(
                      dimension: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: GameColors.teal,
                      ),
                    )
                  else ...[
                    Text(
                      'Could not load the levels.',
                      style: TextStyle(color: ink),
                    ),
                    const SizedBox(height: 12),
                    GameButton(
                      label: 'Try again',
                      onPressed: () => unawaited(_boot()),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
