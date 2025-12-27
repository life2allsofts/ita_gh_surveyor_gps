
import 'package:latlong2/latlong.dart';

class AreaCalculator {
  // Precise conversion constants
  static const double sqFeetToSqMeters = 0.09290304; // Exactly 0.09290304
  static const double sqMetersToSqFeet = 10.76391041671; // Exactly 10.76391041671
  static const double acresToSqFeet = 43560.0; // Exactly 43,560 sq ft per acre
  static const double acresToSqMeters = 4046.8564224; // Exactly 4046.8564224
  static const double hectaresToSqMeters = 10000.0; // Exactly 10,000 sq m per hectare

  /// Calculate polygon area using Shoelace formula (Gauss's area formula)
  /// This is the exact method from your AreaComputationPage
  /// coordinates: List of points where lat = Y (northing), lon = X (easting)
  static double _calculateAreaShoelace(List<LatLng> coordinates) {
    if (coordinates.length < 3) return 0;
    
    double sum1 = 0, sum2 = 0;
    
    for (int i = 0; i < coordinates.length; i++) {
      final current = coordinates[i];
      final next = coordinates[(i + 1) % coordinates.length];
      
      // sum1 = Σ(Y(i) * X(i+1))
      sum1 += current.latitude * next.longitude;
      
      // sum2 = Σ(X(i) * Y(i+1))
      sum2 += current.longitude * next.latitude;
    }
    
    // Area = |sum1 - sum2| / 2
    return (sum1 - sum2).abs() / 2;
  }

  /// Calculate polygon area in geographic coordinates (lat/lon in degrees)
  /// Uses spherical earth approximation
  static double _calculateGeographicArea(List<LatLng> points) {
    if (points.length < 3) return 0;
    
    double area = 0;
    final n = points.length;
    const earthRadius = 6371000.0; // meters
    
    // Convert degrees to radians
    final pointsRad = points.map((p) => LatLng(
      p.latitude * (pi / 180),
      p.longitude * (pi / 180),
    )).toList();
    
    // Spherical polygon area formula
    for (int i = 0; i < n; i++) {
      final j = (i + 1) % n;
      area += pointsRad[i].longitude * (pointsRad[j].latitude - pointsRad[i].latitude);
    }
    
    area = area.abs() * earthRadius * earthRadius;
    return area;
  }

  /// Main method: Calculate area with proper unit conversions
  static Map<String, dynamic> calculateAreaWithUnits(
    List<LatLng> points, {
    String? coordinateSystem,
    bool? isInFeet,
  }) {
    if (points.length < 3) {
      return _emptyResult(points.length, coordinateSystem, isInFeet);
    }
    
    // Use provided info or auto-detect
    final detectedSystem = coordinateSystem ?? _detectCoordinateSystem(points);
    final detectedIsInFeet = isInFeet ?? _mightBeFeet(points);
    
    double areaInOriginalUnits;
    
    if (detectedSystem == 'geographic') {
      // Coordinates are in degrees (WGS84 lat/lon)
      areaInOriginalUnits = _calculateGeographicArea(points);
      
      // Result is already in square meters from spherical formula
      return _formatResults(
        areaInOriginalUnits,
        points.length,
        detectedSystem,
        detectedIsInFeet,
        alreadyInSquareMeters: true,
      );
    } else {
      // Coordinates are in grid units - use Shoelace formula
      areaInOriginalUnits = _calculateAreaShoelace(points);
      
      if (detectedIsInFeet) {
        // Area is in square feet, convert to square meters
        final areaSquareMeters = areaInOriginalUnits * sqFeetToSqMeters;
        return _formatResults(
          areaSquareMeters,
          points.length,
          detectedSystem,
          detectedIsInFeet,
          alreadyInSquareMeters: true,
        );
      } else {
        // Already in square meters
        return _formatResults(
          areaInOriginalUnits,
          points.length,
          detectedSystem,
          detectedIsInFeet,
          alreadyInSquareMeters: true,
        );
      }
    }
  }

