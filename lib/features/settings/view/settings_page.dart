import 'package:arrow_mind/app/app_info.dart';
import 'package:arrow_mind/data/models/game_settings.dart';
import 'package:arrow_mind/features/settings/cubit/settings_cubit.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: MenuWidth(
        child: BlocBuilder<SettingsCubit, GameSettings>(
          builder: (context, s) => ListView(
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
                    onSelectionChanged: (v) => cubit.setTheme(v.single),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.privacy_tip_rounded),
                title: const Text('Privacy policy'),
                onTap: () => _showText(context, 'Privacy policy', _privacy),
              ),
              ListTile(
                leading: const Icon(Icons.description_rounded),
                title: const Text('Terms and conditions'),
                onTap: () => _showText(context, 'Terms and conditions', _terms),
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
    );
  }

  Future<void> _showText(BuildContext context, String title, String body) =>
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
}
