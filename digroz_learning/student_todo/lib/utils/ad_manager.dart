import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  AdManager._();

  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  static String get bannerAdUnitId {
    if (kDebugMode) {
      // Test Ad Unit IDs
      if (Platform.isAndroid) return 'ca-app-pub-3940256099942544/6300978111';
      if (Platform.isIOS) return 'ca-app-pub-3940256099942544/2934735716';
    } else {
      // Production Ad Unit IDs (Replace these before publishing)
      if (Platform.isAndroid) return 'ca-app-pub-3215442685919458/4562253038'; 
      if (Platform.isIOS) return 'YOUR_IOS_BANNER_AD_UNIT_ID'; 
    }
    throw UnsupportedError('Unsupported platform');
  }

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