import 'dart:async';
import 'package:geolocator/geolocator.dart';


class GpsManager {
  static Future<GpsStatus> checkGpsStatus() async {
    try {
      final isGpsEnabled = await Geolocator.isLocationServiceEnabled();
      var permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      return GpsStatus(
        isEnabled: isGpsEnabled,
        hasPermission: permission == LocationPermission.whileInUse || 
                      permission == LocationPermission.always,
        permissionLevel: permission,
      );
    } catch (e) {
      return GpsStatus(
        isEnabled: false,
        hasPermission: false,
        error: e.toString(),
      );
    }
  }
  
  static Future<Position?> getCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('GPS location error: $e');
      return null;
    }
  }
  
  static Stream<Position> getPositionStream() {
    // For position stream, we need to specify location settings
    final locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 1, // Update every 1 meter movement
    );
    
    return Geolocator.getPositionStream(
      locationSettings: locationSettings,
    );
  }
}

class GpsStatus {
  final bool isEnabled;
  final bool hasPermission;
  final LocationPermission? permissionLevel;
  final String? error;
  
  GpsStatus({
    required this.isEnabled,
    required this.hasPermission,
    this.permissionLevel,
    this.error,
  });
  
  bool get canUseGps => isEnabled && hasPermission;
}