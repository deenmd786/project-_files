import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  // Private constructor
  AdManager._();

  /// Initialize the SDK (Call this once in main.dart)
  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  /// Get the correct Banner Ad Unit ID based on the platform and debug mode.
  static String get bannerAdUnitId {
    if (kDebugMode) {
      if (Platform.isAndroid) {
        return 'ca-app-pub-3940256099942544/6300978111'; // Google Test ID
      } else if (Platform.isIOS) {
        return 'ca-app-pub-3940256099942544/2934735716'; // Google Test ID
      }
    } else {
      if (Platform.isAndroid) {
        return 'ca-app-pub-3215442685919458/4624052541'; // Your Real Android ID
      } else if (Platform.isIOS) {
        return 'YOUR_REAL_IOS_BANNER_ID'; 
      }
    }
    throw UnsupportedError('Unsupported platform');
  }

  /// Creates and loads a BannerAd. 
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
          ad.dispose(); 
          onAdFailed(error);
        },
      ),
    )..load();
  }
}