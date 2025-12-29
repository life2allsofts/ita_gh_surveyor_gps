import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:latlong2/latlong.dart';

class CoordinateExtractor {
  /// Extract geographic coordinates from a feature
  static LatLng extractGeographicCoordinates(Feature feature, bool useGridCoordinates) {
    if (useGridCoordinates) {
      // Feature is from Grid-to-Geo conversion
      if (feature.properties.containsKey('Original Latitude') && 
          feature.properties.containsKey('Original Longitude')) {
        final lat = double.tryParse(feature.properties['Original Latitude'].toString()) ?? 0;
        final lon = double.tryParse(feature.properties['Original Longitude'].toString()) ?? 0;
        return LatLng(lat, lon);
      } else {
        // Fallback: use geometry coordinates
        return LatLng(feature.lat, feature.lon);
      }
    } else {
      // Feature is from Geo-to-Grid conversion
      if (feature.properties.containsKey('latitude') && 
          feature.properties.containsKey('longitude')) {
        final lat = double.tryParse(feature.properties['latitude'].toString()) ?? 0;
        final lon = double.tryParse(feature.properties['longitude'].toString()) ?? 0;
        return LatLng(lat, lon);
      } else {
        // Fallback: use geometry coordinates
        return LatLng(feature.lat, feature.lon);
      }
    }
  }
  
  /// Extract grid coordinates info from a feature
  static Map<String, dynamic> extractGridCoordinatesInfo(Feature feature) {
    double easting = 0;
    double northing = 0;
    String unit = 'm';
    
    if (feature.properties.containsKey('easting_m') && 
        feature.properties.containsKey('northing_m')) {
      easting = double.tryParse(feature.properties['easting_m'].toString()) ?? 0;
      northing = double.tryParse(feature.properties['northing_m'].toString()) ?? 0;
      unit = 'm';
    } else if (feature.properties.containsKey('easting_ft') && 
               feature.properties.containsKey('northing_ft')) {
      easting = double.tryParse(feature.properties['easting_ft'].toString()) ?? 0;
      northing = double.tryParse(feature.properties['northing_ft'].toString()) ?? 0;
      unit = 'ft';
    }
    
    return {
      'easting': easting,
      'northing': northing,
      'unit': unit,
    };
  }
  
  /// Get display text for coordinate system
  static String getCoordinateSystemDisplay(bool useGridCoordinates, Feature feature) {
    if (useGridCoordinates) {
      return 'Grid → Geographic';
    } else {
      return 'Geographic → Grid';
    }
  }
}