import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/utils/bearing_distance_calculator.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/services/ad_service.dart';

class BearingDistancePage extends StatefulWidget {
  final List<Feature> features;
  final String title;
  final bool useGridCoordinates;

  const BearingDistancePage({
    super.key,
    required this.features,
    required this.title,
    required this.useGridCoordinates,
  });

  @override
  State<BearingDistancePage> createState() => _BearingDistancePageState();
}

class _BearingDistancePageState extends State<BearingDistancePage> {
  late List<Map<String, dynamic>> _calculations;
  late String _selectedUnit = 'Meters';
  late bool _coordinatesInFeet = false;
  late NavigationAdService _adService;
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;

  final List<String> _units = ['Meters', 'Feet', 'Kilometers', 'Miles'];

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
    if (widget.features.length < 2) {
      _calculations = [];
      return;
    }

    // Detect if coordinates are in feet
    _coordinatesInFeet = _detectIfInFeet();
    
    // Get coordinates
    final coordinates = _getCoordinates();
    
    // Calculate bearings and distances
    _calculations = BearingDistanceCalculator.calculatePolygonBearingsDistances(
      coordinates,
      _coordinatesInFeet,
      _selectedUnit,
    );
  }

  void _initializeAds() async {
    _bannerAd = await _adService.loadBannerAd(
      onBannerLoaded: (loaded) => setState(() => _isBannerLoaded = loaded),
    );
    // Preload interstitial ad for future use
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

  bool _detectIfInFeet() {
    if (!widget.useGridCoordinates) return false;
    
    final firstFeature = widget.features.first;
    
    // Check properties for feet values
    if (firstFeature.properties.containsKey('easting_ft') || 
        firstFeature.properties.containsKey('northing_ft')) {
      return true;
    }
    
    // Check coordinate values - grid coordinates in feet are typically large
    return firstFeature.lat.abs() > 1000 || firstFeature.lon.abs() > 1000;
  }

  List<LatLng> _getCoordinates() {
    final List<LatLng> coordinates = [];
    
    for (final feature in widget.features) {
      double x, y;
      
      if (widget.useGridCoordinates) {
        // Use grid coordinates
        if (feature.properties.containsKey('easting_ft') && 
            feature.properties.containsKey('northing_ft')) {
          // Use feet values
          x = double.tryParse(feature.properties['easting_ft'].toString()) ?? 0;
          y = double.tryParse(feature.properties['northing_ft'].toString()) ?? 0;
        } else if (feature.properties.containsKey('easting_m') && 
                   feature.properties.containsKey('northing_m')) {
          // Use meter values
          x = double.tryParse(feature.properties['easting_m'].toString()) ?? 0;
          y = double.tryParse(feature.properties['northing_m'].toString()) ?? 0;
        } else {
          // Fallback
          x = feature.lon;
          y = feature.lat;
        }
      } else {
        // Use geographic coordinates
        x = feature.lon;
        y = feature.lat;
      }
      
      coordinates.add(LatLng(y, x));
    }
    
    return coordinates;
  }

  void _updateUnit(String newUnit) {
    setState(() {
      _selectedUnit = newUnit;
      _initializeCalculations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final headerBgColor = isDarkMode ? Colors.grey[800] : AppColors.darkRed.withOpacity(0.1);
    final rowBgColor = isDarkMode ? Colors.grey[900] : Colors.grey[50];
    final evenRowBgColor = isDarkMode ? Colors.grey[800] : Colors.grey[100];
    final closingRowColor = isDarkMode ? Colors.blueGrey[900]! : Colors.blue[50]!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: AppColors.darkRed,
        actions: [
          // Unit selector dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DropdownButton<String>(
              value: _selectedUnit,
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              dropdownColor: AppColors.darkRed,
              underline: Container(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  _updateUnit(newValue);
                }
              },
              items: _units.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(
                    value,
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }).toList(),
            ),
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
                      'BEARING & DISTANCE CALCULATIONS',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkRed,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'B&D = Bearing & Distance',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AppColors.darkRed,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Points: ${widget.features.length}',
                      style: TextStyle(color: textColor),
                    ),
                    Text(
                      'Lines: ${_calculations.length} (${_calculations.length > 0 ? _calculations.length - 1 : 0} regular + ${_calculations.length > 0 ? 1 : 0} closing)',
                      style: TextStyle(color: textColor),
                    ),
                    Text(
                      'Units: $_selectedUnit',
                      style: TextStyle(color: textColor),
                    ),
                    Text(
                      'Coordinate system: ${widget.useGridCoordinates ? 'Grid' : 'Geographic'}',
                      style: TextStyle(color: textColor),
                    ),
                    if (_calculations.isNotEmpty)
                      Text(
                        'Total perimeter: ${_calculateTotalPerimeter().toStringAsFixed(3)} ${BearingDistanceCalculator.getUnitAbbreviation(_selectedUnit)}',
                        style: TextStyle(
                          color: Colors.blue[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Calculations table
            if (widget.features.length >= 2) ...[
              Text(
                'Calculation Table:',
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
                                  'Line',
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
                                  'From Point',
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
                                  'To Point',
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
                                  'ΔX',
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
                                  'ΔY',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Center(
                                child: Text(
                                  'Bearing (DMS)',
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
                                  'Distance',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Table rows
                    ..._calculations.map((calc) {
                      final fromIndex = calc['fromIndex'] as int;
                      final toIndex = calc['toIndex'] as int;
                      final isClosing = calc['isClosingLine'] == true;
                      final lineNumber = calc['lineNumber'] as int;
                      
                      return Container(
                        decoration: BoxDecoration(
                          color: isClosing ? closingRowColor : (lineNumber % 2 == 0 ? evenRowBgColor : rowBgColor),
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
                                  child: Text(
                                    isClosing ? 'Closing' : '$lineNumber',
                                    style: TextStyle(
                                      fontWeight: isClosing ? FontWeight.bold : FontWeight.normal,
                                      color: isClosing ? AppColors.darkRed : textColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text(
                                    widget.features[fromIndex].id,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text(
                                    widget.features[toIndex].id,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text(
                                    (calc['dx'] as double).toStringAsFixed(3),
                                    style: TextStyle(color: textColor),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text(
                                    (calc['dy'] as double).toStringAsFixed(3),
                                    style: TextStyle(color: textColor),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text(
                                    calc['bearingDMS'] as String,
                                    style: TextStyle(
                                      fontFamily: 'Monospace',
                                      fontSize: 11,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Center(
                                  child: Text(
                                    '${(calc['distance'] as double).toStringAsFixed(3)}\n'
                                    '${BearingDistanceCalculator.getUnitAbbreviation(_selectedUnit)}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: textColor,
                                    ),
                                  ),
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
              
              // Summary card
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SUMMARY',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkRed,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Total perimeter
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
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Perimeter:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue[800],
                                  ),
                                ),
                                Text(
                                  'Sum of all lines',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.blue[600],
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _calculateTotalPerimeter().toStringAsFixed(3),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.blue[800],
                                  ),
                                ),
                                Text(
                                  BearingDistanceCalculator.getUnitAbbreviation(_selectedUnit),
                                  style: TextStyle(
                                    color: Colors.blue[800],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Legend
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Legend:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  color: closingRowColor,
                                  margin: const EdgeInsets.only(right: 8),
                                ),
                                const Text('Closing line (last point to first point)'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('• ΔX = Easting difference (To - From)'),
                            Text('• ΔY = Northing difference (To - From)'),
                            Text('• Bearing: 0° = North, 90° = East'),
                            Text('• DMS = Degrees° Minutes\' Seconds"'),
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
                        'At least 2 points are required for B&D calculations.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'B&D = Bearing & Distance',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: AppColors.darkRed,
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
  
  double _calculateTotalPerimeter() {
    double total = 0;
    for (final calc in _calculations) {
      total += calc['distance'] as double;
    }
    return total;
  }
}