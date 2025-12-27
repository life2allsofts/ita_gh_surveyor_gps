import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class MapUtils {
  static LatLng calculateCenter(List<Feature> points) {
    if (points.isEmpty) {
      return const LatLng(7.9465, -1.0232); // Default center: Ghana
    }

    if (points.length == 1) {
      return LatLng(points.first.lat, points.first.lon);
    }

    double minLat = points.first.lat;
    double maxLat = points.first.lat;
    double minLon = points.first.lon;
    double maxLon = points.first.lon;

    for (var point in points) {
      minLat = minLat < point.lat ? minLat : point.lat;
      maxLat = maxLat > point.lat ? maxLat : point.lat;
      minLon = minLon < point.lon ? minLon : point.lon;
      maxLon = maxLon > point.lon ? maxLon : point.lon;
    }

    return LatLng((minLat + maxLat) / 2, (minLon + maxLon) / 2);
  }

  static LatLng latLngFromFeature(Feature feature) {
    return LatLng(feature.lat, feature.lon);
  }

  static Widget buildFlutterMap(List<Feature> points) {
    return FlutterMap(
      options: MapOptions(
        center: calculateCenter(points),
        zoom: points.length == 1 ? 14.0 : 12.0,
        minZoom: 5.0,
        maxZoom: 18.0,
        interactiveFlags: InteractiveFlag.all & ~InteractiveFlag.rotate,
      ),
      children: [
        _buildTileLayer(),
        _buildMarkerLayer(points),
        if (points.length > 1) _buildPolylineLayer(points),
        _buildAttributionWidget(),
      ],
    );
  }

  static TileLayer _buildTileLayer() {
    return TileLayer(
      urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
      subdomains: const ['a', 'b', 'c'],
      userAgentPackageName: 'com.example.ita_gh_surveyor_gps',
      tileBuilder: (context, child, tile) {
        return ClipRRect(
          child: Container(
            foregroundDecoration: BoxDecoration(
              border: Border.all(
                color: Colors.black.withOpacity(0.1),
                width: 0.5,
              ),
            ),
            child: child,
          ),
        );
      },
    );
  }

  static MarkerLayer _buildMarkerLayer(List<Feature> points) {
    return MarkerLayer(
      markers: points.asMap().entries.map((entry) {
        final index = entry.key;
        final point = entry.value;
        return Marker(
          point: latLngFromFeature(point),
          width: 50,
          height: 60,
          builder: (context) => _buildMarkerWidget(index, point),
        );
      }).toList(),
    );
  }

  static Widget _buildMarkerWidget(int index, Feature point) {
    return GestureDetector(
      onTap: () {}, // Handled by parent
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getMarkerColor(index),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              (index + 1).toString(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Text(
              point.id,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.darkRed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static PolylineLayer _buildPolylineLayer(List<Feature> points) {
    return PolylineLayer(
      polylines: [
        Polyline(
          points: points.map((p) => latLngFromFeature(p)).toList(),
          color: AppColors.darkRed.withOpacity(0.7),
          strokeWidth: 3,
          borderStrokeWidth: 1,
          borderColor: Colors.white,
          isDotted: points.length > 10,
          strokeCap: StrokeCap.round,
        ),
      ],
    );
  }

  static RichAttributionWidget _buildAttributionWidget() {
    return RichAttributionWidget(
      attributions: [
        TextSourceAttribution(
          'OpenStreetMap contributors',
          onTap: () => launchUrl(
            Uri.parse('https://openstreetmap.org/copyright'),
          ),
        ),
      ],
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

  static Future<void> openInGoogleMaps(
    List<Feature> points,
    BuildContext context,
  ) async {
    if (points.isEmpty) return;

    if (points.length == 1) {
      await launchSinglePoint(points.first);
      return;
    }

    final buffer = StringBuffer('https://www.google.com/maps/dir/');
    for (int i = 0; i < points.length; i++) {
      buffer.write('${points[i].lat},${points[i].lon}');
      if (i < points.length - 1) buffer.write('/');
    }

    final url = Uri.parse(buffer.toString());
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not launch Google Maps'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  static Future<void> launchSinglePoint(Feature point) async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${point.lat},${point.lon}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  static void showMapInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Map Features', style: TextStyle(color: AppColors.darkRed)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This map view includes:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '• Interactive OpenStreetMap tiles\n'
              '• Numbered markers for each point\n'
              '• Connection lines between points\n'
              '• Distance calculations\n'
              '• Detailed point information\n'
              '• Google Maps integration\n'
              '• Zoom and pan controls\n'
              '• Area calculation for polygons',
            ),
            SizedBox(height: 16),
            Text('Tips:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(
              '• Tap markers for point details\n'
              '• Use bottom buttons for lists/summary\n'
              '• Click "Area" button for polygon calculations\n'
              '• Need 3+ points for area calculation\n'
              '• Pinch to zoom, drag to pan',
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
}