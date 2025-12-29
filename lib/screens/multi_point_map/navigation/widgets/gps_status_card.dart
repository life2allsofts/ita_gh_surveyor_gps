import 'package:flutter/material.dart';

class GpsStatusCard extends StatelessWidget {
  final bool isSimulationMode;
  final bool gpsEnabled;
  final double? gpsAccuracy;
  final VoidCallback onToggleGps;

  const GpsStatusCard({
    super.key,
    required this.isSimulationMode,
    required this.gpsEnabled,
    this.gpsAccuracy,
    required this.onToggleGps,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;
    IconData statusIcon;
    
    if (isSimulationMode) {
      statusColor = Colors.orange;
      statusText = 'Simulation Mode';
      statusIcon = Icons.gps_off;
    } else if (gpsEnabled) {
      statusColor = Colors.green;
      statusText = 'GPS Active';
      statusIcon = Icons.gps_fixed;
    } else {
      statusColor = Colors.red;
      statusText = 'GPS Disabled';
      statusIcon = Icons.gps_off;
    }
    
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(statusIcon, size: 24, color: statusColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NAVIGATION MODE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                  if (gpsAccuracy != null)
                    Text(
                      'GPS Accuracy: ±${gpsAccuracy!.toStringAsFixed(1)} m',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onToggleGps,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[50],
                foregroundColor: Colors.blue[700],
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
              child: Text(isSimulationMode ? 'Use GPS' : 'Use Sim'),
            ),
          ],
        ),
      ),
    );
  }
}