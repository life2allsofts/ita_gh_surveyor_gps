import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/services/ad_service.dart';

class PointListDialog {
  static BannerAd? _bannerAd;
  static bool _isBannerLoaded = false;

  static Future<void> initializeBannerAd() async {
    try {
      final adService = NavigationAdService();
      _bannerAd = await adService.createBannerAd(
        onAdLoaded: () {
          _isBannerLoaded = true;
        },
        onAdFailedToLoad: (error) {
          _isBannerLoaded = false;
          _bannerAd?.dispose();
          _bannerAd = null;
          print('Failed to load banner ad for PointListDialog: $error');
        },
      );
    } catch (e) {
      print('Error initializing banner ad: $e');
      _isBannerLoaded = false;
    }
  }

  static void disposeBannerAd() {
    _bannerAd?.dispose();
    _bannerAd = null;
    _isBannerLoaded = false;
  }

  static void show({
    required BuildContext context,
    required List<Feature> points,
    required Function(Feature) onPointTap,
    required Function(Feature) onLaunchPoint,
    required Function(Feature) onNavigateToPoint,
  }) {
    // Initialize banner ad
    initializeBannerAd();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                _buildDragHandle(),
                _buildHeader(context, points.length),
                _buildBannerAdSection(),
                _buildPointsList(
                  context,
                  scrollController,
                  points,
                  onPointTap,
                  onLaunchPoint,
                  onNavigateToPoint,
                ),
              ],
            ),
          );
        },
      ),
    ).then((_) {
      // Dispose banner ad when dialog is closed
      disposeBannerAd();
    });
  }

  static Widget _buildDragHandle() {
    return Container(
      width: 40,
      height: 4,
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  static Widget _buildHeader(BuildContext context, int pointCount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Points List',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkRed,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$pointCount point${pointCount != 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Close',
          ),
        ],
      ),
    );
  }

  static Widget _buildBannerAdSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: _buildBannerAdWidget(),
    );
  }

  static Widget _buildBannerAdWidget() {
    if (!_isBannerLoaded || _bannerAd == null) {
      // Show placeholder while ad loads
      return Container(
        width: 320,
        height: 50,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.grey[100]!, Colors.grey[200]!],
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: const Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.ads_click, size: 16, color: Colors.grey),
              SizedBox(width: 8),
              Text(
                'Ad loading...',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(4),
      ),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  static Widget _buildPointsList(
    BuildContext context,
    ScrollController scrollController,
    List<Feature> points,
    Function(Feature) onPointTap,
    Function(Feature) onLaunchPoint,
    Function(Feature) onNavigateToPoint,
  ) {
    return Expanded(
      child: ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        itemCount: points.length,
        itemBuilder: (context, index) {
          final point = points[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getMarkerColor(index),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    (index + 1).toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              title: Text(
                point.id,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    '${point.lat.toStringAsFixed(6)}, ${point.lon.toStringAsFixed(6)}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  if (point.town != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      point.town!,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
              trailing: SizedBox(
                width: 120,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Navigation Button
                    IconButton(
                      icon: Icon(
                        Icons.navigation,
                        size: 20,
                        color: Colors.blue[700],
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        onNavigateToPoint(point);
                      },
                      tooltip: 'Navigate to Point',
                      padding: const EdgeInsets.all(4),
                    ),
                    // Launch in Maps Button
                    IconButton(
                      icon: const Icon(Icons.map, size: 20),
                      onPressed: () => onLaunchPoint(point),
                      tooltip: 'Open in Maps',
                      padding: const EdgeInsets.all(4),
                    ),
                    // Details Button
                    IconButton(
                      icon: const Icon(Icons.info, size: 20),
                      onPressed: () {
                        Navigator.pop(context);
                        onPointTap(point);
                      },
                      tooltip: 'Details',
                      padding: const EdgeInsets.all(4),
                    ),
                  ],
                ),
              ),
              onTap: () => onPointTap(point),
            ),
          );
        },
      ),
    );
  }

  static Color _getMarkerColor(int index) {
    final colors = [
      AppColors.darkRed,
      Colors.blue[700]!,
      Colors.green[700]!,
      Colors.orange[700]!,
      Colors.purple[700]!,
      Colors.teal[700]!,
      Colors.pink[700]!,
      Colors.indigo[700]!,
    ];
    return colors[index % colors.length];
  }
}