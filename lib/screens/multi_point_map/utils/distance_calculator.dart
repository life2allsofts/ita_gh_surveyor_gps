import 'dart:math';
import 'package:ita_gh_surveyor_gps/models/feature.dart';

class DistanceCalculator {
  /// Convert coordinates from feet to meters
  /// This assumes your coordinate system uses feet (Ghana Grid)
  static double _feetToMeters(double feet) {
    // Conversion factor: 1 foot = 0.3048 meters
    const feetToMetersFactor = 0.3048;
    return feet * feetToMetersFactor;
  }

  /// Calculate total distance in meters (converting from feet coordinates)
  static double calculateTotalDistance(List<Feature> points) {
    if (points.length < 2) return 0;

    double totalDistanceMeters = 0;
    for (int i = 0; i < points.length - 1; i++) {
      totalDistanceMeters += calculateDistanceMeters(
        points[i].lat,
        points[i].lon,
        points[i + 1].lat,
        points[i + 1].lon,
      );
    }
    return totalDistanceMeters;
  }

  /// Calculate distance in meters between two points (coordinates in feet)
  static double calculateDistanceMeters(
    double x1Feet, // lat coordinate in feet
    double y1Feet, // lon coordinate in feet  
    double x2Feet,
    double y2Feet,
  ) {
    // Convert from feet to meters
    final x1Meters = _feetToMeters(x1Feet);
    final y1Meters = _feetToMeters(y1Feet);
    final x2Meters = _feetToMeters(x2Feet);
    final y2Meters = _feetToMeters(y2Feet);
    
    // Euclidean distance in meters: √((x2-x1)² + (y2-y1)²)
    final dx = x2Meters - x1Meters;
    final dy = y2Meters - y1Meters;
    
    return sqrt(dx * dx + dy * dy);
  }

  /// Calculate total distance in kilometers
  static double calculateTotalDistanceKm(List<Feature> points) {
    return calculateTotalDistance(points) / 1000;
  }

  /// Get range/extent in meters (converted from feet)
  static String getLatRangeMeters(List<Feature> points) {
    if (points.isEmpty) return '0';

    double minLat = points.first.lat;
    double maxLat = points.first.lat;

    for (var point in points) {
      minLat = min(minLat, point.lat);
      maxLat = max(maxLat, point.lat);
    }

    final rangeFeet = maxLat - minLat;
    final rangeMeters = _feetToMeters(rangeFeet);
    
    return rangeMeters.toStringAsFixed(2);
  }

  /// Get range/extent in meters (converted from feet)
  static String getLonRangeMeters(List<Feature> points) {
    if (points.isEmpty) return '0';

    double minLon = points.first.lon;
    double maxLon = points.first.lon;

    for (var point in points) {
      minLon = min(minLon, point.lon);
      maxLon = max(maxLon, point.lon);
    }

    final rangeFeet = maxLon - minLon;
    final rangeMeters = _feetToMeters(rangeFeet);
    
    return rangeMeters.toStringAsFixed(2);
  }

  /// For backward compatibility
  static String getLatRange(List<Feature> points) => getLatRangeMeters(points);
  static String getLonRange(List<Feature> points) => getLonRangeMeters(points);
}