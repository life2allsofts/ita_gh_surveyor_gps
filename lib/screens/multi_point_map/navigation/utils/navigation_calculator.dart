import 'dart:math';
import 'package:latlong2/latlong.dart';


class NavigationCalculator {
  static const double earthRadius = 6371000.0; // meters
  
  /// Calculate bearing and distance between geographic coordinates
  static Map<String, dynamic> calculateGeographicBearingDistance(
    LatLng fromGeo,
    LatLng toGeo,
  ) {
    // Convert to radians
    final lat1 = fromGeo.latitude * pi / 180;
    final lon1 = fromGeo.longitude * pi / 180;
    final lat2 = toGeo.latitude * pi / 180;
    final lon2 = toGeo.longitude * pi / 180;
    
    // Calculate differences
    final dlon = lon2 - lon1;
    final dlat = lat2 - lat1;
    
    // Haversine formula for distance
    final a = sin(dlat / 2) * sin(dlat / 2) +
             cos(lat1) * cos(lat2) * sin(dlon / 2) * sin(dlon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    final distanceMeters = earthRadius * c;
    
    // Calculate bearing
    final y = sin(dlon) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dlon);
    var bearingRad = atan2(y, x);
    var bearingDegrees = bearingRad * 180 / pi;
    
    // Convert to 0-360 range
    bearingDegrees = (bearingDegrees + 360) % 360;
    
    // Convert to DMS
    final bearingDMS = _decimalToDMS(bearingDegrees);
    
    // Calculate quadrant bearing
    final quadrantBearing = _calculateQuadrantBearing(dlon, dlat, bearingDegrees);
    
    // Calculate ΔX and ΔY in meters (approximate for short distances)
    final deltaXMeters = distanceMeters * sin(bearingRad);
    final deltaYMeters = distanceMeters * cos(bearingRad);
    
    return {
      'distanceMeters': distanceMeters,
      'bearingDegrees': bearingDegrees,
      'bearingRadians': bearingRad,
      'bearingDMS': bearingDMS,
      'quadrantBearing': quadrantBearing,
      'deltaXMeters': deltaXMeters,
      'deltaYMeters': deltaYMeters,
      'dlon': dlon,  // longitude difference in radians
      'dlat': dlat,  // latitude difference in radians
    };
  }
  
  static String _decimalToDMS(double decimalDegree) {
    final isNegative = decimalDegree < 0;
    decimalDegree = decimalDegree.abs();
    
    final degrees = decimalDegree.floor();
    final minutesDecimal = (decimalDegree - degrees) * 60;
    final minutes = minutesDecimal.floor();
    final seconds = (minutesDecimal - minutes) * 60;
    
    final direction = isNegative ? '-' : '';
    return '${direction}${degrees.toString().padLeft(3, '0')}° '
           '${minutes.toString().padLeft(2, '0')}\' '
           '${seconds.toStringAsFixed(2).padLeft(5, '0')}"';
  }
  
  static String _calculateQuadrantBearing(double dlon, double dlat, double bearingDegrees) {
    // Determine quadrant
    if (dlon >= 0 && dlat >= 0) {
      final angle = bearingDegrees;
      return 'N${angle.toStringAsFixed(4)}°E';
    } else if (dlon < 0 && dlat >= 0) {
      final angle = 360 - bearingDegrees;
      return 'N${angle.toStringAsFixed(4)}°W';
    } else if (dlon < 0 && dlat < 0) {
      final angle = bearingDegrees - 180;
      return 'S${angle.toStringAsFixed(4)}°W';
    } else {
      final angle = 180 - bearingDegrees;
      return 'S${angle.toStringAsFixed(4)}°E';
    }
  }
  
  /// Calculate movement in geographic coordinates
  static LatLng moveInGeographicDirection(
    LatLng start,
    double distanceMeters,
    double bearingDegrees,
  ) {
    final bearingRad = bearingDegrees * pi / 180;
    final latRad = start.latitude * pi / 180;
    final lonRad = start.longitude * pi / 180;
    
    // Calculate new latitude
    final newLatRad = asin(
      sin(latRad) * cos(distanceMeters / earthRadius) +
      cos(latRad) * sin(distanceMeters / earthRadius) * cos(bearingRad)
    );
    
    // Calculate new longitude
    final newLonRad = lonRad + atan2(
      sin(bearingRad) * sin(distanceMeters / earthRadius) * cos(latRad),
      cos(distanceMeters / earthRadius) - sin(latRad) * sin(newLatRad)
    );
    
    return LatLng(
      newLatRad * 180 / pi,
      newLonRad * 180 / pi,
    );
  }
  
  /// Convert meters to degrees (approximate for small distances)
  static double metersToLatitudeDegrees(double meters) {
    return meters / 111320.0;
  }
  
  static double metersToLongitudeDegrees(double meters, double latitude) {
    return meters / (111320.0 * cos(latitude * pi / 180));
  }
}