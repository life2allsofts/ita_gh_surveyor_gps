import 'package:flutter/material.dart';

class NavigationStatusCard extends StatelessWidget {
  final bool isNavigating;
  final bool hasArrived;
  final Map<String, dynamic>? navigationData;
  final String selectedUnit;

  const NavigationStatusCard({
    super.key,
    required this.isNavigating,
    required this.hasArrived,
    this.navigationData,
    required this.selectedUnit,
  });

  @override
  Widget build(BuildContext context) {
    Color getStatusColor() {
      if (hasArrived) return Colors.green;
      if (isNavigating) return Colors.blue;
      return Colors.grey;
    }

    String getStatusText() {
      if (hasArrived) return 'ARRIVED';
      if (isNavigating) return 'NAVIGATING';
      return 'PAUSED';
    }

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'NAVIGATION STATUS',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: getStatusColor(),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    getStatusText(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (navigationData != null) ...[
              // Distance Display
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getDistanceColor(navigationData!['distanceMeters'] as double),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      'DISTANCE TO TARGET',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(navigationData!['displayDistance'] as double).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getUnitAbbreviation(selectedUnit),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    if (hasArrived)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          '🎯 TARGET REACHED',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ] else ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getDistanceColor(double distance) {
    if (distance <= 5) return Colors.green;
    if (distance <= 25) return Colors.orange;
    return Colors.red;
  }

  String _getUnitAbbreviation(String unit) {
    switch (unit) {
      case 'Meters': return 'm';
      case 'Feet': return 'ft';
      case 'Kilometers': return 'km';
      case 'Miles': return 'mi';
      default: return 'm';
    }
  }
}