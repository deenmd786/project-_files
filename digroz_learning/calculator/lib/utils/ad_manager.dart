import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  // Private constructor to prevent instantiation
  AdManager._();

  /// Initialize the Google Mobile Ads SDK (Call this in main.dart)
  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  /// Get the correct Banner Ad Unit ID based on the platform and build mode.
  static String get bannerAdUnitId {
    if (kDebugMode) {
      // 🟢 SAFE DEVELOPMENT MODE: Google's Official Test IDs
      if (Platform.isAndroid) {
        return 'ca-app-pub-3940256099942544/6300978111'; 
      } else if (Platform.isIOS) {
        return 'ca-app-pub-3940256099942544/2934735716'; 
      }
    } else {
      // 🔴 PRODUCTION MODE: Your Real AdMob IDs
      if (Platform.isAndroid) {
        // Your real Android Ad Unit ID
        return 'ca-app-pub-3215442685919458/5631223903'; 
      } else if (Platform.isIOS) {
        // Replace this when you register an iOS app in AdMob
        return 'YOUR_REAL_IOS_BANNER_ID'; 
      }
    }
    throw UnsupportedError('Unsupported platform for Ads');
  }

  /// Creates and loads a BannerAd. 
  /// Requires callbacks to safely update your UI when the ad finishes loading.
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