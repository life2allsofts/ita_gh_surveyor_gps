import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'widgets/bottom_bar.dart';
import 'widgets/map_controls.dart';
import 'widgets/point_list_dialog.dart';
import 'widgets/point_details_sheet.dart';
import 'utils/area_calculator.dart';
import 'utils/map_utils.dart';
import 'area_calculation_page.dart';
import 'bearing_distance_page.dart';
import 'navigation/navigation_to_point_page.dart';

class MultiPointMapScreen extends StatelessWidget {
  final List<Feature> points;
  final String title;

  const MultiPointMapScreen({
    super.key,
    required this.points,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return _buildEmptyState();
    }

    return Scaffold(
      appBar: _buildAppBar(context),
      body: _buildMapContent(),
      bottomNavigationBar: BottomBar(
        points: points,
        onShowList: () => _showListDialog(context),
        onShowArea: () => _showAreaDialog(context),
        onShowBearing: () => _showBearingDistanceDialog(context),
      ),
    );
  }

  Scaffold _buildEmptyState() {
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: AppColors.darkRed),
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
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      backgroundColor: AppColors.darkRed,
      actions: [
        IconButton(
          icon: const Icon(Icons.open_in_new, size: 22),
          onPressed: () => MapUtils.openInGoogleMaps(points, context),
          tooltip: 'Open in Google Maps',
        ),
        IconButton(
          icon: const Icon(Icons.info_outline, size: 22),
          onPressed: () => _showEnhancedMapInfoDialog(context),
          tooltip: 'Map Information',
        ),
        // Debug button to test calculations
        IconButton(
          icon: const Icon(Icons.bug_report, size: 22),
          onPressed: () => _runDebugTest(context),
          tooltip: 'Debug Calculations',
        ),
      ],
    );
  }

  void _navigateToPoint(BuildContext context, Feature targetPoint) {
    if (points.isEmpty) return;
    
    // Determine coordinate type
    final firstFeature = points.first;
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
          allPoints: points,
          title: 'Navigate to ${targetPoint.id}',
          useGridCoordinates: useGridCoordinates,
        ),
      ),
    );
  }

  void _showBearingDistanceDialog(BuildContext context) {
    if (points.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Need at least 2 points for bearing/distance'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    // Determine coordinate type
    final firstFeature = points.first;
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
          features: points,
          title: 'Bearing & Distance - ${points.length} Points',
          useGridCoordinates: useGridCoordinates,
        ),
      ),
    );
  }

  void _runDebugTest(BuildContext context) {
    // Test with actual points if we have them
    String actualPointsTest = '';
    if (points.length >= 3) {
      final actualArea = AreaCalculator.calculateAreaWithUnits(
        points.map((p) => MapUtils.latLngFromFeature(p)).toList(),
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
              '• Navigation to points with compass guidance', // NEW
              style: TextStyle(color: Colors.blue[700], fontWeight: FontWeight.bold),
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
              '• Use bottom buttons for lists/area\n'
              '• Need 3+ points for area calculation\n'
              '• Pinch to zoom, drag to pan\n'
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
        MapUtils.buildFlutterMap(points),
        const Positioned(bottom: 100, right: 16, child: MapControls()),
      ],
    );
  }

  void _showListDialog(BuildContext context) {
    PointListDialog.show(
      context: context,
      points: points,
      onPointTap: (point) => _showPointDetails(context, point),
      onLaunchPoint: (point) => MapUtils.launchSinglePoint(point),
      onNavigateToPoint: (point) => _navigateToPoint(context, point), // NEW
    );
  }

  void _showPointDetails(BuildContext context, Feature point) {
    // Store context for navigation
    PointDetailsSheet.globalContext = context;
    
    PointDetailsSheet.show(
      context: context,
      point: point,
      allPoints: points,
      onNavigateToPoint: (targetPoint) => _navigateToPoint(context, targetPoint), // NEW
    );
  }

  void _showAreaDialog(BuildContext context) {
    if (points.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Need at least 3 points to calculate area'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    // Determine what type of coordinates we have
    final firstFeature = points.first;
    bool useGridCoordinates = false;

    // Check if we have grid coordinates in properties
    if (firstFeature.properties.containsKey('easting_ft') ||
        firstFeature.properties.containsKey('easting_m')) {
      useGridCoordinates = true;
    } else {
      // Check coordinate values - if they look like grid coordinates
      useGridCoordinates =
          firstFeature.lat.abs() > 90 || firstFeature.lon.abs() > 180;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AreaCalculationPage(
          features: points,
          title: 'Area Calculation - ${points.length} Points',
          useGridCoordinates: useGridCoordinates,
        ),
      ),
    );
  }
}