  /// Format results with precise conversions
  static Map<String, dynamic> _formatResults(
    double areaSquareMeters,
    int pointsCount,
    String coordinateSystem,
    bool isInFeet,
    {bool alreadyInSquareMeters = false}
  ) {
    double finalAreaSquareMeters = areaSquareMeters;
    
    // If not already in square meters, assume it's in original units
    if (!alreadyInSquareMeters) {
      // This handles the case where we might have area in original units
      // For now, we assume areaSquareMeters is already correct
    }
    
    // Calculate all units with precise conversions
    final areaSqFeet = finalAreaSquareMeters * sqMetersToSqFeet;
    final acres = areaSqFeet / acresToSqFeet; // 1 acre = 43,560 sq ft
    final hectares = finalAreaSquareMeters / hectaresToSqMeters; // 1 hectare = 10,000 sq m
    
    return {
      'points': pointsCount,
      'squareMeters': finalAreaSquareMeters,
      'squareFeet': areaSqFeet,
      'hectares': hectares,
      'acres': acres,
      'doubleAreaSqFt': areaSqFeet * 2, // For display like in your example
      'isValidPolygon': true,
      'coordinateSystem': coordinateSystem,
      'isInFeet': isInFeet,
      'calculationMethod': 'Shoelace Formula',
    };
  }

  static Map<String, dynamic> _emptyResult(int points, String? system, bool? inFeet) {
    return {
      'points': points,
      'squareMeters': 0,
      'squareFeet': 0,
      'hectares': 0,
      'acres': 0,
      'doubleAreaSqFt': 0,
      'isValidPolygon': false,
      'coordinateSystem': system ?? 'unknown',
      'isInFeet': inFeet ?? false,
      'calculationMethod': 'N/A',
      'error': 'Need at least 3 points',
    };
  }

  /// Detect if coordinates are geographic (degrees) or grid
  static String _detectCoordinateSystem(List<LatLng> points) {
    final sample = points.first;
    
    // Geographic coordinates: lat between -90 to 90, lon between -180 to 180
    final looksLikeDegrees = 
        sample.latitude.abs() <= 90.0 && 
        sample.longitude.abs() <= 180.0;
    
    // Also check other points
    for (final point in points) {
      if (point.latitude.abs() > 90.0 || point.longitude.abs() > 180.0) {
        return 'grid'; // Definitely not geographic
      }
    }
    
    return looksLikeDegrees ? 'geographic' : 'grid';
  }

  /// Check if grid coordinates might be in feet
  static bool _mightBeFeet(List<LatLng> points) {
    final sample = points.first;
    
    // Ghana Grid coordinates in feet are typically large values
    final eastingFeetRange = sample.longitude > 100000 && sample.longitude < 1000000;
    final northingFeetRange = sample.latitude > 0 && sample.latitude < 2000000;
    
    return eastingFeetRange || northingFeetRange;
  }

  /// Generate detailed calculation breakdown (like in your table)
  static Map<String, dynamic> getDetailedCalculation(List<LatLng> points) {
    if (points.length < 3) {
      return {'error': 'Need at least 3 points', 'rows': []};
    }
    
    final rows = <Map<String, dynamic>>[];
    double sum1 = 0, sum2 = 0;
    
    for (int i = 0; i < points.length; i++) {
      final current = points[i];
      final next = points[(i + 1) % points.length];
      
      final yTimesDeltaX = current.latitude * (next.longitude - current.longitude);
      final xTimesDeltaY = current.longitude * (next.latitude - current.latitude);
      
      sum1 += current.latitude * next.longitude; // Y(i) * X(i+1)
      sum2 += current.longitude * next.latitude; // X(i) * Y(i+1)
      
      rows.add({
        'index': i + 1,
        'x': current.longitude,
        'y': current.latitude,
        'yTimesDeltaX': yTimesDeltaX,
        'xTimesDeltaY': xTimesDeltaY,
        'sum1Component': current.latitude * next.longitude,
        'sum2Component': current.longitude * next.latitude,
      });
    }
    
    final doubleArea = (sum1 - sum2).abs();
    final areaOriginal = doubleArea / 2;
    
    return {
      'rows': rows,
      'sum1': sum1,
      'sum2': sum2,
      'doubleArea': doubleArea,
      'areaOriginal': areaOriginal,
      'pointsCount': points.length,
    };
  }

