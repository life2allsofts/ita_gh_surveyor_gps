import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import '../utils/coordinate_extractor.dart';

class TargetPointCard extends StatelessWidget {
  final Feature targetPoint;
  final bool useGridCoordinates;

  const TargetPointCard({
    super.key,
    required this.targetPoint,
    required this.useGridCoordinates,
  });

  @override
  Widget build(BuildContext context) {
    final geoCoords = CoordinateExtractor.extractGeographicCoordinates(
      targetPoint,
      useGridCoordinates,
    );
    final gridInfo = CoordinateExtractor.extractGridCoordinatesInfo(targetPoint);
    
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.flag,
                  color: AppColors.darkRed,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'TARGET POINT',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkRed,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Point ID:', targetPoint.id),
            if (targetPoint.town != null)
              _buildInfoRow('Location:', targetPoint.town!),
            _buildInfoRow(
              'Geographic Coordinates:',
              '${geoCoords.latitude.toStringAsFixed(6)}°, '
              '${geoCoords.longitude.toStringAsFixed(6)}°',
            ),
            if (gridInfo['easting']! > 0 || gridInfo['northing']! > 0)
              _buildInfoRow(
                'Grid Coordinates:',
                'E: ${gridInfo['easting']!.toStringAsFixed(2)} ${gridInfo['unit']}, '
                'N: ${gridInfo['northing']!.toStringAsFixed(2)} ${gridInfo['unit']}',
              ),
            _buildInfoRow(
              'Coordinate System:',
              CoordinateExtractor.getCoordinateSystemDisplay(useGridCoordinates, targetPoint),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}