import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:gravity_ball/core/utils/ad_helper.dart';

import 'ad_state.dart';
import 'consent_cubit.dart';
import 'consent_state.dart';

class AdCubit extends Cubit<AdState> {
  final ConsentCubit consentCubit;
  late final StreamSubscription _consentSubscription;

  bool _isInterstitialLoading = false;
  DateTime? _lastRetryAdShown;
  DateTime? _lastNextLevelAdShown;

  final Duration _retryCooldown = const Duration(minutes: 30);
  final Duration _nextLevelCooldown = const Duration(seconds: 70);

  AdCubit({required this.consentCubit}) : super(const AdLoaded()) {
    _initializeAndLoad();

    _consentSubscription = consentCubit.stream.listen((consentState) {
      if (consentState is ConsentDetermined) {
        reloadAllAds();
      }
    });
  }

  AdRequest get _adRequest {
    return AdRequest(nonPersonalizedAds: !consentCubit.isConsentGiven);
  }

  bool get _canShowRetryAd {
    if (_lastRetryAdShown == null) return true;
    return DateTime.now().difference(_lastRetryAdShown!) >= _retryCooldown;
  }

  bool get _canShowNextLevelAd {
    if (_lastNextLevelAdShown == null) return true;
    return DateTime.now().difference(_lastNextLevelAdShown!) >= _nextLevelCooldown;
  }

  Future<void> _initializeAndLoad() async {
    try {
      if (consentCubit.state is! ConsentDetermined) {
        await consentCubit.initializeConsent();
      }

      await MobileAds.instance.updateRequestConfiguration(RequestConfiguration(maxAdContentRating: MaxAdContentRating.g, testDeviceIds: []));

      await MobileAds.instance.initialize();
      _loadInitialAds();
    } catch (e) {
      debugPrint("Error during AdCubit initialization: $e");
    }
  }

  void _loadInitialAds() {
    _loadBannerAd();
    _loadInterstitialAd();
    _loadRewardedAd();
  }

  void reloadAllAds() {
    if (state is AdLoaded) {
      final currentState = state as AdLoaded;
      currentState.bannerAd?.dispose();
      currentState.interstitialAd?.dispose();
      currentState.rewardedAd?.dispose();
    }

    emit(const AdLoaded());

    _loadBannerAd();
    _loadInterstitialAd();
    _loadRewardedAd();
  }

  @override
  Future<void> close() {
    _consentSubscription.cancel();
    if (state is AdLoaded) {
      final currentState = state as AdLoaded;
      currentState.bannerAd?.dispose();
      currentState.interstitialAd?.dispose();
      currentState.rewardedAd?.dispose();
    }
    return super.close();
  }

  void _loadBannerAd() {
    final bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: _adRequest,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (state is AdLoaded) {
            emit((state as AdLoaded).copyWith(bannerAd: ad as BannerAd, isBannerAdLoaded: true));
          }
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint("Banner Ad failed to load: ${error.message}");
          ad.dispose();
          if (state is AdLoaded) {
            emit((state as AdLoaded).copyWith(isBannerAdLoaded: false));
          }
          Future.delayed(const Duration(seconds: 30), _loadBannerAd);
        },
      ),
    );
    bannerAd.load();
  }

  void _loadInterstitialAd() {
    if (_isInterstitialLoading) return;
    _isInterstitialLoading = true;

    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: _adRequest,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _isInterstitialLoading = false;

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              debugPrint("Interstitial Ad failed to show: ${error.message}");
              ad.dispose();
              _loadInterstitialAd();
            },
          );

          if (state is AdLoaded) {
            emit((state as AdLoaded).copyWith(interstitialAd: ad, isInterstitialAdLoaded: true));
          }
        },
        onAdFailedToLoad: (error) {
          debugPrint("Interstitial Ad failed to load: ${error.message}");
          _isInterstitialLoading = false;
          Future.delayed(const Duration(seconds: 30), _loadInterstitialAd);
        },
      ),
    );
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: AdHelper.rewardedAdUnitId,
      request: _adRequest,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (state is AdLoaded) {
            emit((state as AdLoaded).copyWith(rewardedAd: ad, isRewardedAdLoaded: true));
          }
        },
        onAdFailedToLoad: (error) {
          debugPrint("Rewarded Ad failed to load: ${error.message}");
          if (state is AdLoaded) {
            emit((state as AdLoaded).copyWith(isRewardedAdLoaded: false));
          }
          Future.delayed(const Duration(seconds: 30), _loadRewardedAd);
        },
      ),
    );
  }

  void showRetryInterstitial({void Function()? onClosed}) {
    if (!_canShowRetryAd) {
      onClosed?.call();
      return;
    }

    if (state is AdLoaded) {
      final st = state as AdLoaded;
      if (st.isInterstitialAdLoaded && st.interstitialAd != null) {
        _showActualAd(st.interstitialAd!, onClosed, isRetry: true);
        return;
      }
    }
    onClosed?.call(); // Bypass gracefully if not loaded
  }

  void showNextLevelInterstitial({void Function()? onClosed}) {
    if (!_canShowNextLevelAd) {
      onClosed?.call();
      return;
    }

    if (state is AdLoaded) {
      final st = state as AdLoaded;
      if (st.isInterstitialAdLoaded && st.interstitialAd != null) {
        _showActualAd(st.interstitialAd!, onClosed, isRetry: false);
        return;
      }
    }
    onClosed?.call();
  }

  void _showActualAd(InterstitialAd ad, void Function()? onClosed, {required bool isRetry}) {
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (adRef) {
        if (isRetry) {
          _lastRetryAdShown = DateTime.now();
        } else {
          _lastNextLevelAdShown = DateTime.now();
        }
        adRef.dispose();
        _loadInterstitialAd();
        onClosed?.call();
      },
      onAdFailedToShowFullScreenContent: (adRef, error) {
        adRef.dispose();
        _loadInterstitialAd();
        onClosed?.call();
      },
    );

    try {
      ad.show();
      if (state is AdLoaded) {
        emit((state as AdLoaded).copyWith(interstitialAd: null, isInterstitialAdLoaded: false));
      }
    } catch (e) {
      debugPrint("Exception showing interstitial ad: $e");
      ad.dispose();
      _loadInterstitialAd();
      onClosed?.call();
    }
  }

  void showRewardedAd({required void Function() onRewardEarned, void Function()? onAdDismissed, void Function()? onAdFailed}) {
    if (state is! AdLoaded) {
      onAdFailed?.call();
      return;
    }

    final st = state as AdLoaded;

    if (st.rewardedAd == null || !st.isRewardedAdLoaded) {
      onAdFailed?.call();
      return;
    }

    st.rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadRewardedAd();
        onAdDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _loadRewardedAd();
        onAdFailed?.call();
      },
    );

    try {
      st.rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          onRewardEarned();
        },
      );
      emit(st.copyWith(rewardedAd: null, isRewardedAdLoaded: false));
    } catch (e) {
      debugPrint("Exception showing rewarded ad: $e");
      st.rewardedAd?.dispose();
      _loadRewardedAd();
      onAdFailed?.call();
    }
  }
}
