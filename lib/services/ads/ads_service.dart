import 'package:material_ui/material_ui.dart';

/// Ads behind an interface (ADR-0005). Rewarded ads are always opt-in and
/// pay out only when the SDK reports the reward was earned.
abstract interface class AdsService {
  /// Consent flow, then SDK start and the first rewarded preload.
  Future<void> init();

  /// True when a rewarded ad is loaded and can be shown now.
  bool get rewardedReady;

  /// Shows a rewarded ad. Completes true only if the reward was earned;
  /// closing early, no fill or no consent all give false.
  Future<bool> showRewarded();

  /// Banner for menu screens; never used on the game screen.
  Widget banner();

  /// True where consent rules (e.g. GDPR) require a way to change the ad
  /// consent choice later; Settings then shows "Ad privacy choices".
  bool get privacyOptionsRequired;

  /// Opens the consent form so the player can change their choice.
  Future<void> showPrivacyOptions();
}

/// Test double: [nextReward] decides what [showRewarded] returns.
class FakeAdsService implements AdsService {
  FakeAdsService({
    this.nextReward = true,
    this.rewardedReady = true,
    this.privacyOptionsRequired = false,
  });

  bool nextReward;
  int shown = 0;
  int privacyShown = 0;

  @override
  bool privacyOptionsRequired;

  @override
  bool rewardedReady;

  @override
  Future<void> init() async {}

  @override
  Future<bool> showRewarded() async {
    shown++;
    return nextReward;
  }

  @override
  Widget banner() => const SizedBox.shrink(key: Key('fake_banner'));

  @override
  Future<void> showPrivacyOptions() async => privacyShown++;
}
