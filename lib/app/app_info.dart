/// Shown in Settings. Kept equal to pubspec.yaml `version` by
/// test/app/app_info_test.dart.
abstract final class AppInfo {
  static const name = 'ArrowMind';
  static const tagline = 'Think Smart. Clear the Grid.';
  static const version = '1.0.0+1';

  /// Hosted on GitHub Pages from `site/` (T8.2).
  static const siteUrl = 'https://macdipu.github.io/arrow_mind';
  static final Uri privacyUrl = Uri.parse('$siteUrl/privacy.html');
  static final Uri termsUrl = Uri.parse('$siteUrl/terms.html');
}
