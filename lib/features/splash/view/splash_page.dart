import 'dart:async';

import 'package:arrow_mind/app/app_info.dart';
import 'package:arrow_mind/features/home/view/home_page.dart';
import 'package:arrow_mind/features/levels/cubit/level_pack_cubit.dart';
import 'package:arrow_mind/features/progress/cubit/progress_cubit.dart';
import 'package:arrow_mind/features/settings/cubit/settings_cubit.dart';
import 'package:arrow_mind/widgets/arrow_mind_logo.dart';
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
    context.read<SettingsCubit>().load();
    try {
      await Future.wait([
        context.read<LevelPackCubit>().load(),
        Future<void>.delayed(widget.minDuration),
      ]);
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const HomePage(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ArrowMindLogo(size: 120),
            const SizedBox(height: 24),
            Text(AppInfo.name, style: text.displaySmall),
            const SizedBox(height: 8),
            Text(AppInfo.tagline, style: text.titleMedium),
            const SizedBox(height: 32),
            if (_error == null)
              const SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              )
            else ...[
              const Text('Could not load the levels.'),
              TextButton(onPressed: _boot, child: const Text('Try again')),
            ],
          ],
        ),
      ),
    );
  }
}
