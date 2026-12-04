import 'dart:async';

import 'package:arrow_mind/services/ads/ad_ids.dart';
import 'package:arrow_mind/services/ads/ads_service.dart';
import 'package:arrow_mind/services/ads/banner_ad_view.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

/// AdMob implementation (ADR-0005). Every failure path degrades to "no ad",
/// never to a crash or a blocked level.
class GoogleAdsService implements AdsService {
  RewardedAd? _rewarded;
  bool _canRequest = false;
  bool _loading = false;
  bool _privacyRequired = false;

  @override
  bool get privacyOptionsRequired => _privacyRequired;

  @override
  bool get rewardedReady => _rewarded != null;

  @override
  Future<void> init() async {
    final consent = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired(
        (_) => consent.complete(),
      ),
      (_) => consent.complete(),
    );
    await consent.future.timeout(const Duration(seconds: 10), onTimeout: () {});
    _canRequest = await ConsentInformation.instance.canRequestAds();
    _privacyRequired =
        await ConsentInformation.instance
            .getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
    if (!_canRequest) return;
    await MobileAds.instance.initialize();
    _loadRewarded();
  }

  void _loadRewarded() {
    if (!_canRequest || _loading || _rewarded != null) return;
    _loading = true;
    unawaited(
      RewardedAd.load(
        adUnitId: AdIds.rewarded,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _loading = false;
            _rewarded = ad;
          },
          onAdFailedToLoad: (_) => _loading = false,
        ),
      ),
    );
  }

  @override
  Future<bool> showRewarded() async {
    final ad = _rewarded;
    if (ad == null) {
      _loadRewarded();
      return false;
    }
    _rewarded = null;
    final done = Completer<bool>();
    var earned = false;
    void finish(Ad ad) {
      ad.dispose();
      if (!done.isCompleted) done.complete(earned);
      _loadRewarded();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: finish,
      onAdFailedToShowFullScreenContent: (ad, _) => finish(ad),
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return await done.future;
  }

  @override
  Future<void> showPrivacyOptions() async {
    final done = Completer<void>();
    await ConsentForm.showPrivacyOptionsForm((_) => done.complete());
    await done.future;
    _canRequest = await ConsentInformation.instance.canRequestAds();
  }

  @override
  Widget banner() => _canRequest
      ? const BannerAdView(adUnitId: AdIds.banner)
      : const SizedBox.shrink();
}
