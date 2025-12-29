import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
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
        onExportKML: () => _showKMLExportDialog(context), // FIXED: Was empty function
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
          icon: const Icon(Icons.map, size: 22),
          onPressed: () => _showKMLExportDialog(context),
          tooltip: 'Export as KML for Google Earth',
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
      _showSnackbar(
        context,
        'Need at least 2 points for bearing/distance',
        isError: true,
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

  void _showKMLExportDialog(BuildContext context) {
  if (points.isEmpty) {
    _showSnackbar(context, 'No points to export', isError: true);
    return;
  }

  try {
    final kmlContent = KMLService.generatePointsKML(points);
    final fileName = 'survey_points_${DateTime.now().millisecondsSinceEpoch}.kml';
    
    KMLService.showKMLExportDialog(
      context: context,
      kmlContent: kmlContent,
      defaultFileName: fileName,
      title: 'Export Points as KML',
      description: 'Export ${points.length} point${points.length > 1 ? 's' : ''} for Google Earth',
    );
  } catch (e) {
    _showSnackbar(context, 'Error preparing KML: $e', isError: true);
  }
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
      onNavigateToPoint: (point) => _navigateToPoint(context, point),
    );
  }

  void _showPointDetails(BuildContext context, Feature point) {
    PointDetailsSheet.show(
      context: context,
      point: point,
      allPoints: points,
      onNavigateToPoint: (targetPoint) => _navigateToPoint(context, targetPoint),
    );
  }

  void _showAreaDialog(BuildContext context) {
    if (points.length < 3) {
      _showSnackbar(
        context,
        'Need at least 3 points to calculate area',
        isError: true,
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
      useGridCoordinates = firstFeature.lat.abs() > 90 || firstFeature.lon.abs() > 180;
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

  void _showSnackbar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.errorRed : Colors.green,
      ),
    );
  }
}