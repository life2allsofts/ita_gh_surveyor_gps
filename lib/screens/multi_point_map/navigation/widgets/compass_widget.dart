import 'package:flutter/material.dart';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:async';

class CompassWidget extends StatefulWidget {
  final double targetBearing; // Bearing to target in degrees
  final double? deviceHeading; // Optional device heading from magnetometer
  
  const CompassWidget({
    super.key,
    required this.targetBearing,
    this.deviceHeading,
  });

  @override
  State<CompassWidget> createState() => _CompassWidgetState();
}

class _CompassWidgetState extends State<CompassWidget> {
  double? _deviceHeading;
  StreamSubscription<MagnetometerEvent>? _magnetometerSubscription;
  
  @override
  void initState() {
    super.initState();
    _startMagnetometer();
  }
  
  @override
  void dispose() {
    _magnetometerSubscription?.cancel();
    super.dispose();
  }
  
  void _startMagnetometer() {
    _magnetometerSubscription = magnetometerEvents.listen((event) {
      // Calculate heading from magnetometer
      final heading = atan2(event.y, event.x) * (180 / pi);
      
      setState(() {
        _deviceHeading = (heading + 360) % 360;
      });
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.shortestSide * 0.4;
    final deviceHeading = widget.deviceHeading ?? _deviceHeading ?? 0;
    
    // Calculate relative bearing (target bearing - device heading)
    double relativeBearing = widget.targetBearing - deviceHeading;
    relativeBearing = (relativeBearing + 360) % 360;
    
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Compass background
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[200],
              border: Border.all(color: Colors.blue, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
          
          // Cardinal directions
          _buildDirectionIndicator('N', 0, Colors.red),
          _buildDirectionIndicator('E', 90, Colors.green),
          _buildDirectionIndicator('S', 180, Colors.blue),
          _buildDirectionIndicator('W', 270, Colors.orange),
          
          // Degree markers
          ..._buildDegreeMarkers(),
          
          // Target arrow
          Transform.rotate(
            angle: -relativeBearing * (pi / 180),
            child: Icon(
              Icons.navigation,
              size: size * 0.4,
              color: Colors.red,
            ),
          ),
          
          // Center indicator
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black,
            ),
          ),
          
          // Bearing text
          Positioned(
            bottom: 10,
            child: Column(
              children: [
                Text(
                  '${widget.targetBearing.toStringAsFixed(1)}°',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  'Device: ${deviceHeading.toStringAsFixed(1)}°',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDirectionIndicator(String label, double angle, Color color) {
    final size = MediaQuery.of(context).size.shortestSide * 0.4;
    final radius = size / 2 - 20;
    
    return Positioned(
      left: size / 2 + radius * sin(angle * pi / 180) - 10,
      top: size / 2 - radius * cos(angle * pi / 180) - 10,
      child: Transform.rotate(
        angle: angle * pi / 180,
        child: Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
  
  List<Widget> _buildDegreeMarkers() {
    final size = MediaQuery.of(context).size.shortestSide * 0.4;
    final markers = <Widget>[];
    
    for (int i = 0; i < 360; i += 30) {
      final isMajor = i % 90 == 0;
      final markerLength = isMajor ? 15.0 : 8.0;
      final markerWidth = isMajor ? 3.0 : 1.0;
      final markerColor = isMajor ? Colors.blue : Colors.grey;
      
      markers.add(
        Positioned(
          left: size / 2 - markerWidth / 2,
          top: 2,
          child: Transform.rotate(
            angle: i * pi / 180,
            child: Container(
              width: markerWidth,
              height: markerLength,
              color: markerColor,
            ),
          ),
        ),
      );
    }
    
    return markers;
  }
}