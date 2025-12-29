import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';

class PointDetailsSheet {
  static void show({
    required BuildContext context,
    required Feature point,
    required List<Feature> allPoints,
    required Function(Feature) onNavigateToPoint,
  }) {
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
                _buildDragHandle(),
                _buildHeader(context),
                _buildContent(scrollController, point, allPoints, onNavigateToPoint),
              ],
            ),
          );
        },
      ),
    );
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

  static Widget _buildHeader(BuildContext context) {
    return Padding(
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
    );
  }

  static Widget _buildContent(
    ScrollController scrollController,
    Feature point,
    List<Feature> allPoints,
    Function(Feature) onNavigateToPoint,
  ) {
    return Expanded(
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.all(20),
        children: [
          // Navigation Action Card
          _buildActionCard(point, allPoints, onNavigateToPoint),
          
          const SizedBox(height: 16),
          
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
                '${point.lat.toStringAsFixed(6)}°',
              ),
              _buildDetailItem(
                'Longitude',
                '${point.lon.toStringAsFixed(6)}°',
              ),
              _buildDetailItem(
                'Elevation',
                point.properties['elevation']?.toString() ??
                    'Not available',
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (point.properties.isNotEmpty)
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
        ],
      ),
    );
  }

  static Widget _buildActionCard(
    Feature point,
    List<Feature> allPoints,
    Function(Feature) onNavigateToPoint,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.navigation, size: 24, color: Colors.blue[700]),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Navigate to this point',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(globalContext!); // Close details sheet
                      onNavigateToPoint(point);
                    },
                    icon: const Icon(Icons.navigation, size: 20),
                    label: const Text('Start Navigation'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.info_outline, size: 24),
                  onPressed: () {
                    showDialog(
                      context: globalContext!,
                      builder: (context) => AlertDialog(
                        title: const Text('Navigation Feature'),
                        content: const Text(
                          'Navigate to this point with real-time distance and bearing information. '
                          'The navigation screen will guide you with visual cues and vibrate when you arrive.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                  },
                  tooltip: 'Navigation info',
                  color: Colors.blue[600],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildDetailCard({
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

  static Widget _buildDetailItem(String label, String value) {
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
  
  // Helper to get global context
  static BuildContext? globalContext;
}