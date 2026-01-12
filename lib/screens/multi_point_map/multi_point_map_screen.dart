import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'utils/kml_service.dart'; 
import 'widgets/bottom_bar.dart';
import 'widgets/map_controls.dart';
import 'widgets/point_list_dialog.dart';
import 'widgets/point_details_sheet.dart';
import 'utils/area_calculator.dart';
import 'utils/map_utils.dart';
import 'area_calculation_page.dart';
import 'bearing_distance_page.dart';
import 'navigation/navigation_to_point_page.dart';
import 'navigation/services/ad_service.dart';

class MultiPointMapScreen extends StatefulWidget {
  final List<Feature> points;
  final String title;

  const MultiPointMapScreen({
    super.key,
    required this.points,
    required this.title,
  });

  @override
  State<MultiPointMapScreen> createState() => _MultiPointMapScreenState();
}

class _MultiPointMapScreenState extends State<MultiPointMapScreen> {
  late NavigationAdService _adService;
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;
  
  // Store last ad time for each feature type
  final Map<String, DateTime> _lastFeatureAdTime = {
    'kml': DateTime.now().subtract(const Duration(minutes: 10)),
    'nav': DateTime.now().subtract(const Duration(minutes: 10)),
    'bearing': DateTime.now().subtract(const Duration(minutes: 10)),
    'area': DateTime.now().subtract(const Duration(minutes: 10)),
  };
  
