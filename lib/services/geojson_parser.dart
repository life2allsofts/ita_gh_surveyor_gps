//ib/services/geojson_parser.dart
import 'dart:convert';
import 'dart:io';
import '../models/feature.dart';

class GeoJsonParser {
  static Future<List<Feature>> loadFeatures({
    required String path,
    required bool isReverseConversion,
  }) async {
    try {
      final file = File(path);
      final data = jsonDecode(await file.readAsString());
      final List features = data['features'] ?? [];
      
      return features.map((e) => Feature.fromGeoJson(
        e as Map<String, dynamic>,
        isReverseConversion,
      )).toList();
    } catch (e) {
      throw Exception('Failed to parse GeoJSON: $e');
    }
  }
}