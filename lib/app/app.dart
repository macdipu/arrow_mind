import 'dart:async';

import 'package:arrow_mind/app/app_info.dart';
import 'package:arrow_mind/app/theme.dart';
import 'package:arrow_mind/data/active_game_repository.dart';
import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/level_repository.dart';
import 'package:arrow_mind/data/models/game_settings.dart';
import 'package:arrow_mind/data/progress_repository.dart';
import 'package:arrow_mind/data/settings_repository.dart';
import 'package:arrow_mind/data/stats_repository.dart';
import 'package:arrow_mind/features/game/cubit/active_game_cubit.dart';
import 'package:arrow_mind/features/levels/cubit/level_pack_cubit.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/settings/cubit/settings_cubit.dart';
import 'package:arrow_mind/features/skins/skin.dart';
import 'package:arrow_mind/features/splash/view/splash_page.dart';
import 'package:arrow_mind/features/stats/cubit/stats_cubit.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/services/analytics_service.dart';
import 'package:arrow_mind/services/audio_service.dart';
import 'package:arrow_mind/services/haptics_service.dart';
import 'package:arrow_mind/services/link_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget. Services come in from main() so tests pass fakes and never
/// touch real ads or audio.
class App extends StatelessWidget {
  const App({
    required this.store,
    required this.levels,
    required this.audio,
    required this.ads,
    this.haptics = const DeviceHapticsService(),
    this.links = const DeviceLinkService(),
    this.analytics = const NoAnalyticsService(),
    this.splashDuration = const Duration(milliseconds: 900),
    super.key,
  });

  final KeyValueStore store;
  final LevelRepository levels;
  final AudioService audio;
  final AdsService ads;
  final HapticsService haptics;
  final LinkService links;
  final AnalyticsService analytics;
  final Duration splashDuration;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<HapticsService>.value(value: haptics),
        RepositoryProvider<AudioService>.value(value: audio),
        RepositoryProvider<AdsService>.value(value: ads),
        RepositoryProvider<LinkService>.value(value: links),
        RepositoryProvider<AnalyticsService>.value(value: analytics),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ProgressCubit(ProgressRepository(store))),
          BlocProvider(create: (_) => SettingsCubit(SettingsRepository(store))),
          BlocProvider(create: (_) => LevelPackCubit(levels)),
          BlocProvider(create: (_) => StatsCubit(StatsRepository(store))),
          BlocProvider(
            create: (_) => ActiveGameCubit(ActiveGameRepository(store)),
          ),
        ],
        // Switches in Settings take effect immediately.
        child: BlocListener<SettingsCubit, GameSettings>(
          listenWhen: (a, b) => a.music != b.music || a.sound != b.sound,
          listener: (_, s) =>
              unawaited(audio.configure(music: s.music, sound: s.sound)),
          child: BlocSelector<SettingsCubit, GameSettings, (ThemeChoice, Skin)>(
            selector: (s) => (s.theme, s.skin),
            builder: (context, look) => MaterialApp(
              title: AppInfo.name,
              debugShowCheckedModeBanner: false,
              theme: buildTheme(Brightness.light, skin: look.$2),
              darkTheme: buildTheme(Brightness.dark, skin: look.$2),
              themeMode: switch (look.$1) {
                ThemeChoice.system => ThemeMode.system,
                ThemeChoice.light => ThemeMode.light,
                ThemeChoice.dark => ThemeMode.dark,
              },
              // Every skin has a saturated background: white status bar.
              builder: (context, child) =>
                  AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle.light,
                    child: child!,
                  ),
              home: SplashPage(minDuration: splashDuration),
            ),
          ),
        ),
      ),
    );
  }
}
