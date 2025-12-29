import 'package:flutter/material.dart';

class BearingDisplayCard extends StatelessWidget {
  final Map<String, dynamic> navigationData;
  final Widget child; // Compass widget

  const BearingDisplayCard({
    super.key,
    required this.navigationData,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BEARING TO TARGET',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        navigationData['bearingDMS'] as String,
                        style: const TextStyle(
                          fontSize: 20,
                          fontFamily: 'Monospace',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${navigationData['quadrantBearing'] as String} (${(navigationData['bearingDegrees'] as double).toStringAsFixed(2)}°)',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildBearingExplanation(),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                child, // Compass widget
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBearingExplanation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bearing Explanation:',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
          ),
        ),
        Text(
          '• 0° = North, 90° = East',
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
        Text(
          '• 180° = South, 270° = West',
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
        Text(
          '• Arrow points to target direction',
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
      ],
    );
  }
}