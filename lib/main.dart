import 'package:arrow_mind/app/app.dart';
import 'package:arrow_mind/data/level_repository.dart';
import 'package:arrow_mind/data/shared_preferences_store.dart';
import 'package:arrow_mind/services/ads/google_ads_service.dart';
import 'package:arrow_mind/services/audio_service.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  runApp(
    App(
      store: SharedPreferencesStore(prefs),
      levels: AssetLevelRepository(rootBundle),
      audio: FlameAudioService(),
      ads: GoogleAdsService(),
    ),
  );
}
