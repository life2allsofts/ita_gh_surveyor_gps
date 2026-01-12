import 'dart:ui';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';

class NavigationAdService {
  // Singleton pattern
  static final NavigationAdService _instance = NavigationAdService._internal();
  factory NavigationAdService() => _instance;
  NavigationAdService._internal();

  // Ad instances
  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;

  // States
  bool _isInterstitialLoaded = false;
  int _useCount = 0;
  DateTime? _lastAdTime;

  // Configuration
  static const String _bannerAdIdAndroid =
      'ca-app-pub-4334052584109954/3711544443';
  static const String _bannerAdIdIOS = 'ca-app-pub-4334052584109954/7691970296';
  static const String _interstitialAdId =
      'ca-app-pub-4334052584109954/2942455509';

  // ==================== PUBLIC METHODS ====================

  Future<BannerAd?> loadBannerAd({
    required void Function(bool) onBannerLoaded,
  }) async {
    final adUnitId = Platform.isAndroid ? _bannerAdIdAndroid : _bannerAdIdIOS;

    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          onBannerLoaded(true);
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          print('Banner ad failed to load: $error');
          ad.dispose();
          // Retry after 30 seconds
          Future.delayed(const Duration(seconds: 30), () {
            loadBannerAd(onBannerLoaded: onBannerLoaded);
          });
        },
      ),
    )..load();

    return _bannerAd;
  }

  // NEW METHOD: Create banner ad for PointListDialog
  Future<BannerAd?> createBannerAd({
    VoidCallback? onAdLoaded,
    Function(LoadAdError)? onAdFailedToLoad,
  }) async {
    final adUnitId = Platform.isAndroid ? _bannerAdIdAndroid : _bannerAdIdIOS;

    final bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          onAdLoaded?.call();
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          print('PointListDialog Banner ad failed to load: $error');
          ad.dispose();
          onAdFailedToLoad?.call(error);
        },
        onAdClicked: (Ad ad) => print('Banner ad clicked.'),
        onAdImpression: (Ad ad) => print('Banner ad impression.'),
      ),
    );

    await bannerAd.load();
    return bannerAd;
  }

  Future<void> loadInterstitialAd() async {
    await InterstitialAd.load(
      adUnitId: _interstitialAdId,
      request: const AdRequest(
        keywords: ['navigation', 'gps', 'maps', 'surveying'],
      ),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _isInterstitialLoaded = true;

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (InterstitialAd ad) {
              ad.dispose();
              _loadNextInterstitial();
            },
            onAdFailedToShowFullScreenContent:
                (InterstitialAd ad, AdError error) {
                  ad.dispose();
                  _loadNextInterstitial();
                },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          print('Interstitial failed to load: $error');
          _loadNextInterstitial();
        },
      ),
    );
  }

  bool shouldShowInterstitial() {
    _useCount++;
    final now = DateTime.now();

    if (_lastAdTime == null) {
      return true;
    }

    final timeSinceLastAd = now.difference(_lastAdTime!);

    if (_useCount % 3 == 0 && timeSinceLastAd.inSeconds > 60) {
      return true;
    }

    if (timeSinceLastAd.inSeconds > 300) {
      return true;
    }

    return false;
  }

  void showInterstitial() {
    if (_isInterstitialLoaded && _interstitialAd != null) {
      _interstitialAd!.show();
      _useCount = 0;
      _lastAdTime = DateTime.now();
    }
  }

  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
  }

  // ==================== PRIVATE METHODS ====================

  void _loadNextInterstitial() {
    _isInterstitialLoaded = false;
    Future.delayed(const Duration(seconds: 60), loadInterstitialAd);
  }
}