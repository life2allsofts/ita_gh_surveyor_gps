import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';

import '../utils/distance_calculator.dart';

class BottomBar extends StatelessWidget {
  final List<Feature> points;
  final VoidCallback onShowList;
  final VoidCallback onShowArea;
  final VoidCallback onShowBearing; // Added bearing callback

  const BottomBar({
    super.key,
    required this.points,
    required this.onShowList,
    required this.onShowArea,
    required this.onShowBearing, // Added parameter
  });

  @override
  Widget build(BuildContext context) {
    final totalDistance = points.length > 1
        ? DistanceCalculator.calculateTotalDistance(points)
        : 0.0;
    final canCalculateArea = points.length >= 3;
    final canCalculateBearing = points.length >= 2; // Minimum 2 points for bearing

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
          _buildTopRow(totalDistance, canCalculateArea, canCalculateBearing),
          _buildAreaInfoSection(),
          _buildBearingInfoSection(canCalculateBearing),
          _buildStatsSection(totalDistance),
        ],
      ),
    );
  }

  Widget _buildTopRow(double totalDistance, bool canCalculateArea, bool canCalculateBearing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${points.length} point${points.length > 1 ? 's' : ''}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            if (points.length > 1)
              Text(
                'Perimeter: ${totalDistance.toStringAsFixed(2)} km',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
          ],
        ),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: onShowList,
              icon: const Icon(Icons.list, size: 18),
              label: const Text('List'),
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
              onPressed: canCalculateBearing ? onShowBearing : null,
              icon: const Icon(Icons.navigation, size: 18),
              label: const Text('B&D'),
              style: ElevatedButton.styleFrom(
                backgroundColor: canCalculateBearing
                    ? Colors.blue[700]
                    : Colors.grey[300],
                foregroundColor: canCalculateBearing
                    ? Colors.white
                    : Colors.grey[600],
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: canCalculateArea ? onShowArea : null,
              icon: const Icon(Icons.square_foot, size: 18),
              label: const Text('Area'),
              style: ElevatedButton.styleFrom(
                backgroundColor: canCalculateArea
                    ? AppColors.darkRed
                    : Colors.grey[300],
                foregroundColor: canCalculateArea
                    ? Colors.white
                    : Colors.grey[600],
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAreaInfoSection() {
    if (points.length >= 3) {
      return const Column(
        children: [
          SizedBox(height: 12),
          // AreaDisplay would be shown here
        ],
      );
    } else if (points.length > 1) {
      return Column(
        children: [
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.info, size: 16, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Add ${3 - points.length} more point${points.length == 1 ? 's' : ''} for area calculation',
                    style: const TextStyle(fontSize: 12, color: Colors.blue),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return const SizedBox();
  }

  Widget _buildBearingInfoSection(bool canCalculateBearing) {
    if (canCalculateBearing) {
      return Column(
        children: [
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.navigation, size: 16, color: Colors.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${points.length} lines available for bearing/distance calculation',
                    style: const TextStyle(fontSize: 12, color: Colors.green),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (points.length == 1) {
      return Column(
        children: [
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange[200]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.info, size: 16, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Add 1 more point for bearing/distance calculation',
                    style: const TextStyle(fontSize: 12, color: Colors.orange),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return const SizedBox();
  }

  Widget _buildStatsSection(double totalDistance) {
    if (points.length <= 1) return const SizedBox();

    return Column(
      children: [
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
                icon: Icons.place,
                label: 'Lat Range',
                value: '${DistanceCalculator.getLatRange(points)}°',
              ),
              const SizedBox(width: 8),
              _buildStatCard(
                icon: Icons.place,
                label: 'Lon Range',
                value: '${DistanceCalculator.getLonRange(points)}°',
              ),
              if (points.length >= 2) ...[
                const SizedBox(width: 8),
                _buildStatCard(
                  icon: Icons.navigation,
                  label: 'Total Lines',
                  value: '${points.length}',
                ),
              ],
            ],
          ),
        ),
      ],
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
}