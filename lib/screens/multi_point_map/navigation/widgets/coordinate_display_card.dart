import 'package:flutter/material.dart';

class CoordinateDisplayCard extends StatelessWidget {
  final double deltaX;
  final double deltaY;
  final String unit;
  final String description;
  
  const CoordinateDisplayCard({
    super.key,
    required this.deltaX,
    required this.deltaY,
    required this.unit,
    this.description = 'COORDINATE DIFFERENCES',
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
              description,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDeltaCard('ΔX (Easting)', deltaX, unit),
                _buildDeltaCard('ΔY (Northing)', deltaY, unit),
              ],
            ),
            const SizedBox(height: 12),
            _buildInstructions(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDeltaCard(String label, double value, String unit) {
    final isNegative = value < 0;
    final absValue = value.abs();
    
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isNegative ? Colors.red[50] : Colors.green[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isNegative ? Colors.red[200]! : Colors.green[200]!,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isNegative ? Icons.arrow_downward : Icons.arrow_upward,
                size: 16,
                color: isNegative ? Colors.red[800] : Colors.green[800],
              ),
              const SizedBox(width: 4),
              Text(
                '${absValue.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isNegative ? Colors.red[800] : Colors.green[800],
                ),
              ),
              const SizedBox(width: 2),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 12,
                  color: isNegative ? Colors.red[600] : Colors.green[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildInstructions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          'Instructions:',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
          ),
        ),
        Text(
          '• ΔX positive: Move East',
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
        Text(
          '• ΔX negative: Move West',
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
        Text(
          '• ΔY positive: Move North',
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
        Text(
          '• ΔY negative: Move South',
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
      ],
    );
  }
}