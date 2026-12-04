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
}

/// Test double: [nextReward] decides what [showRewarded] returns.
class FakeAdsService implements AdsService {
  FakeAdsService({this.nextReward = true, this.rewardedReady = true});

  bool nextReward;
  int shown = 0;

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
}
