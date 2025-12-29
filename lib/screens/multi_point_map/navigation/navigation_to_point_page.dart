import 'dart:math';
import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/utils/bearing_distance_calculator.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:latlong2/latlong.dart';
import 'package:vibration/vibration.dart';
import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

// Import refactored components
import 'models/navigation_state.dart';
import 'utils/navigation_calculator.dart';
import 'utils/coordinate_extractor.dart';
import 'utils/gps_manager.dart';
import 'widgets/target_point_card.dart';
import 'widgets/navigation_status_card.dart';
import 'widgets/bearing_display_card.dart';
import 'widgets/coordinate_display_card.dart';
import 'widgets/compass_widget.dart';

class NavigationToPointPage extends StatefulWidget {
  final Feature targetPoint;
  final List<Feature> allPoints;
  final String title;
  final bool useGridCoordinates;

  const NavigationToPointPage({
    super.key,
    required this.targetPoint,
    required this.allPoints,
    required this.title,
    required this.useGridCoordinates,
  });

  @override
  State<NavigationToPointPage> createState() => _NavigationToPointPageState();
}

class _NavigationToPointPageState extends State<NavigationToPointPage> {
  late NavigationState _state;
  Timer? _updateTimer;
  final List<String> _units = ['Meters', 'Feet', 'Kilometers', 'Miles'];
  StreamSubscription<MagnetometerEvent>? _magnetometerSubscription;
  double? _deviceHeading;
  
  // Target coordinates (cached)
  late LatLng _targetGeographic;

  @override
  void initState() {
    super.initState();
    _state = NavigationState();
    _targetGeographic = CoordinateExtractor.extractGeographicCoordinates(
      widget.targetPoint,
      widget.useGridCoordinates,
    );
    _startMagnetometer();
    _initializeNavigation();
    _checkGpsStatus();
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    _magnetometerSubscription?.cancel();
    super.dispose();
  }

  void _startMagnetometer() {
    _magnetometerSubscription = magnetometerEvents.listen((event) {
      // Calculate heading from magnetometer (simplified)
      final heading = atan2(event.y, event.x) * (180 / pi);
      setState(() {
        _deviceHeading = (heading + 360) % 360;
      });
    });
  }

  Future<void> _checkGpsStatus() async {
    final gpsStatus = await GpsManager.checkGpsStatus();
    
    setState(() {
      _state = _state.copyWith(
        gpsEnabled: gpsStatus.canUseGps,
        isSimulationMode: !gpsStatus.canUseGps,
      );
    });
    
    if (gpsStatus.canUseGps) {
      await _getCurrentGpsLocation();
    } else {
      _useSimulationLocation();
    }
  }

  Future<void> _getCurrentGpsLocation() async {
    final position = await GpsManager.getCurrentPosition();
    
    if (position != null) {
      setState(() {
        _state = _state.copyWith(
          lastGpsPosition: position,
          gpsAccuracy: position.accuracy,
          currentLocation: LatLng(position.latitude, position.longitude),
          isSimulationMode: false,
        );
      });
      
      _calculateNavigation();
    } else {
      _useSimulationLocation();
    }
  }

  void _useSimulationLocation() {
    // Start simulation 100m away from target (for testing)
    setState(() {
      _state = _state.copyWith(
        currentLocation: LatLng(
          _targetGeographic.latitude + 0.0009, // ~100m North
          _targetGeographic.longitude + 0.0009, // ~100m East
        ),
        isSimulationMode: true,
        gpsAccuracy: 5.0, // Simulated accuracy for testing
      );
    });
    
    _calculateNavigation();
  }

  void _initializeNavigation() {
    _calculateNavigation();
  }

