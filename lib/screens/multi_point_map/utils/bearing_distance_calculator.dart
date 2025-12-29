import 'dart:math';
import 'package:latlong2/latlong.dart';

class BearingDistanceCalculator {
  /// Calculate bearing and distance between two points in grid coordinates
  static Map<String, dynamic> calculateBearingAndDistance(
    LatLng from,
    LatLng to,
    bool coordinatesInFeet,
    String outputUnit,
  ) {
    // Get coordinates in meters
    final fromMeters = _convertToMeters(from, coordinatesInFeet);
    final toMeters = _convertToMeters(to, coordinatesInFeet);
    
    // Calculate differences
    final dx = toMeters.longitude - fromMeters.longitude; // ΔX
    final dy = toMeters.latitude - fromMeters.latitude;   // ΔY
    
    // Calculate distance in meters
    final distanceMeters = sqrt(dx * dx + dy * dy);
    
    // Convert to requested unit
    final distance = convertDistance(distanceMeters, outputUnit);
    
    // Calculate bearing in degrees
    final bearingDegrees = _calculateBearing(dx, dy);
    
    // Convert bearing to DMS (Degrees, Minutes, Seconds)
    final bearingDMS = _decimalToDMS(bearingDegrees);
    
    // Calculate quadrant bearing
    final quadrantBearing = _calculateQuadrantBearing(dx, dy, bearingDegrees);
    
    return {
      'dx': dx,
      'dy': dy,
      'distanceMeters': distanceMeters,
      'distance': distance,
      'bearingDegrees': bearingDegrees,
      'bearingDMS': bearingDMS,
      'quadrantBearing': quadrantBearing,
      'outputUnit': outputUnit,
      'coordinatesInFeet': coordinatesInFeet,
    };
  }
  
  /// Convert coordinates to meters if they're in feet
  static LatLng _convertToMeters(LatLng point, bool coordinatesInFeet) {
    if (!coordinatesInFeet) return point;
    
    const feetToMeters = 0.3048;
    return LatLng(
      point.latitude * feetToMeters,
      point.longitude * feetToMeters,
    );
  }
  
  /// Convert distance to requested unit (PUBLIC - changed from private)
  static double convertDistance(double distanceMeters, String unit) {
    switch (unit) {
      case 'Meters':
        return distanceMeters;
      case 'Feet':
        return distanceMeters * 3.28084;
      case 'Kilometers':
        return distanceMeters / 1000;
      case 'Miles':
        return distanceMeters * 0.000621371;
      default:
        return distanceMeters;
    }
  }
  
  /// Calculate bearing in degrees (0° = North, 90° = East, etc.)
  static double _calculateBearing(double dx, double dy) {
    if (dx == 0 && dy == 0) return 0;
    
    // Calculate bearing from North (0° to 360°)
    var bearing = atan2(dx, dy) * (180 / pi);
    
    // Convert to 0-360 range
    if (bearing < 0) bearing += 360;
    
    return bearing;
  }
  
  /// Calculate quadrant bearing (N45°E, S30°W, etc.)
  static String _calculateQuadrantBearing(double dx, double dy, double bearingDegrees) {
    // Determine quadrant
    if (dx >= 0 && dy >= 0) {
      // NE quadrant
      final angle = bearingDegrees;
      return 'N${angle.toStringAsFixed(4)}°E';
    } else if (dx < 0 && dy >= 0) {
      // NW quadrant
      final angle = 360 - bearingDegrees;
      return 'N${angle.toStringAsFixed(4)}°W';
    } else if (dx < 0 && dy < 0) {
      // SW quadrant
      final angle = bearingDegrees - 180;
      return 'S${angle.toStringAsFixed(4)}°W';
    } else {
      // SE quadrant
      final angle = 180 - bearingDegrees;
      return 'S${angle.toStringAsFixed(4)}°E';
    }
  }
  
  /// Convert decimal degrees to Degrees, Minutes, Seconds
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
  
  /// Calculate all bearings and distances for a polygon
  /// Returns: Regular lines (1→2, 2→3, etc.) + Closing line (last→first)
  static List<Map<String, dynamic>> calculatePolygonBearingsDistances(
    List<LatLng> points,
    bool coordinatesInFeet,
    String outputUnit,
  ) {
    final List<Map<String, dynamic>> results = [];
    
    if (points.length < 2) return results;
    
    // Calculate regular lines (point 1→2, 2→3, etc.)
    for (int i = 0; i < points.length - 1; i++) {
      final from = points[i];
      final to = points[i + 1];
      
      final calculation = calculateBearingAndDistance(
        from,
        to,
        coordinatesInFeet,
        outputUnit,
      );
      
      results.add({
        'lineNumber': i + 1,
        'fromIndex': i,
        'toIndex': i + 1,
        'fromPoint': from,
        'toPoint': to,
        'isClosingLine': false,
        ...calculation,
      });
    }
    
    // Calculate closing line (last point to first point)
    if (points.length >= 2) {
      final from = points.last;
      final to = points.first;
      
      final calculation = calculateBearingAndDistance(
        from,
        to,
        coordinatesInFeet,
        outputUnit,
      );
      
      results.add({
        'lineNumber': results.length + 1,
        'fromIndex': points.length - 1,
        'toIndex': 0,
        'fromPoint': from,
        'toPoint': to,
        'isClosingLine': true,
        ...calculation,
      });
    }
    
    return results;
  }
  
  /// Get unit abbreviation
  static String getUnitAbbreviation(String unit) {
    switch (unit) {
      case 'Meters': return 'm';
      case 'Feet': return 'ft';
      case 'Kilometers': return 'km';
      case 'Miles': return 'mi';
      default: return 'm';
    }
  }
  
  /// Format distance for display
  static String formatDistance(double distance, String unit) {
    final abbreviation = getUnitAbbreviation(unit);
    return '${distance.toStringAsFixed(3)} $abbreviation';
  }
  
  /// Calculate total perimeter from calculations list
  static double calculateTotalPerimeter(List<Map<String, dynamic>> calculations) {
    double total = 0;
    for (final calc in calculations) {
      total += calc['distance'] as double;
    }
    return total;
  }
  
  /// Convert geographic coordinates to grid (simple approximation)
  /// Note: For accurate conversion, use proper projection library
  static LatLng geographicToGridApprox(LatLng geographic) {
    // Simple approximation: 1 degree ≈ 111km
    // This is for testing/demo purposes only
    // In production, use proper UTM or Ghana Grid conversion
    return LatLng(
      geographic.latitude * 111320,  // Convert degrees to meters approx
      geographic.longitude * 111320 * cos(geographic.latitude * pi / 180),
    );
  }
}