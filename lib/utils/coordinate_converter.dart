// utils/coordinate_converter.dart
class CoordinateConverter {
  /// Convert DMS components to Decimal Degrees
  static double dmsToDecimalDegrees(int degrees, int minutes, double seconds, 
                                   {String? hemisphere}) {
    double decimal = degrees.abs() + (minutes / 60.0) + (seconds / 3600.0);
    
    // Handle hemisphere for latitude (N/S) and longitude (E/W)
    if (hemisphere != null) {
      if (hemisphere == 'S' || hemisphere == 'W') {
        decimal = -decimal;
      }
    } else {
      // If no hemisphere provided, use sign of degrees
      decimal = degrees.isNegative ? -decimal : decimal;
    }
    
    return decimal;
  }

  /// Smart parser that auto-detects format
  static double parseCoordinateInput(String input) {
    // Remove any extra spaces
    String cleaned = input.trim();
    
    // Check if it's DMS format (contains degree symbol, minute, or second markers)
    if (cleaned.contains('°') || cleaned.contains("'") || cleaned.contains('"')) {
      return _parseDMSString(cleaned);
    }
    
    // Try decimal degrees
    try {
      return double.parse(cleaned);
    } catch (e) {
      throw FormatException('Invalid coordinate format: $cleaned');
    }
  }

  /// Parse DMS string in various formats
  static double _parseDMSString(String dmsString) {
    // Example formats: 
    // "5° 45' 30.5\" N"
    // "5 45 30.5 N" 
    // "5°45'30.5\"N"
    
    final regex = RegExp(r'''([NSWE]?)\s*([-]?\d+)[°\s]?\s*(\d+)['\s]?\s*([\d.]+)["\s]?\s*([NSWE]?)''');
    final match = regex.firstMatch(dmsString.toUpperCase());
    
    if (match == null) {
      throw FormatException('Invalid DMS format: $dmsString');
    }
    
    String hemisphere1 = match.group(1) ?? '';
    int degrees = int.parse(match.group(2)!);
    int minutes = int.parse(match.group(3)!);
    double seconds = double.parse(match.group(4)!);
    String hemisphere2 = match.group(5) ?? '';
    
    String hemisphere = hemisphere1.isNotEmpty ? hemisphere1 : hemisphere2;
    
    return dmsToDecimalDegrees(degrees, minutes, seconds, hemisphere: hemisphere);
  }

  /// Convert DD back to DMS for display
  static String decimalToDMS(double decimal, {bool isLatitude = true}) {
    int degrees = decimal.abs().truncate();
    double minutesDecimal = (decimal.abs() - degrees) * 60;
    int minutes = minutesDecimal.truncate();
    double seconds = (minutesDecimal - minutes) * 60;
    
    String hemisphere = isLatitude 
        ? (decimal >= 0 ? 'N' : 'S')
        : (decimal >= 0 ? 'E' : 'W');
    
    return "${degrees}° ${minutes}' ${seconds.toStringAsFixed(2)}\" $hemisphere";
  }

  /// Validate Ghana coordinate ranges
  static bool isValidGhanaLatitude(double latitude) {
    return latitude >= 4.0 && latitude <= 11.5;
  }

  static bool isValidGhanaLongitude(double longitude) {
    return longitude >= -3.5 && longitude <= 1.5;
  }
}