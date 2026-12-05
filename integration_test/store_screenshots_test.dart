// Captures the Play Store screenshots and feature graphic on a device
// (T8.4). Run with scripts/store_screenshots.sh, which sets a 1080x1920
// screen (Play needs at most 2:1) and writes the files into docs/store.
import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:arrow_mind/app/app.dart';
import 'package:arrow_mind/app/app_info.dart';
import 'package:arrow_mind/app/theme.dart';
import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/level_repository.dart';
import 'package:arrow_mind/data/models/player_progress.dart';
import 'package:arrow_mind/data/progress_repository.dart';
import 'package:arrow_mind/features/daily/view/daily_page.dart';
import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/game/view/game_page.dart';
import 'package:arrow_mind/features/home/view/home_page.dart';
import 'package:arrow_mind/features/levels/view/level_select_page.dart';
import 'package:arrow_mind/features/settings/cubit/settings_cubit.dart';
import 'package:arrow_mind/features/skins/skin.dart';
import 'package:arrow_mind/features/skins/view/skins_page.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/services/audio_service.dart';
import 'package:arrow_mind/widgets/arrow_mind_logo.dart';
import 'package:arrow_mind/widgets/board_preview.dart';
import 'package:arrow_mind/widgets/game_ui/game_background.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester tester, [int ms = 900]) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('store screenshots', (tester) async {
    final library = await AssetLevelRepository(rootBundle).loadLibrary();
    final pack = library.packs.first;
    final today = DateTime.now();
    // A player some way in, so screens look lived-in.
    final store = InMemoryKeyValueStore();
    await ProgressRepository(store).save(
      PlayerProgress(
        bestStars: {
          for (final l in pack.levels.take(27)) l.id: l.number % 5 == 0 ? 2 : 3,
        },
        coins: 640,
        skins: const {'neon'},
        dailyWins: {
          for (var d = 1; d <= 4; d++)
            DailyChallenge.idFor(today.subtract(Duration(days: d))),
        },
      ),
    );
    await tester.pumpWidget(
      App(
        store: store,
        levels: AssetLevelRepository(rootBundle),
        audio: FakeAudioService(),
        ads: FakeAdsService(),
        splashDuration: Duration.zero,
      ),
    );
    await settle(tester, 2500);
    await binding.convertFlutterSurfaceToImage();
    await settle(tester, 300);
    NavigatorState nav() =>
        tester.state<NavigatorState>(find.byType(Navigator).first);

    Future<void> shot(String name) async {
      await settle(tester, 600);
      await binding.takeScreenshot(name);
    }

    Future<void> openLevel(int index) async {
      unawaited(GamePage.open(nav().context, pack: pack, index: index));
      await settle(tester, 1200);
    }

    Future<void> back() async {
      nav().pop();
      await settle(tester, 700);
    }

    await shot('01_home');

    // A dense late board.
    await openLevel(pack.levels.length - 6);
    await shot('02_expert_board');
    await back();

    // Hint glow on a mid board.
    await openLevel(30);
    tester
        .element(find.byType(GameView))
        .read<GameBloc>()
        .add(const HintRequested());
    await settle(tester, 350);
    await binding.takeScreenshot('03_hint');
    await back();

    nav().push(
      MaterialPageRoute<void>(builder: (_) => const LevelSelectPage()),
    );
    await shot('04_levels');
    await back();

    nav().push(
      MaterialPageRoute<void>(builder: (_) => DailyPage(today: today)),
    );
    await shot('05_daily');
    await back();

    nav().push(MaterialPageRoute<void>(builder: (_) => const SkinsPage()));
    await shot('06_themes');
    await back();

    // The same game in another theme, won.
    unawaited(
      tester
          .element(find.byType(HomePage))
          .read<SettingsCubit>()
          .setSkin(Skin.neon),
    );
    await settle(tester, 500);
    await openLevel(27);
    final bloc = tester.element(find.byType(GameView)).read<GameBloc>();
    for (final a in Solver.solve(pack.levels[27].board).sequence) {
      bloc.add(ArrowTapped(a.id));
      await settle(tester, 150);
    }
    await settle(tester, 1500);
    await shot('07_win_neon');
  });

  testWidgets('feature graphic', (tester) async {
    final library = await AssetLevelRepository(rootBundle).loadLibrary();
    final board = library.packs.first.levels[60].board;
    final key = GlobalKey();
    // Rendered at 400 x 195.3 logical px, saved at 1024 x 500.
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.dark),
        home: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: SizedBox(
              width: 400,
              height: 400 * 500 / 1024,
              // Material gives the text its theme font and style.
              child: Material(
                type: MaterialType.transparency,
                child: GameBackground(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        const ArrowMindLogo(size: 74),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppInfo.name,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  AppInfo.tagline,
                                  style: TextStyle(
                                    color: Color(0xCCFFFFFF),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        BoardPreview(board: board),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await settle(tester, 500);
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1024 / 400);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    expect(image.width, 1024);
    expect(image.height, 500);
    // Merge: the screenshots travel in reportData too.
    binding.reportData = {
      ...?binding.reportData,
      'feature_graphic': base64Encode(png!.buffer.asUint8List()),
    };
  });
}
