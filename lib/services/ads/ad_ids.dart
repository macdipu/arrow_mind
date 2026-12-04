/// Ad unit ids come from --dart-define. Defaults are Google's published
/// test ids, so a build without config can never show real ads (CLAUDE.md
/// §5). Real ids live only in the git-ignored config/prod.json.
abstract final class AdIds {
  static const rewarded = String.fromEnvironment(
    'ADMOB_REWARDED_ID',
    defaultValue: 'ca-app-pub-3940256099942544/5224354917',
  );

  static const banner = String.fromEnvironment(
    'ADMOB_BANNER_ID',
    defaultValue: 'ca-app-pub-3940256099942544/9214589741',
  );
}
