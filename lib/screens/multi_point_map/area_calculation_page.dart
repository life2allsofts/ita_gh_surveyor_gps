import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/utils/kml_service.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/services/ad_service.dart';

class AreaCalculationPage extends StatefulWidget {
  final List<Feature> features;
  final String title;
  final bool useGridCoordinates;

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
  late NavigationAdService _adService;
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;
  bool _isExportingKML = false;

  @override
  void initState() {
    super.initState();
    _adService = NavigationAdService();
    _initializeCalculations();
    _initializeAds();
  }

  @override
  void dispose() {
    _adService.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  void _initializeCalculations() {
    if (widget.features.length < 3) {
      _calculationRows = [];
      _areaSqFt = 0;
      _areaConversions = {'Sq.ft': 0, 'Acres': 0, 'Hectares': 0, 'Sq.m': 0};
      return;
    }

    final coordinates = _getCoordinatesForCalculation();
    _areaSqFt = _calculateAreaShoelace(coordinates);
    _calculationRows = _generateCalculationRows(coordinates);
    _areaConversions = _convertArea(_areaSqFt);
  }

  void _initializeAds() async {
    _bannerAd = await _adService.loadBannerAd(
      onBannerLoaded: (loaded) => setState(() => _isBannerLoaded = loaded),
    );
    // Always preload interstitial ad for KML export
    _adService.loadInterstitialAd();
  }

  Widget _buildBannerAd() {
    if (!_isBannerLoaded || _bannerAd == null) {
      return Container(
        width: 320,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: const Center(
          child: Text(
            'Ad Loading...',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }

    return Container(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      alignment: Alignment.center,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(4),
      ),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  List<LatLng> _getCoordinatesForCalculation() {
    final List<LatLng> coordinates = [];
    
    for (final feature in widget.features) {
      double x, y;
      
      if (widget.useGridCoordinates) {
        if (feature.properties.containsKey('easting_ft') && 
            feature.properties.containsKey('northing_ft')) {
          x = double.tryParse(feature.properties['easting_ft'].toString()) ?? 0;
          y = double.tryParse(feature.properties['northing_ft'].toString()) ?? 0;
        } else if (feature.properties.containsKey('easting_m') && 
                   feature.properties.containsKey('northing_m')) {
          x = double.tryParse(feature.properties['easting_m'].toString()) ?? 0;
          y = double.tryParse(feature.properties['northing_m'].toString()) ?? 0;
          x *= 3.28084;
          y *= 3.28084;
        } else {
          x = feature.lon;
          y = feature.lat;
        }
      } else {
        x = feature.lon;
        y = feature.lat;
      }
      
      coordinates.add(LatLng(y, x));
    }
    
    return coordinates;
  }

  double _calculateAreaShoelace(List<LatLng> coordinates) {
    double sum1 = 0, sum2 = 0;
    
    for (int i = 0; i < coordinates.length; i++) {
      final current = coordinates[i];
      final next = coordinates[(i + 1) % coordinates.length];
      
      sum1 += current.latitude * next.longitude;
      sum2 += current.longitude * next.latitude;
    }
    
    return (sum1 - sum2).abs() / 2;
  }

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

  Map<String, double> _convertArea(double areaSqFt) {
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

  /// Show KML export options with interstitial ad
  Future<void> _showKMLExportDialog() async {
    if (widget.features.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No points to export'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    if (_isExportingKML) return;
    
    setState(() {
      _isExportingKML = true;
    });

    try {
      // Check if we should show interstitial ad for KML export
      if (_adService.shouldShowInterstitial()) {
        _adService.showInterstitial();
        
        // Small delay to allow ad to show before dialog
        await Future.delayed(const Duration(milliseconds: 500));
      }

      final coordinates = _getCoordinatesForCalculation();
      final kmlContent = KMLService.generatePolygonKML(
        features: widget.features,
        areaConversions: _areaConversions,
        title: widget.title,
        coordinates: coordinates,
      );
      
      final fileName = 'survey_area_${DateTime.now().millisecondsSinceEpoch}.kml';
      
      // Reload interstitial ad for next use
      _adService.loadInterstitialAd();
      
      KMLService.showKMLExportDialog(
        context: context,
        kmlContent: kmlContent,
        defaultFileName: fileName,
        title: 'Export Survey Area as KML',
        description: 'Export polygon area with ${widget.features.length} points for Google Earth',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error preparing KML: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    } finally {
      setState(() {
        _isExportingKML = false;
      });
    }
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
        actions: [
          if (widget.features.length >= 3)
            IconButton(
              icon: _isExportingKML 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.map),
              onPressed: _isExportingKML ? null : _showKMLExportDialog,
              tooltip: 'Export KML for Google Earth',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Ad
            Center(child: _buildBannerAd()),
            
            const SizedBox(height: 16),
            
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
                    const SizedBox(height: 8),
                    if (widget.features.length >= 3)
                      Text(
                        'Double tap KML icon to export with area details',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue[700],
                          fontStyle: FontStyle.italic,
                        ),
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
                      
                      // KML Export section
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green[200]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.map,
                                  color: _isExportingKML ? Colors.grey : Colors.green[800],
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Export to Google Earth',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _isExportingKML ? Colors.grey : Colors.green[800],
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Generate KML file with polygon area and point details for Google Earth, QGIS, or other GIS software',
                              style: TextStyle(
                                color: _isExportingKML ? Colors.grey : Colors.green[700],
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _isExportingKML ? null : _showKMLExportDialog,
                                icon: _isExportingKML
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.map_outlined),
                                label: _isExportingKML
                                    ? const Text('Preparing KML...')
                                    : const Text('Export KML File'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _isExportingKML
                                      ? Colors.grey[400]
                                      : Colors.green[600],
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  disabledBackgroundColor: Colors.grey[400],
                                ),
                              ),
                            ),
                          ],
                        ),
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