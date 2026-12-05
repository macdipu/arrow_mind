# Release guide (T8.1)

## One-time: upload key
1. Create the upload keystore **outside the repo** and back it up:
   `keytool -genkey -v -keystore C:/Users/you/keys/arrow_mind_upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Copy `android/key.properties.example` to `android/key.properties` (git-ignored) and fill in the keystore path, passwords and the real AdMob **app** id.
3. Copy `config/dev.json` to `config/prod.json` (git-ignored) and put the real AdMob **ad unit** ids in it.
4. In Play Console, use Play App Signing; this keystore is only the upload key.

Without `key.properties`, release builds fall back to debug signing so `flutter run --release` works locally. Play rejects those bundles, so nothing can ship that way.

## Every release
1. Bump `version:` in `pubspec.yaml` (`x.y.z+build`; build number always goes up) and the same string in `AppInfo.version` (`test/app/app_info_test.dart` enforces the match).
   - patch: fixes; minor: new levels or features; major: save-format breaks (avoid).
2. `bash scripts/build_release.sh` runs every check, refuses Google test ids, and builds the AAB with obfuscation.
3. Keep `build/symbols/` for that version (crash de-obfuscation).
4. Test the AAB on a device: `bundletool build-apks --connected-device` then `install-apks`, or upload to the internal track.

## Code shrinking
Flutter release builds run R8 by default. The plugins in use (google_mobile_ads, UMP, flame_audio, url_launcher, shared_preferences) ship their own consumer rules; no extra `proguard-rules.pro` is needed today. If a release build crashes with `ClassNotFoundException`, add a keep rule in `android/app/proguard-rules.pro` and reference it from `build.gradle.kts`.
