import 'package:arrow_mind/app/app.dart';
import 'package:arrow_mind/data/key_value_store.dart';
import 'package:arrow_mind/data/level_repository.dart';
import 'package:arrow_mind/features/game/bloc/game_bloc.dart';
import 'package:arrow_mind/features/game/view/game_page.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/services/audio_service.dart';
import 'package:arrow_mind/services/haptics_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_pack.dart';

/// Every screen must fit from small phones to tablets, also at 200% text
/// (owner decision; T5.5). Overflows fail the test as layout exceptions.
void main() {
  const sizes = {
    'small phone': Size(320, 568),
    'phone': Size(360, 640),
    'tall phone': Size(412, 915),
    'tablet': Size(800, 1280),
  };

  Future<void> boot(WidgetTester tester, Size size, double textScale) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      App(
        store: InMemoryKeyValueStore(),
        levels: FakeLevelRepository(testPack()),
        haptics: FakeHapticsService(),
        audio: FakeAudioService(),
        ads: FakeAdsService(),
        splashDuration: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Drags the top screen's list until [finder] can be tapped. Settings
  /// is one tall card, so the stock scroll helpers stop too early.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 150 && finder.hitTestable().evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -80));
      await tester.pumpAndSettle();
    }
    expect(finder.hitTestable(), findsOneWidget);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('screen_back')));
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$name at ${scale}x text fits every screen', (tester) async {
        await boot(tester, size, scale);
        expect(find.byKey(const Key('home_play')), findsOneWidget);
        // Menus stay a readable column on wide screens.
        expect(
          tester.getSize(find.byKey(const Key('home_play'))).width,
          lessThanOrEqualTo(480),
        );

        await tester.ensureVisible(find.byKey(const Key('home_levels')));
        await tester.tap(find.byKey(const Key('home_levels')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('level_tile_1')), findsOneWidget);
        await back(tester);

        await tester.ensureVisible(find.byKey(const Key('home_daily')));
        await tester.tap(find.byKey(const Key('home_daily')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('daily_play')));
        await back(tester);

        await tester.tap(find.byKey(const Key('home_profile')));
        await tester.pumpAndSettle();
        await tester.pumpAndSettle();
        await reveal(tester, find.text('Time played'));
        await back(tester);

        await tester.tap(find.byKey(const Key('home_settings')));
        await tester.pumpAndSettle();
        await reveal(tester, find.byKey(const Key('settings_skins')));
        await tester.tap(find.byKey(const Key('settings_skins')));
        await tester.pumpAndSettle();
        await reveal(tester, find.byKey(const Key('skin_forest_buy')));
        await back(tester);
        await tester.scrollUntilVisible(find.text('Privacy policy'), 100);
        await back(tester);

        await tester.ensureVisible(find.byKey(const Key('home_play')));
        await tester.tap(find.byKey(const Key('home_play')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byKey(const Key('game_hint')), findsOneWidget);
        expect(find.byKey(const Key('tutorial_text')), findsOneWidget);

        // Win, then check the result dialog fits too.
        tester
            .element(find.byType(GameView))
            .read<GameBloc>()
            .add(const ArrowTapped(0));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byKey(const Key('result_next')), findsOneWidget);
      });
    }
  }
}