  void _startLocationUpdates() {
    _updateTimer?.cancel();
    
    _updateTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      if (!_state.isNavigating) return;
      
      if (_state.gpsEnabled && !_state.isSimulationMode) {
        await _getCurrentGpsLocation();
      } else {
        _updateSimulationLocation();
      }
      
      _calculateNavigation();
      
      // Check if arrived
      if (_state.navigationData != null) {
        final distanceMeters = _state.navigationData!['distanceMeters'] as double;
        if (distanceMeters <= 5.0 && !_state.hasArrived) {
          _onArrival();
        }
      }
    });
  }

  void _updateSimulationLocation() {
    if (_state.navigationData == null || _state.currentLocation == null) return;
    
    final moveDistance = 1.0; // meters per update
    
    // Move toward target in geographic coordinates
    final newLocation = NavigationCalculator.moveInGeographicDirection(
      _state.currentLocation!,
      moveDistance,
      _state.navigationData!['bearingDegrees'] as double,
    );
    
    setState(() {
      _state = _state.copyWith(
        currentLocation: newLocation,
        simulationX: newLocation.longitude,
        simulationY: newLocation.latitude,
      );
    });
  }

  void _calculateNavigation() {
    if (_state.currentLocation == null) return;
    
    final result = NavigationCalculator.calculateGeographicBearingDistance(
      _state.currentLocation!,
      _targetGeographic,
    );
    
    // Convert distance to selected unit for display
    final displayDistance = BearingDistanceCalculator.convertDistance(
      result['distanceMeters'] as double,
      _state.selectedUnit,
    );
    
    setState(() {
      _state = _state.copyWith(
        navigationData: {
          ...result,
          'displayDistance': displayDistance,
        },
        deltaX: result['deltaXMeters'] as double,
        deltaY: result['deltaYMeters'] as double,
        hasArrived: (result['distanceMeters'] as double) <= 5.0,
      );
    });
  }

  void _onArrival() {
    setState(() {
      _state = _state.copyWith(hasArrived: true);
    });
    
    // Vibrate device
    Vibration.vibrate(duration: 1000);
    
    // Show arrival alert
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎯 Arrived at target point!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _toggleNavigation() {
    setState(() {
      _state = _state.copyWith(isNavigating: !_state.isNavigating);
    });
    
    if (_state.isNavigating) {
      _startLocationUpdates();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🚀 Navigation started'),
          backgroundColor: Colors.blue,
        ),
      );
    } else {
      _updateTimer?.cancel();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⏸️ Navigation paused'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _resetNavigation() {
    setState(() {
      _state = NavigationState();
    });
    _initializeNavigation();
  }

  void _toggleGpsMode() {
    if (_state.gpsEnabled) {
      setState(() {
        _state = _state.copyWith(isSimulationMode: !_state.isSimulationMode);
      });
      
      if (!_state.isSimulationMode) {
        _getCurrentGpsLocation();
      } else {
        _useSimulationLocation();
      }
    } else {
      _checkGpsStatus();
    }
  }

  void _calibrateCompass() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Calibrate Compass'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.compass_calibration, size: 60, color: Colors.blue),
            const SizedBox(height: 16),
            const Text(
              'For accurate compass readings:\n\n'
              '1. Hold phone level\n'
              '2. Wave in figure-8 pattern\n'
              '3. Rotate 360 degrees\n'
              '4. Avoid metal objects',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Image.asset(
              'assets/compass_calibration.png', // Add this image to your assets
              height: 100,
              fit: BoxFit.contain,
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

  void _updateUnit(String newUnit) {
    if (_state.navigationData != null) {
      final distanceMeters = _state.navigationData!['distanceMeters'] as double;
      final displayDistance = BearingDistanceCalculator.convertDistance(
        distanceMeters,
        newUnit,
      );
      
      setState(() {
        _state = _state.copyWith(
          selectedUnit: newUnit,
          navigationData: {
            ..._state.navigationData!,
            'displayDistance': displayDistance,
          },
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: AppColors.darkRed,
        actions: [
          // Calibration button
          IconButton(
            icon: const Icon(Icons.compass_calibration),
            onPressed: _calibrateCompass,
            tooltip: 'Calibrate Compass',
            color: Colors.blue,
          ),
          // Unit selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DropdownButton<String>(
              value: _state.selectedUnit,
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              dropdownColor: AppColors.darkRed,
              underline: Container(),
              onChanged: (String? newValue) {
                if (newValue != null) _updateUnit(newValue);
              },
              items: _units.map((value) => DropdownMenuItem<String>(
                value: value,
                child: Text(value, style: const TextStyle(color: Colors.white)),
              )).toList(),
            ),
          ),
          IconButton(
            icon: Icon(_state.isSimulationMode ? Icons.gps_off : Icons.gps_fixed),
            onPressed: _toggleGpsMode,
            tooltip: _state.isSimulationMode ? 'Switch to GPS' : 'Switch to Simulation',
            color: _state.isSimulationMode ? Colors.orange : Colors.green,
          ),
          IconButton(
            icon: Icon(_state.isNavigating ? Icons.pause : Icons.play_arrow),
            onPressed: _toggleNavigation,
            tooltip: _state.isNavigating ? 'Pause Navigation' : 'Start Navigation',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetNavigation,
            tooltip: 'Reset Navigation',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GPS Status Card with Accuracy Indicator
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          _state.isSimulationMode ? Icons.gps_off : Icons.gps_fixed,
                          size: 24,
                          color: _state.isSimulationMode ? Colors.orange : Colors.green,
                        ),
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
                                _state.isSimulationMode ? 'Simulation Mode' : 'GPS Active',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _state.isSimulationMode ? Colors.orange : Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: _toggleGpsMode,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[50],
                            foregroundColor: Colors.blue[700],
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          ),
                          child: Text(_state.isSimulationMode ? 'Use GPS' : 'Use Sim'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    // Accuracy Indicator (A & B improvements)
                    if (_state.gpsAccuracy != null && !_state.isSimulationMode)
                      _buildAccuracyIndicator(_state.gpsAccuracy!),
                    
                    if (_state.isSimulationMode)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange[200]!),
                        ),
                        child: const Text(
                          'Simulation: Starting 100m away from target for testing',
                          style: TextStyle(fontSize: 12, color: Colors.orange),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Target Point Card
            TargetPointCard(
              targetPoint: widget.targetPoint,
              useGridCoordinates: widget.useGridCoordinates,
            ),
            
            const SizedBox(height: 16),
            
            // Navigation Status Card
            NavigationStatusCard(
              isNavigating: _state.isNavigating,
              hasArrived: _state.hasArrived,
              navigationData: _state.navigationData,
              selectedUnit: _state.selectedUnit,
            ),
            
            const SizedBox(height: 16),
            
            // Navigation Data Cards
            if (_state.navigationData != null) ...[
              // Bearing Display with Compass
              BearingDisplayCard(
                navigationData: _state.navigationData!,
                child: Column(
                  children: [
                    CompassWidget(
                      targetBearing: _state.navigationData!['bearingDegrees'] as double,
                      deviceHeading: _deviceHeading,
                    ),
                    const SizedBox(height: 8),
                    if (_deviceHeading != null)
                      Text(
                        'Device heading: ${_deviceHeading!.toStringAsFixed(1)}°',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // ΔX and ΔY Display
              if (_state.deltaX != null && _state.deltaY != null)
                CoordinateDisplayCard(
                  deltaX: _state.deltaX!,
                  deltaY: _state.deltaY!,
                  unit: 'm',
                  description: 'MOVE DIRECTIONS (in meters)',
                ),
              
              const SizedBox(height: 16),
              
              // Current Location Card
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CURRENT LOCATION',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_state.currentLocation != null) ...[
                        _buildInfoRow('Latitude:', '${_state.currentLocation!.latitude.toStringAsFixed(6)}°'),
                        _buildInfoRow('Longitude:', '${_state.currentLocation!.longitude.toStringAsFixed(6)}°'),
                        if (_state.lastGpsPosition != null)
                          _buildInfoRow('GPS Time:', _state.lastGpsPosition!.timestamp.toLocal().toString().split('.')[0]),
                        if (_state.isSimulationMode)
                          _buildInfoRow('Mode:', 'Simulation (100m from target)'),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 16),
            
            // Surveyor's Notes (C improvement)
            _buildSurveyorNotes(),
            
            const SizedBox(height: 16),
            
            // Instructions
            _buildInstructionsCard(),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
      floatingActionButton: _state.hasArrived
          ? FloatingActionButton.extended(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Navigation complete!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              icon: const Icon(Icons.check),
              label: const Text('Complete'),
              backgroundColor: Colors.green,
            )
          : FloatingActionButton.extended(
              onPressed: _toggleNavigation,
              icon: Icon(_state.isNavigating ? Icons.pause : Icons.navigation),
              label: Text(_state.isNavigating ? 'Pause' : 'Navigate'),
              backgroundColor: _state.isNavigating ? Colors.orange : Colors.blue,
            ),
    );
  }

  // A. Accuracy Indicator Widget
  Widget _buildAccuracyIndicator(double accuracy) {
    Color color;
    String text;
    IconData icon;
    
    if (accuracy < 10) {
      color = Colors.green;
      text = 'High Accuracy';
      icon = Icons.check_circle;
    } else if (accuracy < 30) {
      color = Colors.orange;
      text = 'Medium Accuracy';
      icon = Icons.info;
    } else {
      color = Colors.red;
      text = 'Low Accuracy';
      icon = Icons.warning;
    }
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('GPS Accuracy: ', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                    Text('±${accuracy.toStringAsFixed(1)}m', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
                  ],
                ),
                Text(text, style: TextStyle(fontSize: 12, color: color)),
                const SizedBox(height: 4),
                Text(
                  _getAccuracyTips(accuracy),
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  String _getAccuracyTips(double accuracy) {
    if (accuracy < 10) return 'Good conditions for navigation';
    if (accuracy < 30) return 'Move to open area for better accuracy';
    return 'Poor GPS signal. Check location settings';
  }

  // C. Surveyor's Notes Widget
  Widget _buildSurveyorNotes() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.yellow[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.yellow[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.notes, size: 16, color: Colors.orange),
              const SizedBox(width: 8),
              Text(
                '📋 Surveyor\'s Notes:',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange[800]),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('• Phone GPS accuracy: 3-30m under optimal conditions', style: TextStyle(fontSize: 11, color: Colors.grey[700])),
          Text('• Compass affected by metal/electronics - calibrate often', style: TextStyle(fontSize: 11, color: Colors.grey[700])),
          Text('• Use for reconnaissance, boundary marking requires RTK GPS', style: TextStyle(fontSize: 11, color: Colors.grey[700])),
          Text('• Simulation mode starts 100m from target for testing', style: TextStyle(fontSize: 11, color: Colors.grey[700])),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _calibrateCompass,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
            ),
            child: Text(
              'Tap to calibrate compass →',
              style: TextStyle(fontSize: 11, color: Colors.blue[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionsCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'INSTRUCTIONS',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.darkRed,
              ),
            ),
            const SizedBox(height: 8),
            const Text('• ΔX/ΔY show exact movement needed in meters'),
            const Text('• Positive ΔX: Move East, Negative: Move West'),
            const Text('• Positive ΔY: Move North, Negative: Move South'),
            const Text('• Compass arrow points to target direction'),
            const Text('• Device vibrates when within 5 meters'),
            const SizedBox(height: 8),
            Text(
              'ℹ️ Using WGS84 coordinates for accurate GPS navigation.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.blue[700],
                fontStyle: FontStyle.italic,
              ),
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