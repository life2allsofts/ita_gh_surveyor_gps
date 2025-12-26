import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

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

    // Calculate center point for map
    final center = _calculateCenter(points);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: AppColors.darkRed,
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_new, size: 22),
            onPressed: () => _openInGoogleMaps(points, context),
            tooltip: 'Open in Google Maps',
          ),
          IconButton(
            icon: const Icon(Icons.info_outline, size: 22),
            onPressed: () => _showMapInfoDialog(context),
            tooltip: 'Map Information',
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              center: center,
              zoom: points.length == 1 ? 14.0 : 12.0,
              minZoom: 5.0,
              maxZoom: 18.0,
              interactiveFlags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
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
              ),
              MarkerLayer(
                markers: points.asMap().entries.map((entry) {
                  final index = entry.key;
                  final point = entry.value;
                  return Marker(
                    point: LatLng(point.lat, point.lon),
                    width: 50,
                    height: 60,
                    builder: (context) => GestureDetector(
                      onTap: () => _showPointDetails(context, point),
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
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
                    ),
                  );
                }).toList(),
              ),
              if (points.length > 1)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: points.map((p) => LatLng(p.lat, p.lon)).toList(),
                      color: AppColors.darkRed.withOpacity(0.7),
                      strokeWidth: 3,
                      borderStrokeWidth: 1,
                      borderColor: Colors.white,
                      isDotted:
                          points.length > 10, // Dotted line for many points
                      strokeCap: StrokeCap.round,
                    ),
                  ],
                ),
              // Add scale bar
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () => launchUrl(
                      Uri.parse('https://openstreetmap.org/copyright'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Map controls overlay
          Positioned(
            bottom: 100,
            right: 16,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoom_in',
                  onPressed: () {},
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.darkRed,
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoom_out',
                  onPressed: () {},
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.darkRed,
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(height: 16),
                FloatingActionButton.small(
                  heroTag: 'my_location',
                  onPressed: () {},
                  backgroundColor: AppColors.darkRed,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.my_location),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Color _getMarkerColor(int index) {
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

  LatLng _calculateCenter(List<Feature> points) {
    if (points.isEmpty) {
      // Default center: Ghana
      return const LatLng(7.9465, -1.0232);
    }

    if (points.length == 1) {
      return LatLng(points.first.lat, points.first.lon);
    }

    // Calculate bounds and center
    double minLat = points.first.lat;
    double maxLat = points.first.lat;
    double minLon = points.first.lon;
    double maxLon = points.first.lon;

    for (var point in points) {
      minLat = min(minLat, point.lat);
      maxLat = max(maxLat, point.lat);
      minLon = min(minLon, point.lon);
      maxLon = max(maxLon, point.lon);
    }

    return LatLng((minLat + maxLat) / 2, (minLon + maxLon) / 2);
  }

  Widget _buildBottomBar(BuildContext context) {
    final totalDistance = points.length > 1
        ? _calculateTotalDistance(points)
        : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${points.length} point${points.length > 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  if (points.length > 1)
                    Text(
                      'Total distance: ${totalDistance.toStringAsFixed(2)} km',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                ],
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _showListDialog(context),
                    icon: const Icon(Icons.list, size: 18),
                    label: const Text('List View'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[100],
                      foregroundColor: Colors.black87,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _showSummaryDialog(context),
                    icon: const Icon(Icons.analytics, size: 18),
                    label: const Text('Summary'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (points.length > 1) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildStatCard(
                    icon: Icons.arrow_right_alt,
                    label: 'Avg Distance',
                    value:
                        '${(totalDistance / (points.length - 1)).toStringAsFixed(2)} km',
                  ),
                  const SizedBox(width: 8),
                  _buildStatCard(
                    icon: Icons.terrain,
                    label: 'Area Coverage',
                    value:
                        '${_calculateAreaCoverage(points).toStringAsFixed(2)} km²',
                  ),
                  const SizedBox(width: 8),
                  _buildStatCard(
                    icon: Icons.place,
                    label: 'Lat Range',
                    value: '${_getLatRange(points)}°',
                  ),
                  const SizedBox(width: 8),
                  _buildStatCard(
                    icon: Icons.place,
                    label: 'Lon Range',
                    value: '${_getLonRange(points)}°',
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.darkRed),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _calculateTotalDistance(List<Feature> points) {
    if (points.length < 2) return 0;

    double totalDistance = 0;
    for (int i = 0; i < points.length - 1; i++) {
      totalDistance += _calculateDistance(
        points[i].lat,
        points[i].lon,
        points[i + 1].lat,
        points[i + 1].lon,
      );
    }
    return totalDistance;
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371.0; // Kilometers

    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _calculateAreaCoverage(List<Feature> points) {
    if (points.length < 2) return 0;

    double minLat = points.first.lat;
    double maxLat = points.first.lat;
    double minLon = points.first.lon;
    double maxLon = points.first.lon;

    for (var point in points) {
      minLat = min(minLat, point.lat);
      maxLat = max(maxLat, point.lat);
      minLon = min(minLon, point.lon);
      maxLon = max(maxLon, point.lon);
    }

    // Rough area calculation (for small distances)
    final latDistance = _calculateDistance(minLat, minLon, maxLat, minLon);
    final lonDistance = _calculateDistance(minLat, minLon, minLat, maxLon);

    return latDistance * lonDistance;
  }

  String _getLatRange(List<Feature> points) {
    if (points.isEmpty) return '0';

    double minLat = points.first.lat;
    double maxLat = points.first.lat;

    for (var point in points) {
      minLat = min(minLat, point.lat);
      maxLat = max(maxLat, point.lat);
    }

    return (maxLat - minLat).toStringAsFixed(4);
  }

  String _getLonRange(List<Feature> points) {
    if (points.isEmpty) return '0';

    double minLon = points.first.lon;
    double maxLon = points.first.lon;

    for (var point in points) {
      minLon = min(minLon, point.lon);
      maxLon = max(maxLon, point.lon);
    }

    return (maxLon - minLon).toStringAsFixed(4);
  }

  double _toRadians(double degree) {
    return degree * (pi / 180);
  }

  void _showPointDetails(BuildContext context, Feature point) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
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
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Point Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkRed,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20),
                    children: [
                      _buildDetailCard(
                        title: 'Basic Information',
                        icon: Icons.info,
                        children: [
                          _buildDetailItem('Point ID', point.id),
                          _buildDetailItem(
                            'Town/Location',
                            point.town ?? 'Not specified',
                          ),
                          _buildDetailItem(
                            'Coordinates',
                            '${point.lat.toStringAsFixed(6)}, ${point.lon.toStringAsFixed(6)}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildDetailCard(
                        title: 'Geographic Details',
                        icon: Icons.map,
                        children: [
                          _buildDetailItem(
                            'Latitude',
                            '${point.lat.toStringAsFixed(6)}° (${_decimalToDMS(point.lat, isLat: true)})',
                          ),
                          _buildDetailItem(
                            'Longitude',
                            '${point.lon.toStringAsFixed(6)}° (${_decimalToDMS(point.lon, isLat: false)})',
                          ),
                          _buildDetailItem(
                            'Elevation',
                            point.properties['elevation']?.toString() ??
                                'Not available',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildDetailCard(
                        title: 'Properties',
                        icon: Icons.description,
                        children: point.properties.entries
                            .where((entry) => entry.key != 'elevation')
                            .map(
                              (entry) => _buildDetailItem(
                                entry.key.replaceAll('_', ' '),
                                entry.value.toString(),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _launchSinglePoint(point),
                              icon: const Icon(Icons.open_in_new),
                              label: const Text('Open in Google Maps'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue[700],
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              // Share point details
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.share),
                            label: const Text('Share'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[200],
                              foregroundColor: Colors.black87,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AppColors.darkRed),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkRed,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  String _decimalToDMS(double decimal, {bool isLat = true}) {
    final direction = isLat
        ? (decimal >= 0 ? 'N' : 'S')
        : (decimal >= 0 ? 'E' : 'W');
    final absDecimal = decimal.abs();
    final degrees = absDecimal.floor();
    final minutesDecimal = (absDecimal - degrees) * 60;
    final minutes = minutesDecimal.floor();
    final seconds = ((minutesDecimal - minutes) * 60).toStringAsFixed(2);
    return "$degrees° $minutes′ $seconds″ $direction";
  }

  void _showListDialog(BuildContext context) {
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
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Points List (${points.length})',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkRed,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20),
                    itemCount: points.length,
                    itemBuilder: (context, index) {
                      final point = points[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getMarkerColor(index),
                            child: Text(
                              (index + 1).toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            point.id,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${point.lat.toStringAsFixed(6)}, ${point.lon.toStringAsFixed(6)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              if (point.town != null)
                                Text(
                                  point.town!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                  ),
                                ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.map, size: 20),
                                onPressed: () => _launchSinglePoint(point),
                                tooltip: 'Open in Maps',
                              ),
                              IconButton(
                                icon: const Icon(Icons.info, size: 20),
                                onPressed: () {
                                  Navigator.pop(context);
                                  _showPointDetails(context, point);
                                },
                                tooltip: 'Details',
                              ),
                            ],
                          ),
                          onTap: () => _launchSinglePoint(point),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSummaryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Map Summary', style: TextStyle(color: AppColors.darkRed)),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryItem('Total Points', points.length.toString()),
              _buildSummaryItem(
                'Map Center',
                '${_calculateCenter(points).latitude.toStringAsFixed(6)}, '
                    '${_calculateCenter(points).longitude.toStringAsFixed(6)}',
              ),
              if (points.length > 1) ...[
                _buildSummaryItem(
                  'Total Distance',
                  '${_calculateTotalDistance(points).toStringAsFixed(2)} km',
                ),
                _buildSummaryItem(
                  'Average Distance',
                  '${(_calculateTotalDistance(points) / (points.length - 1)).toStringAsFixed(2)} km',
                ),
                _buildSummaryItem(
                  'Area Coverage',
                  '${_calculateAreaCoverage(points).toStringAsFixed(2)} km²',
                ),
                _buildSummaryItem('Latitude Range', '${_getLatRange(points)}°'),
                _buildSummaryItem(
                  'Longitude Range',
                  '${_getLonRange(points)}°',
                ),
              ],
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              const Text(
                'Map Information:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                '• Uses OpenStreetMap tiles\n'
                '• Interactive zoom and pan\n'
                '• Click markers for details\n'
                '• Lines show connection order',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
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

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showMapInfoDialog(BuildContext context) {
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
              '• Zoom and pan controls',
            ),
            SizedBox(height: 16),
            Text('Tips:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(
              '• Tap markers for point details\n'
              '• Use bottom buttons for lists/summary\n'
              '• Click "Open in Google Maps" for navigation\n'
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

  Future<void> _openInGoogleMaps(
    List<Feature> points,
    BuildContext context,
  ) async {
    if (points.isEmpty) return;

    if (points.length == 1) {
      await _launchSinglePoint(points.first);
      return;
    }

    // For multiple points, create a Google Maps URL with markers
    final buffer = StringBuffer('https://www.google.com/maps/dir/');

    for (int i = 0; i < points.length; i++) {
      buffer.write('${points[i].lat},${points[i].lon}');
      if (i < points.length - 1) {
        buffer.write('/');
      }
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

  Future<void> _launchSinglePoint(Feature point) async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${point.lat},${point.lon}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }
}
