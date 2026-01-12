import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class BannerAdWidget extends StatelessWidget {
  final BannerAd? bannerAd;
  final bool isLoaded;
  
  const BannerAdWidget({
    super.key,
    required this.bannerAd,
    required this.isLoaded,
  });
  
  @override
  Widget build(BuildContext context) {
    if (!isLoaded || bannerAd == null) {
      return const SizedBox.shrink();
    }
    
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final adWidth = bannerAd!.size.width.toDouble();
        final adHeight = bannerAd!.size.height.toDouble();
        final containerWidth = adWidth > maxWidth ? maxWidth : adWidth;
        
        return Container(
          width: containerWidth,
          height: adHeight,
          alignment: Alignment.center,
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(4),
          ),
          child: AdWidget(ad: bannerAd!),
        );
      },
    );
  }
}