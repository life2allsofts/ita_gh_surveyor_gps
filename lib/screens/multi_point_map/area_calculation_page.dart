import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:latlong2/latlong.dart';

class AreaCalculationPage extends StatefulWidget {
  final List<Feature> features;
  final String title;
  final bool useGridCoordinates; // true = use grid coords, false = use geo coords

  const AreaCalculationPage({
    super.key,
    required this.features,
    required this.title,
    required this.useGridCoordinates,
  });

  @override
  State<AreaCalculationPage> createState() => _AreaCalculationPageState();
}

class _AreaCalculationPageState extends State<AreaCalculationPage> {
  late List<Map<String, double>> _calculationRows;
  late double _areaSqFt;
  late Map<String, double> _areaConversions;

  @override
  void initState() {
    super.initState();
    _initializeCalculations();
  }

  void _initializeCalculations() {
    if (widget.features.length < 3) {
      _calculationRows = [];
      _areaSqFt = 0;
      _areaConversions = {'Sq.ft': 0, 'Acres': 0, 'Hectares': 0, 'Sq.m': 0};
      return;
    }

    // Get coordinates based on whether we should use grid or geo coordinates
    final coordinates = _getCoordinatesForCalculation();
    
    // Calculate area using Shoelace formula
    _areaSqFt = _calculateAreaShoelace(coordinates);
    
    // Generate calculation rows for display
    _calculationRows = _generateCalculationRows(coordinates);
    
    // Convert area to various units
    _areaConversions = _convertArea(_areaSqFt);
  }

  /// Get appropriate coordinates based on conversion type
  List<LatLng> _getCoordinatesForCalculation() {
    final List<LatLng> coordinates = [];
    
    for (final feature in widget.features) {
      double x, y;
      
      if (widget.useGridCoordinates) {
        // Use grid coordinates (easting, northing)
        // Check if properties contain grid coordinates
        if (feature.properties.containsKey('easting_ft') && 
            feature.properties.containsKey('northing_ft')) {
          // Use feet values from properties
          x = double.tryParse(feature.properties['easting_ft'].toString()) ?? 0;
          y = double.tryParse(feature.properties['northing_ft'].toString()) ?? 0;
        } else if (feature.properties.containsKey('easting_m') && 
                   feature.properties.containsKey('northing_m')) {
          // Use meter values from properties
          x = double.tryParse(feature.properties['easting_m'].toString()) ?? 0;
          y = double.tryParse(feature.properties['northing_m'].toString()) ?? 0;
          // Convert meters to feet for area calculation
          x *= 3.28084; // meters to feet
          y *= 3.28084; // meters to feet
        } else {
          // Fallback: use lat/lon as if they're grid coordinates
          x = feature.lon;
          y = feature.lat;
        }
      } else {
        // Use geographic coordinates (lat/lon)
        x = feature.lon;
        y = feature.lat;
      }
      
      coordinates.add(LatLng(y, x)); // LatLng(latitude=y, longitude=x)
    }
    
    return coordinates;
  }

