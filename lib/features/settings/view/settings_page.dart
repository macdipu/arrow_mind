import 'package:arrow_mind/app/app_info.dart';
import 'package:arrow_mind/data/models/game_settings.dart';
import 'package:arrow_mind/features/settings/cubit/settings_cubit.dart';
import 'package:arrow_mind/widgets/game_ui/game_button.dart';
import 'package:arrow_mind/widgets/game_ui/game_colors.dart';
import 'package:arrow_mind/widgets/game_ui/game_panel.dart';
import 'package:arrow_mind/widgets/game_ui/game_screen.dart';
import 'package:arrow_mind/widgets/menu_width.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Audio, vibration, theme, legal and version (BRD 4.13).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _privacy =
      'ArrowMind works fully offline. Your progress and settings are stored '
      'only on this device. The game collects no personal data and needs no '
      'account.';

  static const _terms =
      'ArrowMind is provided for personal entertainment. Coins and hints are '
      'in-game items with no real-money value and cannot be exchanged.';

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
                            const Divider(),
                            ListTile(
                              leading: const Icon(Icons.privacy_tip_rounded),
                              title: const Text('Privacy policy'),
                              onTap: () => _showText(
                                context,
                                'Privacy policy',
                                _privacy,
                              ),
                            ),
                            ListTile(
                              leading: const Icon(Icons.description_rounded),
                              title: const Text('Terms and conditions'),
                              onTap: () => _showText(
                                context,
                                'Terms and conditions',
                                _terms,
                              ),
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
