import 'package:arrow_mind/app/app_info.dart';
import 'package:arrow_mind/data/models/game_settings.dart';
import 'package:arrow_mind/features/settings/cubit/settings_cubit.dart';
import 'package:arrow_mind/features/skins/view/skins_page.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/services/analytics_service.dart';
import 'package:arrow_mind/services/link_service.dart';
import 'package:arrow_mind/widgets/game_ui/game_button.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:arrow_mind/widgets/game_ui/game_panel.dart';
import 'package:arrow_mind/widgets/game_ui/game_screen.dart';
import 'package:arrow_mind/widgets/menu_width.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Audio, vibration, theme, legal and version (BRD 4.13).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  // Shown when no browser opens the hosted pages; keep in step with
  // site/privacy.html and site/terms.html.
  static const _privacy =
      'ArrowMind needs no account. Your progress and settings are stored '
      'only on this device. The game shows ads from Google AdMob, which may '
      'use your device advertising ID and IP address to show and measure '
      'ads; where the law requires it, we ask for your consent first and '
      'you can change it under "Ad privacy choices". Full policy: '
      'macdipu.github.io/arrow_mind/privacy.html';

  static const _terms =
      'ArrowMind is provided for personal entertainment. Coins and hints are '
      'in-game items with no real-money value and cannot be exchanged. '
      'Watching ads is always optional. Full terms: '
      'macdipu.github.io/arrow_mind/terms.html';

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final (face, edge) = GameColors.surface(context);
    final ink = GameColors.onSurface(context);
    // Settings rows sit on one raised card, like an in-game options panel.
    return GameScreen(
      title: 'Settings',
      child: MenuWidth(
        child: BlocBuilder<SettingsCubit, GameSettings>(
          builder: (context, s) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: edge,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Material(
                    color: face,
                    borderRadius: BorderRadius.circular(24),
                    clipBehavior: Clip.antiAlias,
                    child: ListTileTheme(
                      textColor: ink,
                      iconColor: ink,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          children: [
                            SwitchListTile(
                              key: const Key('settings_music'),
                              secondary: const Icon(Icons.music_note_rounded),
                              title: const Text('Music'),
                              value: s.music,
                              onChanged: (on) => cubit.setMusic(on: on),
                            ),
                            SwitchListTile(
                              key: const Key('settings_sound'),
                              secondary: const Icon(Icons.volume_up_rounded),
                              title: const Text('Sound effects'),
                              value: s.sound,
                              onChanged: (on) => cubit.setSound(on: on),
                            ),
                            SwitchListTile(
                              key: const Key('settings_vibration'),
                              secondary: const Icon(Icons.vibration_rounded),
                              title: const Text('Vibration'),
                              value: s.vibration,
                              onChanged: (on) => cubit.setVibration(on: on),
                            ),
                            if (context.read<AnalyticsService>().collects)
                              SwitchListTile(
                                key: const Key('settings_analytics'),
                                secondary: const Icon(Icons.insights_rounded),
                                title: const Text('Share usage statistics'),
                                subtitle: const Text(
                                  'Anonymous level results that help tune '
                                  'difficulty. No personal data.',
                                ),
                                value: s.analytics,
                                onChanged: (on) => cubit.setAnalytics(on: on),
                              ),
                            ListTile(
                              key: const Key('settings_mode'),
                              leading: const Icon(Icons.favorite_rounded),
                              title: const Text('Difficulty'),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        for (final m in PlayMode.values)
                                          ChoiceChip(
                                            key: Key('mode_${m.name}'),
                                            label: Text(_modeName(m)),
                                            selected: s.mode == m,
                                            onSelected: (_) => cubit.setMode(m),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _modeHelp(s.mode),
                                      key: const Key('settings_mode_help'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ListTile(
                              leading: const Icon(Icons.palette_rounded),
                              title: const Text('Theme'),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: SegmentedButton<ThemeChoice>(
                                  segments: const [
                                    ButtonSegment(
                                      value: ThemeChoice.system,
                                      label: Text('Auto'),
                                    ),
                                    ButtonSegment(
                                      value: ThemeChoice.light,
                                      label: Text('Light'),
                                    ),
                                    ButtonSegment(
                                      value: ThemeChoice.dark,
                                      label: Text('Dark'),
                                    ),
                                  ],
                                  selected: {s.theme},
                                  onSelectionChanged: (v) =>
                                      cubit.setTheme(v.single),
                                ),
                              ),
                            ),
                            ListTile(
                              key: const Key('settings_skins'),
                              leading: const Icon(Icons.brush_rounded),
                              title: const Text('Board themes'),
                              subtitle: Text(s.skin.label),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SkinsPage(),
                                ),
                              ),
                            ),
                            const Divider(),
                            ListTile(
                              leading: const Icon(Icons.privacy_tip_rounded),
                              title: const Text('Privacy policy'),
                              onTap: () => _openOrShow(
                                context,
                                AppInfo.privacyUrl,
                                'Privacy policy',
                                _privacy,
                              ),
                            ),
                            ListTile(
                              leading: const Icon(Icons.description_rounded),
                              title: const Text('Terms and conditions'),
                              onTap: () => _openOrShow(
                                context,
                                AppInfo.termsUrl,
                                'Terms and conditions',
                                _terms,
                              ),
                            ),
                            if (context
                                .read<AdsService>()
                                .privacyOptionsRequired)
                              ListTile(
                                key: const Key('settings_ad_privacy'),
                                leading: const Icon(Icons.shield_rounded),
                                title: const Text('Ad privacy choices'),
                                onTap: () => context
                                    .read<AdsService>()
                                    .showPrivacyOptions(),
                              ),
                            const ListTile(
                              leading: Icon(Icons.info_rounded),
                              title: Text('Version'),
                              trailing: Text(AppInfo.version),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Opens the hosted page; falls back to the short in-app text offline
  /// or when no browser is installed.
  Future<void> _openOrShow(
    BuildContext context,
    Uri url,
    String title,
    String body,
  ) async {
    if (await context.read<LinkService>().open(url)) return;
    if (context.mounted) await _showText(context, title, body);
  }

  Future<void> _showText(BuildContext context, String title, String body) =>
      showDialog<void>(
        context: context,
        builder: (context) => GamePanel(
          title: title,
          children: [
            Text(
              body,
              textAlign: TextAlign.start,
              style: const TextStyle(fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 20),
            GameButton(
              label: 'Close',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      );
}

String _modeName(PlayMode m) => switch (m) {
  PlayMode.easy => 'Easy',
  PlayMode.normal => 'Normal',
  PlayMode.hard => 'Hard',
  PlayMode.expert => 'Expert',
};

String _modeHelp(PlayMode m) {
  final r = m.rules;
  final hearts = '${r.maxLives} ${r.maxLives == 1 ? 'heart' : 'hearts'}';
  final undos = switch (r.undoLimit) {
    < 0 => 'unlimited undos',
    0 => 'no undos',
    1 => '1 undo',
    final n => '$n undos',
  };
  return '$hearts, $undos. Stars count in every mode; tutorials stay '
      'relaxed. Applies to the next level you start.';
}
