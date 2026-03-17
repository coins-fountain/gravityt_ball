import 'package:google_mobile_ads/google_mobile_ads.dart';

abstract class AdState {
  const AdState();
}

class AdInitial extends AdState {}

class AdLoaded extends AdState {
  final BannerAd? bannerAd;
  final bool isBannerAdLoaded;

  final InterstitialAd? interstitialAd;
  final bool isInterstitialAdLoaded;

  final RewardedAd? rewardedAd;
  final bool isRewardedAdLoaded;

  const AdLoaded({
    this.bannerAd,
    this.isBannerAdLoaded = false,
    this.interstitialAd,
    this.isInterstitialAdLoaded = false,
    this.rewardedAd,
    this.isRewardedAdLoaded = false,
  });

  AdLoaded copyWith({
    BannerAd? bannerAd,
    bool? isBannerAdLoaded,
    InterstitialAd? interstitialAd,
    bool? isInterstitialAdLoaded,
    RewardedAd? rewardedAd,
    bool? isRewardedAdLoaded,
  }) {
    return AdLoaded(
      bannerAd: bannerAd ?? this.bannerAd,
      isBannerAdLoaded: isBannerAdLoaded ?? this.isBannerAdLoaded,
      interstitialAd: interstitialAd ?? this.interstitialAd,
      isInterstitialAdLoaded: isInterstitialAdLoaded ?? this.isInterstitialAdLoaded,
      rewardedAd: rewardedAd ?? this.rewardedAd,
      isRewardedAdLoaded: isRewardedAdLoaded ?? this.isRewardedAdLoaded,
    );
  }
}
