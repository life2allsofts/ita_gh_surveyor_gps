class Feature {
  final String id;
  final double lat;
  final double lon;
  final String? town; // Add town field
  final Map<String, dynamic> properties;

  Feature({
    required this.id,
    required this.lat,
    required this.lon,
    this.town,
    required this.properties,
  });

  factory Feature.fromGeoJson(Map<String, dynamic> json, bool isReverseConversion) {
    final coords = json['geometry']['coordinates'];
    final props = json['properties'] ?? {};
    
    return Feature(
      id: props['\ufeffid']?.toString() ?? props['id']?.toString() ?? 'N/A',
      lat: coords[1]?.toDouble() ?? 0.0,
      lon: coords[0]?.toDouble() ?? 0.0,
      town: props['town']?.toString() ?? props['location']?.toString(),
      properties: props,
    );
  }

  // Helper for search
  bool matchesQuery(String query) {
    final lowerQuery = query.toLowerCase();
    return id.toLowerCase().contains(lowerQuery) || 
           (town?.toLowerCase().contains(lowerQuery) ?? false);
  }
}