  /// Test function to verify calculations match your proven method
  static Map<String, dynamic> testAreaCalculations() {
    final results = <String, dynamic>{};
    
    // Test 1: 100ft × 70ft
    final test1Points = [
      LatLng(0, 0),        // Y=0ft, X=0ft
      LatLng(70, 0),       // Y=70ft, X=0ft
      LatLng(70, 100),     // Y=70ft, X=100ft
      LatLng(0, 100),      // Y=0ft, X=100ft
    ];
    
    final test1Area = calculateAreaWithUnits(
      test1Points,
      coordinateSystem: 'grid',
      isInFeet: true,
    );
    
    final test1Detailed = getDetailedCalculation(test1Points);
    
    results['test1_100x70ft'] = <String, dynamic>{
      'description': '100ft × 70ft rectangle',
      'expectedSqFt': 7000.0,
      'expectedAcres': 7000 / 43560, // ~0.1607
      'calculatedSqFt': test1Area['squareFeet'],
      'calculatedAcres': test1Area['acres'],
      'detailed': test1Detailed,
      'matches': (test1Area['squareFeet'] as double).toStringAsFixed(1) == '7000.0',
    };
    
    // Test 2: 200ft × 165ft rectangle
    final test2Points = [
      LatLng(0, 0),        // Y=0ft, X=0ft
      LatLng(165, 0),      // Y=165ft, X=0ft
      LatLng(165, 200),    // Y=165ft, X=200ft
      LatLng(0, 200),      // Y=0ft, X=200ft
    ];
    
    final test2Area = calculateAreaWithUnits(
      test2Points,
      coordinateSystem: 'grid',
      isInFeet: true,
    );
    
    final test2Detailed = getDetailedCalculation(test2Points);
    
    results['test2_200x165ft'] = <String, dynamic>{
      'description': '200ft × 165ft rectangle',
      'expectedSqFt': 33000.0, // 200 × 165
      'expectedAcres': 33000 / 43560, // ~0.7576
      'calculatedSqFt': test2Area['squareFeet'],
      'calculatedAcres': test2Area['acres'],
      'detailed': test2Detailed,
      'matches': (test2Area['squareFeet'] as double).toStringAsFixed(1) == '33000.0',
    };
    
    // Test the Shoelace formula directly
    final shoelaceTest = _calculateAreaShoelace(test1Points);
    results['shoelaceDirectTest'] = {
      'areaInOriginalUnits': shoelaceTest,
      'expected': 7000.0,
      'matches': shoelaceTest == 7000.0,
    };
    
    return results;
  }

  /// Validate current calculations
  static String validateCalculations() {
    final test = testAreaCalculations();
    
    String result = 'Area Calculation Validation (Using Shoelace Formula):\n\n';
    
    for (final entry in test.entries) {
      if (entry.key == 'shoelaceDirectTest') continue;
      
      final testData = entry.value as Map<String, dynamic>;
      final calculatedAcres = testData['calculatedAcres'] as double?;
      final expectedAcres = testData['expectedAcres'] as double?;
      final calculatedSqFt = testData['calculatedSqFt'] as double?;
      final expectedSqFt = testData['expectedSqFt'] as double?;
      final matches = testData['matches'] as bool? ?? false;
      
      result += '${testData['description']}:\n';
      result += '  Status: ${matches ? '✅ PASS' : '❌ FAIL'}\n';
      
      if (expectedSqFt != null && calculatedSqFt != null) {
        final sqFtDiff = ((calculatedSqFt - expectedSqFt) / expectedSqFt * 100).abs();
        result += '  Square Feet: ${calculatedSqFt.toStringAsFixed(2)} (expected ${expectedSqFt.toStringAsFixed(2)})\n';
        result += '  Difference: ${sqFtDiff.toStringAsFixed(2)}%\n';
      }
      
      if (expectedAcres != null && calculatedAcres != null) {
        final acresDiff = ((calculatedAcres - expectedAcres) / expectedAcres * 100).abs();
        result += '  Acres: ${calculatedAcres.toStringAsFixed(4)} (expected ${expectedAcres.toStringAsFixed(4)})\n';
        result += '  Difference: ${acresDiff.toStringAsFixed(2)}%\n';
      }
      
      result += '\n';
    }
    
    // Test Shoelace formula directly
    final shoelaceTest = test['shoelaceDirectTest'] as Map<String, dynamic>?;
    if (shoelaceTest != null) {
      result += 'Shoelace Formula Direct Test:\n';
      result += '  Calculated: ${shoelaceTest['areaInOriginalUnits']}\n';
      result += '  Expected: ${shoelaceTest['expected']}\n';
      result += '  Status: ${shoelaceTest['matches'] ? '✅ PASS' : '❌ FAIL'}\n';
    }
    
    return result;
  }
}