import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  // Private constructor to prevent instantiation
  AdManager._();

  /// Initialize the Google Mobile Ads SDK
  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  /// Get the correct Banner Ad Unit ID based on the platform.
  /// IMPORTANT: Replace these test IDs with your real AdMob IDs before publishing!
  static String get bannerAdUnitId {
    if (kDebugMode) {
      // Use test ads during development so your account doesn't get banned for false clicks
      if (Platform.isAndroid) {
        return 'ca-app-pub-3940256099942544/6300978111';
      } else if (Platform.isIOS) {
        return 'ca-app-pub-3940256099942544/2934735716';
      }
    } else {
      // Use REAL ads in production
      if (Platform.isAndroid) {
        return 'ca-app-pub-3215442685919458/5631223903'; 
      } else if (Platform.isIOS) {
        return 'YOUR_IOS_BANNER_AD_UNIT_ID'; 
      }
    }
    throw UnsupportedError('Unsupported platform');
  }

  /// Creates and loads a BannerAd. 
  /// Requires callbacks to update the UI when the ad loads or fails.
  static BannerAd loadBannerAd({
    required VoidCallback onAdLoaded,
    required void Function(LoadAdError) onAdFailed,
  }) {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => onAdLoaded(),
        onAdFailedToLoad: (ad, error) {
          debugPrint('AdManager: BannerAd failed to load: $error');
          ad.dispose(); // Important: Dispose of failed ads to free up memory
          onAdFailed(error);
        },
      ),
    )..load();
  }
}