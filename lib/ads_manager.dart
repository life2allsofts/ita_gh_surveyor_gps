import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';

class AdManager {
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-4334052584109954/3711544443'; // Real ID
    } else if (Platform.isIOS) {
      return 'ca-app-pub-4334052584109954/7691970296'; // Real ID
    }
    else {
      throw UnsupportedError('Unsupported platform');
    }
  }
  
  static BannerAd createBannerAd() {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: const BannerAdListener(),
    );
  }
}