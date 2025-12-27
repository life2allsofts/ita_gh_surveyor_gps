
import 'package:latlong2/latlong.dart';
class Feature {
  final String id;
  final double lat;
  final double lon;
  final String? town;
  final Map<String, dynamic> properties;
  final String coordinateSystem; // 'geographic' or 'grid' or 'unknown'
  final bool isInFeet; // true if coordinates are in feet units

  Feature({
    required this.id,
    required this.lat,
    required this.lon,
    this.town,
    required this.properties,
    this.coordinateSystem = 'unknown',
    this.isInFeet = false,
  });

  factory Feature.fromGeoJson(Map<String, dynamic> json, bool isReverseConversion) {
    final coords = json['geometry']['coordinates'];
    final props = json['properties'] ?? {};
    
    // Determine coordinate system and units based on conversion direction
    String coordinateSystem = 'unknown';
    bool isInFeet = false;
    
    if (isReverseConversion) {
      // Grid to Geo conversion: output is geographic coordinates (lat/lon in degrees)
      coordinateSystem = 'geographic';
      isInFeet = false; // Geographic coordinates are in degrees, not feet
    } else {
      // Geo to Grid conversion: output is grid coordinates
      coordinateSystem = 'grid';
      
      // Check if properties indicate feet units
      // Look for feet values in properties
      final hasFeetValues = props.containsKey('easting_ft') || 
                           props.containsKey('northing_ft') ||
                           (props['easting']?.toString().contains('.') ?? false) ||
                           (props['northing']?.toString().contains('.') ?? false);
      
      // Check coordinate values themselves
      final latValue = coords[1]?.toDouble() ?? 0.0;
      final lonValue = coords[0]?.toDouble() ?? 0.0;
      
      // Geographic coordinates are typically: lat between -90 to 90, lon between -180 to 180
      // Grid coordinates are typically much larger
      final looksLikeGeographic = latValue.abs() <= 90.0 && lonValue.abs() <= 180.0;
      
      if (!looksLikeGeographic) {
        // Large values likely in feet (Ghana Grid typically 400,000+)
        isInFeet = true;
      } else if (hasFeetValues) {
        // Properties indicate feet units
        isInFeet = true;
      }
    }
    
    return Feature(
      id: props['\ufeffid']?.toString() ?? props['id']?.toString() ?? 'N/A',
      lat: coords[1]?.toDouble() ?? 0.0,
      lon: coords[0]?.toDouble() ?? 0.0,
      town: props['town']?.toString() ?? props['location']?.toString(),
      properties: props,
      coordinateSystem: coordinateSystem,
      isInFeet: isInFeet,
    );
  }

  // Helper for search
  bool matchesQuery(String query) {
    final lowerQuery = query.toLowerCase();
    return id.toLowerCase().contains(lowerQuery) || 
           (town?.toLowerCase().contains(lowerQuery) ?? false);
  }

  // Get coordinate info for debugging
  String get coordinateInfo {
    return 'System: $coordinateSystem, In Feet: $isInFeet, Values: ($lat, $lon)';
  }

  // Check if coordinates are likely in meters (grid but not feet)
  bool get isInMeters {
    if (coordinateSystem == 'grid' && !isInFeet) {
      return true;
    }
    
    // Check values: meters are typically smaller than feet but larger than degrees
    final isLargeValue = lat.abs() > 1000 || lon.abs() > 1000;
    return isLargeValue && !isInFeet;
  }

  // Get converted coordinates in meters (if needed)
  LatLng get coordinatesInMeters {
    if (!isInFeet) {
      // Already in meters or degrees
      return LatLng(lat, lon);
    }
    
    // Convert feet to meters
    const feetToMeters = 0.3048;
    return LatLng(lat * feetToMeters, lon * feetToMeters);
  }

  // Get converted coordinates in feet (if needed)
  LatLng get coordinatesInFeet {
    if (isInFeet) {
      // Already in feet
      return LatLng(lat, lon);
    }
    
    // Convert meters to feet
    const metersToFeet = 3.28084;
    return LatLng(lat * metersToFeet, lon * metersToFeet);
  }
}