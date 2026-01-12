import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:latlong2/latlong.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';

// Models
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/models/navigation_state.dart';

// Utils
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/utils/navigation_calculator.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/utils/coordinate_extractor.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/utils/gps_manager.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/utils/bearing_distance_calculator.dart';

class NavigationController {
  NavigationState _state = NavigationState();
  final Feature targetPoint;
  final bool useGridCoordinates;
  
  Timer? _updateTimer;
  StreamSubscription<MagnetometerEvent>? _magnetometerSubscription;
  double? _deviceHeading;
  late LatLng _targetGeographic;
  
  // Getters for UI
  bool get isNavigating => _state.isNavigating;
  bool get hasArrived => _state.hasArrived;
  bool get isSimulationMode => _state.isSimulationMode;
  String get selectedUnit => _state.selectedUnit;
  Map<String, dynamic>? get navigationData => _state.navigationData;
  double? get gpsAccuracy => _state.gpsAccuracy;
  LatLng? get currentLocation => _state.currentLocation;
  double? get deltaX => _state.deltaX;
  double? get deltaY => _state.deltaY;
  double? get deviceHeading => _deviceHeading;
  
  List<String> get units => ['Meters', 'Feet', 'Kilometers', 'Miles'];
  
  NavigationController({
    required this.targetPoint,
    required this.useGridCoordinates,
  });
  
  void initialize() {
    _targetGeographic = CoordinateExtractor.extractGeographicCoordinates(
      targetPoint,
      useGridCoordinates,
    );
    _startMagnetometer();
    _checkGpsStatus();
  }
  
  void dispose() {
    _updateTimer?.cancel();
    _magnetometerSubscription?.cancel();
  }
  
  // ==================== MAGNETOMETER ====================
  
  void _startMagnetometer() {
    _magnetometerSubscription = magnetometerEvents.listen((event) {
      final heading = atan2(event.y, event.x) * (180 / pi);
      _deviceHeading = (heading + 360) % 360;
    });
  }
  
  // ==================== GPS & NAVIGATION ====================
  
  Future<void> _checkGpsStatus() async {
    final gpsStatus = await GpsManager.checkGpsStatus();
    
    _state = _state.copyWith(
      gpsEnabled: gpsStatus.canUseGps,
      isSimulationMode: !gpsStatus.canUseGps,
    );
    
    if (gpsStatus.canUseGps) {
      await _getCurrentGpsLocation();
    } else {
      _useSimulationLocation();
    }
  }
  
  Future<void> _getCurrentGpsLocation() async {
    final position = await GpsManager.getCurrentPosition();
    
    if (position != null) {
      _state = _state.copyWith(
        lastGpsPosition: position,
        gpsAccuracy: position.accuracy,
        currentLocation: LatLng(position.latitude, position.longitude),
        isSimulationMode: false,
      );
      
      _calculateNavigation();
    } else {
      _useSimulationLocation();
    }
  }
  
  void _useSimulationLocation() {
    // Start simulation 100m away from target (for testing)
    _state = _state.copyWith(
      currentLocation: LatLng(
        _targetGeographic.latitude + 0.0009, // ~100m North
        _targetGeographic.longitude + 0.0009, // ~100m East
      ),
      isSimulationMode: true,
      gpsAccuracy: 5.0, // Simulated accuracy for testing
    );
    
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
    
    const moveDistance = 1.0; // meters per update
    
    // Move toward target in geographic coordinates
    final newLocation = NavigationCalculator.moveInGeographicDirection(
      _state.currentLocation!,
      moveDistance,
      _state.navigationData!['bearingDegrees'] as double,
    );
    
    _state = _state.copyWith(
      currentLocation: newLocation,
      simulationX: newLocation.longitude,
      simulationY: newLocation.latitude,
    );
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
    
    _state = _state.copyWith(
      navigationData: {
        ...result,
        'displayDistance': displayDistance,
      },
      deltaX: result['deltaXMeters'] as double,
      deltaY: result['deltaYMeters'] as double,
      hasArrived: (result['distanceMeters'] as double) <= 5.0,
    );
  }
  
  void _onArrival() {
    _state = _state.copyWith(hasArrived: true);
    
    // Vibrate device
    Vibration.vibrate(duration: 1000);
  }
  
  // ==================== PUBLIC METHODS ====================
  
  void toggleNavigation() {
    _state = _state.copyWith(isNavigating: !_state.isNavigating);
    
    if (_state.isNavigating) {
      _startLocationUpdates();
    } else {
      _updateTimer?.cancel();
    }
  }
  
  void resetNavigation() {
    _state = NavigationState();
    _calculateNavigation();
  }
  
  void toggleGpsMode() {
    if (_state.gpsEnabled) {
      _state = _state.copyWith(isSimulationMode: !_state.isSimulationMode);
      
      if (!_state.isSimulationMode) {
        _getCurrentGpsLocation();
      } else {
        _useSimulationLocation();
      }
    } else {
      _checkGpsStatus();
    }
  }
  
  void updateUnit(String newUnit) {
    if (_state.navigationData != null) {
      final distanceMeters = _state.navigationData!['distanceMeters'] as double;
      final displayDistance = BearingDistanceCalculator.convertDistance(
        distanceMeters,
        newUnit,
      );
      
      _state = _state.copyWith(
        selectedUnit: newUnit,
        navigationData: {
          ..._state.navigationData!,
          'displayDistance': displayDistance,
        },
      );
    }
  }
  
  void calibrateCompass() {
    // This would typically show a dialog
    // For now, just log it
    print('Compass calibration requested');
  }
  
  void completeNavigation(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Navigation complete!'),
        backgroundColor: Colors.green,
      ),
    );
  }
  
  // ==================== HELPER METHODS ====================
  
  String getAccuracyTips(double accuracy) {
    if (accuracy < 10) return 'Good conditions for navigation';
    if (accuracy < 30) return 'Move to open area for better accuracy';
    return 'Poor GPS signal. Check location settings';
  }
  
  // For testing/development
  void simulateLocation(LatLng location) {
    _state = _state.copyWith(
      currentLocation: location,
      isSimulationMode: true,
    );
    _calculateNavigation();
  }
}