  /// Calculate area using Shoelace formula (Gauss's area formula)
  double _calculateAreaShoelace(List<LatLng> coordinates) {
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

  /// Generate calculation rows for display
  List<Map<String, double>> _generateCalculationRows(List<LatLng> coordinates) {
    final List<Map<String, double>> rows = [];
    
    for (int i = 0; i < coordinates.length; i++) {
      final current = coordinates[i];
      final next = coordinates[(i + 1) % coordinates.length];
      
      final yTimesXNext = current.latitude * next.longitude;
      final xTimesYNext = current.longitude * next.latitude;
      
      rows.add({
        'x': current.longitude,
        'y': current.latitude,
        'yTimesXNext': yTimesXNext,
        'xTimesYNext': xTimesYNext,
      });
    }
    
    return rows;
  }

  /// Convert area from square feet to other units
  Map<String, double> _convertArea(double areaSqFt) {
    // Precise conversion factors
    const sqFtToSqM = 0.09290304;
    const sqFtToAcres = 1 / 43560.0;
    const sqMToHectares = 1 / 10000.0;
    
    final areaSqM = areaSqFt * sqFtToSqM;
    final acres = areaSqFt * sqFtToAcres;
    final hectares = areaSqM * sqMToHectares;
    
    return {
      'Sq.ft': areaSqFt,
      'Sq.m': areaSqM,
      'Acres': acres,
      'Hectares': hectares,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final headerBgColor = isDarkMode ? Colors.grey[800] : AppColors.darkRed.withOpacity(0.1);
    final rowBgColor = isDarkMode ? Colors.grey[900] : Colors.grey[50];
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: AppColors.darkRed,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header information
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AREA CALCULATION',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkRed,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Number of points: ${widget.features.length}',
                      style: TextStyle(color: textColor),
                    ),
                    Text(
                      'Coordinate system: ${widget.useGridCoordinates ? 'Grid Coordinates' : 'Geographic Coordinates'}',
                      style: TextStyle(color: textColor),
                    ),
                    Text(
                      'Calculation method: Shoelace Formula',
                      style: TextStyle(color: textColor),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Calculation table (if we have enough points)
            if (widget.features.length >= 3) ...[
              Text(
                'Calculation Details:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 10),
              
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  children: [
                    // Table header
                    Container(
                      decoration: BoxDecoration(
                        color: headerBgColor,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Center(
                                child: Text(
                                  'Point',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Center(
                                child: Text(
                                  'X (Easting)',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Center(
                                child: Text(
                                  'Y (Northing)',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Center(
                                child: Text(
                                  'Y(i)×X(i+1)',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Center(
                                child: Text(
                                  'X(i)×Y(i+1)',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Table rows
                    ..._calculationRows.asMap().entries.map((entry) {
                      final index = entry.key;
                      final row = entry.value;
                      
                      return Container(
                        decoration: BoxDecoration(
                          color: index.isEven ? rowBgColor : Colors.transparent,
                          border: Border(
                            top: BorderSide(color: Colors.grey[300]!),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 1,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text('${index + 1}'),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text(row['x']!.toStringAsFixed(2)),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text(row['y']!.toStringAsFixed(2)),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text(row['yTimesXNext']!.toStringAsFixed(2)),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text(row['xTimesYNext']!.toStringAsFixed(2)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Results section
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AREA RESULTS',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkRed,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Double area
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue[200]!),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Double Area:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[800],
                              ),
                            ),
                            Text(
                              '${(_areaSqFt * 2).toStringAsFixed(2)} Sq.ft',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.blue[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Area in various units
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2.5,
                        children: [
                          _buildUnitCard(
                            'Square Feet',
                            _areaConversions['Sq.ft']!.toStringAsFixed(2),
                            'ft²',
                            Colors.green,
                          ),
                          _buildUnitCard(
                            'Square Meters',
                            _areaConversions['Sq.m']!.toStringAsFixed(2),
                            'm²',
                            Colors.blue,
                          ),
                          _buildUnitCard(
                            'Acres',
                            _areaConversions['Acres']!.toStringAsFixed(4),
                            'acres',
                            Colors.orange,
                          ),
                          _buildUnitCard(
                            'Hectares',
                            _areaConversions['Hectares']!.toStringAsFixed(4),
                            'ha',
                            Colors.purple,
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Conversion factors note
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.yellow[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.yellow[200]!),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Conversion Factors:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text('• 1 Sq.ft = 0.09290304 Sq.m'),
                            Text('• 1 Acre = 43,560 Sq.ft'),
                            Text('• 1 Hectare = 10,000 Sq.m'),
                            Text('• 1 Hectare = 2.47105 Acres'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              // Not enough points message
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.warning,
                        size: 64,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Not Enough Points',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'At least 3 points are required to calculate area.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Current points: ${widget.features.length}',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.darkRed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitCard(String title, String value, String unit, Color color) {
    return Card(
      elevation: 2,
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: 12,
                    color: color.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}