  // Store whether user has seen ad in current session
  bool _hasSeenAdThisSession = false;
  DateTime _sessionStartTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _adService = NavigationAdService();
    _initializeAds();
  }

  @override
  void dispose() {
    _adService.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  void _initializeAds() async {
    _bannerAd = await _adService.loadBannerAd(
      onBannerLoaded: (loaded) => setState(() => _isBannerLoaded = loaded),
    );
    _adService.loadInterstitialAd();
  }

  Widget _buildBannerAd() {
    if (!_isBannerLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final adWidth = _bannerAd!.size.width.toDouble();
        final adHeight = _bannerAd!.size.height.toDouble();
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
          child: AdWidget(ad: _bannerAd!),
        );
      },
    );
  }

  void _handleFeatureAction(String featureType, VoidCallback action) {
    final now = DateTime.now();
    
    // Check if we should show ad for this feature
    bool shouldShowAd = _shouldShowAdForFeature(featureType, now);
    
    if (shouldShowAd) {
      // Update last ad time for this feature
      _lastFeatureAdTime[featureType] = now;
      _hasSeenAdThisSession = true;
      
      // Show ad first, then execute action
      _adService.showInterstitial();
      
      // Add a small delay to ensure ad loads before action
      Future.delayed(const Duration(milliseconds: 500), action);
    } else {
      // Execute action immediately
      action();
    }
  }

  bool _shouldShowAdForFeature(String featureType, DateTime now) {
    // Always load a new ad in case we need it
    _adService.loadInterstitialAd();
    
    // Check session timeout (30 minutes)
    final sessionDuration = now.difference(_sessionStartTime);
    if (sessionDuration.inMinutes > 30) {
      // Reset session
      _sessionStartTime = now;
      _hasSeenAdThisSession = false;
      
      // Reset all feature timers for new session
      for (var key in _lastFeatureAdTime.keys) {
        _lastFeatureAdTime[key] = now.subtract(const Duration(minutes: 10));
      }
    }
    
    // Different ad logic for different features
    switch (featureType) {
      case 'kml':
        // KML export - always show ad if not in same session
        if (!_hasSeenAdThisSession) return true;
        
        // Otherwise, show ad every 10 minutes for KML
        final lastAdTime = _lastFeatureAdTime['kml']!;
        return now.difference(lastAdTime).inMinutes >= 10;
        
      case 'nav':
        // Navigation - show ad if no ad in this session
        if (!_hasSeenAdThisSession) return true;
        
        // Or if it's been 15 minutes since last nav ad
        final lastAdTime = _lastFeatureAdTime['nav']!;
        return now.difference(lastAdTime).inMinutes >= 15;
        
      case 'bearing':
        // B&D - show ad if no ad in this session
        if (!_hasSeenAdThisSession) return true;
        
        // Or if it's been 20 minutes since last B&D ad
        final lastAdTime = _lastFeatureAdTime['bearing']!;
        return now.difference(lastAdTime).inMinutes >= 20;
        
      case 'area':
        // Area calculation - HIGH VALUE, always show ad
        return true;
        
      default:
        return true;
    }
  }

  void _handleAreaCalculation() {
    _handleFeatureAction('area', () {
      _showAreaDialog(context);
    });
  }

  void _handleBearingDistance() {
    _handleFeatureAction('bearing', () {
      // Add a small delay to ensure ad is loaded before showing dialog
      Future.delayed(const Duration(milliseconds: 100), () {
        _showBearingDistanceDialog(context);
      });
    });
  }

  void _handleKMLExport() {
    _handleFeatureAction('kml', () {
      _showKMLExportDialog(context);
    });
  }

  void _handleNavigation() {
    _handleFeatureAction('nav', () {
      _showListDialog(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) {
      return _buildEmptyState();
    }

    return Scaffold(
      appBar: _buildAppBar(context),
      body: _buildMapContent(),
      bottomNavigationBar: BottomBar(
        points: widget.points,
        onShowList: _handleNavigation, // Updated to use new handler
        onShowArea: _handleAreaCalculation,
        onShowBearing: _handleBearingDistance,
        onExportKML: _handleKMLExport,
      ),
    );
  }

  Scaffold _buildEmptyState() {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: AppColors.darkRed,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No points to display',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Select points in the viewer first',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(
        widget.title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      backgroundColor: AppColors.darkRed,
      actions: [
        IconButton(
          icon: const Icon(Icons.open_in_new, size: 22),
          onPressed: () => MapUtils.openInGoogleMaps(widget.points, context),
          tooltip: 'Open in Google Maps',
        ),
        IconButton(
          icon: const Icon(Icons.map, size: 22),
          onPressed: _handleKMLExport,
          tooltip: 'Export as KML for Google Earth',
        ),
        IconButton(
          icon: const Icon(Icons.info_outline, size: 22),
          onPressed: () => _showEnhancedMapInfoDialog(context),
          tooltip: 'Map Information',
        ),
        IconButton(
          icon: const Icon(Icons.bug_report, size: 22),
          onPressed: () => _runDebugTest(context),
          tooltip: 'Debug Calculations',
        ),
      ],
    );
  }

  void _navigateToPoint(BuildContext context, Feature targetPoint) {
    if (widget.points.isEmpty) return;
    
    final firstFeature = widget.points.first;
    bool useGridCoordinates = false;
    
    if (firstFeature.properties.containsKey('easting_ft') || 
        firstFeature.properties.containsKey('easting_m')) {
      useGridCoordinates = true;
    } else {
      useGridCoordinates = firstFeature.lat.abs() > 90 || firstFeature.lon.abs() > 180;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NavigationToPointPage(
          targetPoint: targetPoint,
          allPoints: widget.points,
          title: 'Navigate to ${targetPoint.id}',
          useGridCoordinates: useGridCoordinates,
        ),
      ),
    );
  }

  void _showBearingDistanceDialog(BuildContext context) {
    if (widget.points.length < 2) {
      _showSnackbar(
        context,
        'Need at least 2 points for bearing/distance',
        isError: true,
      );
      return;
    }

    final firstFeature = widget.points.first;
    bool useGridCoordinates = false;
    
    if (firstFeature.properties.containsKey('easting_ft') || 
        firstFeature.properties.containsKey('easting_m')) {
      useGridCoordinates = true;
    } else {
      useGridCoordinates = firstFeature.lat.abs() > 90 || firstFeature.lon.abs() > 180;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BearingDistancePage(
          features: widget.points,
          title: 'Bearing & Distance - ${widget.points.length} Points',
          useGridCoordinates: useGridCoordinates,
        ),
      ),
    );
  }

  void _showKMLExportDialog(BuildContext context) {
    if (widget.points.isEmpty) {
      _showSnackbar(context, 'No points to export', isError: true);
      return;
    }

    try {
      final kmlContent = KMLService.generatePointsKML(widget.points);
      final fileName = 'survey_points_${DateTime.now().millisecondsSinceEpoch}.kml';
      
      KMLService.showKMLExportDialog(
        context: context,
        kmlContent: kmlContent,
        defaultFileName: fileName,
        title: 'Export Points as KML',
        description: 'Export ${widget.points.length} point${widget.points.length > 1 ? 's' : ''} for Google Earth',
      );
    } catch (e) {
      _showSnackbar(context, 'Error preparing KML: $e', isError: true);
    }
  }

  void _runDebugTest(BuildContext context) {
    String actualPointsTest = '';
    if (widget.points.length >= 3) {
      final actualArea = AreaCalculator.calculateAreaWithUnits(
        widget.points.map((p) => MapUtils.latLngFromFeature(p)).toList(),
      );
      actualPointsTest =
          'Actual Points Test:\n'
          'Points: ${actualArea['points']}\n'
          'Square Meters: ${actualArea['squareMeters']?.toStringAsFixed(2)}\n'
          'Square Feet: ${actualArea['squareFeet']?.toStringAsFixed(2)}\n'
          'Plots: ${actualArea['plots']?.toStringAsFixed(2)}\n'
          'Acres: ${actualArea['acres']?.toStringAsFixed(4)}';
    } else {
      actualPointsTest = 'Need at least 3 points to calculate area';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Debug Calculations'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Calculation Results:'),
              const SizedBox(height: 8),
              Text(actualPointsTest),
              const SizedBox(height: 16),
              const Text(
                'KML Export Features:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('• Export points with markers'),
              const Text('• Connection lines between points'),
              const Text('• Full point details and properties'),
              const Text('• Google Earth compatible'),
              const Text('• Share via any app'),
              const SizedBox(height: 16),
              const Text(
                'Coordinate System Info:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('• Coordinates are in feet (Ghana Grid)'),
              const Text('• 1 foot = 0.3048 meters'),
              const Text('• 1 sq ft = 0.092903 sq m'),
              const Text('• 1 plot = 100ft × 70ft = 650.3 sq m'),
              const Text('• 1 acre = 4046.86 sq m'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showEnhancedMapInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Map Features', style: TextStyle(color: AppColors.darkRed)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This map view includes:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Interactive OpenStreetMap tiles\n'
              '• Numbered markers for each point\n'
              '• Connection lines between points\n'
              '• Accurate distance calculations\n'
              '• Ghana Grid area calculations\n'
              '• Detailed point information\n'
              '• Google Maps integration\n'
              '• Zoom and pan controls',
            ),
            const SizedBox(height: 8),
            Text(
              '• Navigation to points with compass guidance',
              style: TextStyle(color: Colors.blue[700], fontWeight: FontWeight.bold),
            ),
            Text(
              '• KML export for Google Earth',
              style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'KML Export Features:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              '• Export points with markers\n'
              '• Connection lines between points\n'
              '• Full point details and properties\n'
              '• Google Earth compatible format\n'
              '• Share via email, WhatsApp, etc.\n'
              '• Import into QGIS, ArcGIS',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 16),
            const Text(
              'Coordinate System:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              '• Coordinates in feet (Ghana Grid)\n'
              '• Auto-converted to meters for calculations\n'
              '• 1 foot = 0.3048 meters conversion applied',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 16),
            const Text(
              'Area Calculations:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              '• Uses Shoelace formula for polygon area\n'
              '• Accounts for feet→meters conversion\n'
              '• 1 plot = 100ft × 70ft = 650.3 m²\n'
              '• 1 acre = 4046.86 m²',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 16),
            const Text('Tips:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              '• Tap markers for point details\n'
              '• Use bottom buttons for lists/area/bearing\n'
              '• Need 3+ points for area calculation\n'
              '• Pinch to zoom, drag to pan\n'
              '• Use KML export for Google Earth\n'
              '• Use debug button to test calculations\n'
              '• Tap Navigation icon to navigate to points',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget _buildMapContent() {
    return Stack(
      children: [
        MapUtils.buildFlutterMap(widget.points),
        const Positioned(bottom: 100, right: 16, child: MapControls()),
        // Banner Ad positioned at top
        Positioned(
          top: 16,
          left: 0,
          right: 0,
          child: Center(child: _buildBannerAd()),
        ),
      ],
    );
  }

  void _showListDialog(BuildContext context) {
    PointListDialog.show(
      context: context,
      points: widget.points,
      onPointTap: (point) => _showPointDetails(context, point),
      onLaunchPoint: (point) => MapUtils.launchSinglePoint(point),
      onNavigateToPoint: (point) => _navigateToPoint(context, point),
    );
  }

  void _showPointDetails(BuildContext context, Feature point) {
    PointDetailsSheet.show(
      context: context,
      point: point,
      allPoints: widget.points,
      onNavigateToPoint: (targetPoint) => _navigateToPoint(context, targetPoint),
    );
  }

  void _showAreaDialog(BuildContext context) {
    if (widget.points.length < 3) {
      _showSnackbar(
        context,
        'Need at least 3 points to calculate area',
        isError: true,
      );
      return;
    }

    final firstFeature = widget.points.first;
    bool useGridCoordinates = false;

    if (firstFeature.properties.containsKey('easting_ft') ||
        firstFeature.properties.containsKey('easting_m')) {
      useGridCoordinates = true;
    } else {
      useGridCoordinates = firstFeature.lat.abs() > 90 || firstFeature.lon.abs() > 180;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AreaCalculationPage(
          features: widget.points,
          title: 'Area Calculation - ${widget.points.length} Points',
          useGridCoordinates: useGridCoordinates,
        ),
      ),
    );
  }

  void _showSnackbar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.errorRed : Colors.green,
      ),
    );
  }
}