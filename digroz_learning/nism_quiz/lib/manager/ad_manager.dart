import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  // --- Test Ad Unit IDs ---
  static String get appOpenAdUnitId => 'ca-app-pub-3215442685919458/6406832108';
  static String get bannerAdUnitId => 'ca-app-pub-3215442685919458/8025138323';
  static String get interstitialAdUnitId => 'ca-app-pub-3215442685919458/1216564698';

  // ==========================================
  // APP OPEN AD LOGIC
  // ==========================================
  static AppOpenAd? _appOpenAd;
  static bool _isShowingAppOpenAd = false;

  static void loadAppOpenAd() {
    AppOpenAd.load(
      adUnitId: appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
        },
        onAdFailedToLoad: (error) {
          print('AppOpenAd failed to load: $error');
        },
      ),
    );
  }

  static void showAppOpenAdIfAvailable() {
    if (_appOpenAd == null || _isShowingAppOpenAd) {
      loadAppOpenAd();
      return;
    }
    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) => _isShowingAppOpenAd = true,
      onAdDismissedFullScreenContent: (ad) {
        _isShowingAppOpenAd = false;
        ad.dispose();
        _appOpenAd = null;
        loadAppOpenAd(); // Load the next one
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _isShowingAppOpenAd = false;
        ad.dispose();
        _appOpenAd = null;
      },
    );
    _appOpenAd!.show();
  }

  // ==========================================
  // INTERSTITIAL AD LOGIC (For Quiz Results)
  // ==========================================
  static InterstitialAd? _interstitialAd;

  static void loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => print('InterstitialAd failed to load: $error'),
      ),
    );
  }

  static void showInterstitialAd({required VoidCallback onAdClosed}) {
    if (_interstitialAd == null) {
      onAdClosed(); // If ad isn't loaded, don't make the user wait
      return;
    }
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        loadInterstitialAd(); // Reload for the next quiz
        onAdClosed(); // Proceed to the results screen
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitialAd = null;
        onAdClosed(); // Proceed even if it fails
      },
    );
    _interstitialAd!.show();
  }
}