//geojson_converter.dart
import 'dart:convert';
import 'dart:io';
import 'package:proj4dart/proj4dart.dart';

class GhanaGridConverter {
  static final _ghanaGrid = Projection.add('EPSG:4326', 
   '+proj=tmerc +lat_0=4.669382 +lon_0=-1 +k=0.99975 +x_0=274286.8 +y_0=0 +ellps=clrk80 +units=m +no_defs');
  static final _wgs84 = Projection.WGS84;

  // Updated conversion method to match Chaquopy structure
  static Future<String> convertCoordinates({
    required String inputPath,
    required String outputPath,
    required bool isGridToGeo,
  }) async {
    final inputFile = File(inputPath);
    if (!await inputFile.exists()) throw Exception('Input file not found');

    final lines = await inputFile.readAsLines();
    if (lines.isEmpty) throw Exception('Input file is empty');

    final header = lines.first.split(',');
    final rows = lines.skip(1);

    final features = <Map<String, dynamic>>[];
    final errors = <String>[];

    for (final line in rows) {
      try {
        final values = line.split(',');
        if (values.length != header.length) {
          errors.add('Skipping malformed row: $line');
          continue;
        }

        final row = Map.fromIterables(header, values);
        Map<String, dynamic> feature;

        if (isGridToGeo) {
          final eastingFt = double.tryParse(row['easting']?.toString() ?? '') ?? 0;
          final northingFt = double.tryParse(row['northing']?.toString() ?? '') ?? 0;

          final eastingM = eastingFt * 0.3048;
          final northingM = northingFt * 0.3048;
          final point = _ghanaGrid.transform(_wgs84, Point(x: eastingM, y: northingM));

          feature = {
            "type": "Feature",
            "geometry": {"type": "Point", "coordinates": [point.x, point.y]},
            "properties": {
              ...row,
              "easting_ft": eastingFt.toStringAsFixed(2),
              "northing_ft": northingFt.toStringAsFixed(2),
              "easting_m": eastingM.toStringAsFixed(2),
              "northing_m": northingM.toStringAsFixed(2),
              // Add original values explicitly like Chaquopy does
              "Original Latitude": point.y.toStringAsFixed(6),
              "Original Longitude": point.x.toStringAsFixed(6),
            }
          };
        } else {
          final lat = double.tryParse(row['latitude']?.toString() ?? '') ?? 0;
          final lon = double.tryParse(row['longitude']?.toString() ?? '') ?? 0;

          final point = _wgs84.transform(_ghanaGrid, Point(x: lon, y: lat));
          final eastingFt = point.x / 0.3048;
          final northingFt = point.y / 0.3048;

          feature = {
            "type": "Feature",
            "geometry": {"type": "Point", "coordinates": [lon, lat]},
            "properties": {
              ...row,
              "latitude": lat.toStringAsFixed(6),
              "longitude": lon.toStringAsFixed(6),
              "easting_ft": eastingFt.toStringAsFixed(2),
              "northing_ft": northingFt.toStringAsFixed(2),
              "easting_m": point.x.toStringAsFixed(2),
              "northing_m": point.y.toStringAsFixed(2),
            }
          };
        }

        features.add(feature);
      } catch (e) {
        errors.add('Error processing row "$line": ${e.toString()}');
      }
    }

    if (features.isEmpty) {
      features.add({
        "type": "Feature",
        "geometry": {
          "type": "Point",
          "coordinates": isGridToGeo ? [-0.1, 5.6] : [0, 0],
        },
        "properties": {"note": "Fallback test point"},
      });
    }

    final geojson = {
      "type": "FeatureCollection",
      "features": features,
      "metadata": {
        "conversion_errors": errors,
        "conversion_direction": isGridToGeo ? "Grid-to-Geo" : "Geo-to-Grid",
      },
    };

    final outFile = File(outputPath);
    await outFile.writeAsString(jsonEncode(geojson));
    return outputPath;
  }

  // Update manual points conversion similarly
  static Future<String> convertManualPoints({
    required String id,
    required List<Map<String, double>> coordinates,
    required String outputPath,
    required bool isGridToGeo,
  }) async {
    final features = <Map<String, dynamic>>[];

    for (var i = 0; i < coordinates.length; i++) {
      final point = coordinates[i];
      final featureId = coordinates.length == 1 ? id : '$id-${i + 1}';
      
      Map<String, dynamic> feature;

      if (isGridToGeo) {
        final eastingM = point['easting']! * 0.3048;
        final northingM = point['northing']! * 0.3048;
        final projected = _ghanaGrid.transform(_wgs84, Point(x: eastingM, y: northingM));

        feature = {
          "type": "Feature",
          "geometry": {"type": "Point", "coordinates": [projected.x, projected.y]},
          "properties": {
            "id": featureId,
            "easting_ft": point['easting']!.toStringAsFixed(2),
            "northing_ft": point['northing']!.toStringAsFixed(2),
            "easting_m": eastingM.toStringAsFixed(2),
            "northing_m": northingM.toStringAsFixed(2),
            "Original Latitude": projected.y.toStringAsFixed(6),
            "Original Longitude": projected.x.toStringAsFixed(6),
          },
        };
      } else {
        final lat = point['latitude']!;
        final lon = point['longitude']!;
        final projected = _wgs84.transform(_ghanaGrid, Point(x: lon, y: lat));
        final eastingFt = projected.x / 0.3048;
        final northingFt = projected.y / 0.3048;

        feature = {
          "type": "Feature",
          "geometry": {"type": "Point", "coordinates": [lon, lat]},
          "properties": {
            "id": featureId,
            "latitude": lat.toStringAsFixed(6),
            "longitude": lon.toStringAsFixed(6),
            "easting_ft": eastingFt.toStringAsFixed(2),
            "northing_ft": northingFt.toStringAsFixed(2),
            "easting_m": projected.x.toStringAsFixed(2),
            "northing_m": projected.y.toStringAsFixed(2),
          },
        };
      }

      features.add(feature);
    }

    if (features.isEmpty) {
      features.add({
        "type": "Feature",
        "geometry": {
          "type": "Point",
          "coordinates": isGridToGeo ? [-0.1, 5.6] : [0, 0],
        },
        "properties": {
          "id": id,
          "note": "Fallback test point",
        },
      });
    }

    final geojson = {
      "type": "FeatureCollection",
      "features": features,
      "metadata": {
        "conversion_direction": isGridToGeo ? "Grid-to-Geo" : "Geo-to-Grid",
      },
    };

    final file = File(outputPath);
    await file.writeAsString(jsonEncode(geojson));
    return outputPath;
  }
}