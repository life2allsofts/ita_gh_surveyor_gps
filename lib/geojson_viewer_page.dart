import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class GeoJsonViewerPage extends StatefulWidget {
  final String geoJsonPath;
  final bool reverseConversion;
  final Map<String, dynamic>? manualInputValues;

  const GeoJsonViewerPage({
    super.key,
    required this.geoJsonPath,
    this.reverseConversion = false,
    this.manualInputValues,
  });

  @override
  State<GeoJsonViewerPage> createState() => _GeoJsonViewerPageState();
}

class _GeoJsonViewerPageState extends State<GeoJsonViewerPage> {
  List<Feature> _features = [];
  List<Feature> _filteredFeatures = [];
  final TextEditingController _searchController = TextEditingController();
  String? _searchResultMessage;
  final List<GlobalKey> _cardKeys = [];
  bool _isLoading = false;
  
  // Ad-related variables
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadGeoJson();
    _searchController.addListener(_filterFeatures);
    _loadBannerAd(); // Initialize the ad
  }

  @override
  void dispose() {
    _searchController.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  void _loadBannerAd() {
    // Platform-specific ad unit IDs
    final adUnitId = Platform.isAndroid 
        ? 'ca-app-pub-4334052584109954/3711544443' // Android banner
        : 'ca-app-pub-4334052584109954/7691970296'; // iOS banner
    
    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          setState(() {
            _isAdLoaded = true;
          });
          print('Ad loaded successfully on ${Platform.operatingSystem}');
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          ad.dispose();
          print('Ad failed to load on ${Platform.operatingSystem}: $error');
          
          // Optional: Retry after a delay
          Future.delayed(const Duration(seconds: 30), () {
            if (mounted) _loadBannerAd();
          });
        },
      ),
    )..load();
  }

  Future<void> _loadGeoJson() async {
    setState(() => _isLoading = true);
    try {
      final file = File(widget.geoJsonPath);
      final jsonStr = await file.readAsString();
      final data = json.decode(jsonStr);

      setState(() {
        _features = (data['features'] as List)
            .map<Feature>(
              (item) => Feature.fromGeoJson(
                item as Map<String, dynamic>,
                widget.reverseConversion,
              ),
            )
            .toList();
        _filteredFeatures = _features;
        _cardKeys.clear();
        _cardKeys.addAll(List.generate(_features.length, (_) => GlobalKey()));
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading GeoJSON: ${e.toString()}'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _filterFeatures() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _filteredFeatures = _features;
        _searchResultMessage = null;
      });
      return;
    }

    setState(() {
      _filteredFeatures = _features
          .where((feature) => feature.matchesQuery(query))
          .toList();

      _searchResultMessage = _filteredFeatures.isEmpty
          ? 'No matching IDs or towns found'
          : null;
    });
  }

  void _searchAndScroll(String id) {
    final index = _features.indexWhere((feature) => feature.id == id);
    if (index != -1) {
      setState(() => _searchResultMessage = null);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Scrollable.ensureVisible(
          _cardKeys[index].currentContext!,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  List<String> _getSuggestions(String query) {
    if (query.isEmpty) return [];

    final allSuggestions = <String>[];
    final lowerQuery = query.toLowerCase();

    // Add IDs and towns
    for (final feature in _features) {
      if (feature.id.toLowerCase().contains(lowerQuery)) {
        allSuggestions.add(feature.id);
      }
      if (feature.town != null &&
          feature.town!.toLowerCase().contains(lowerQuery)) {
        allSuggestions.add(feature.town!);
      }
    }

    return allSuggestions.toSet().toList(); // Remove duplicates
  }

  Future<void> _launchGoogleMaps(double lat, double lon) async {
    final urls = [
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lon'),
      Uri.parse('https://maps.google.com/maps?q=$lat,$lon'),
      Uri.parse('geo:$lat,$lon?q=$lat,$lon'),
    ];

    for (final uri in urls) {
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          return;
        }
      } catch (e) {
        debugPrint('Failed to launch $uri: $e');
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not launch maps. Please install Google Maps.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  String _decimalToDMS(double decimal, {bool isLat = true}) {
    final direction = isLat
        ? (decimal >= 0 ? 'N' : 'S')
        : (decimal >= 0 ? 'E' : 'W');
    final absDecimal = decimal.abs();
    final degrees = absDecimal.floor();
    final minutesDecimal = (absDecimal - degrees) * 60;
    final minutes = minutesDecimal.floor();
    final seconds = ((minutesDecimal - minutes) * 60).toStringAsFixed(2);
    return "$degrees° $minutes′ $seconds″ $direction";
  }

  // Helper method to safely convert values to double and format them
  String _safeFormatNumber(dynamic value, [int decimalPlaces = 2]) {
    if (value == null) return 'N/A';
    
    try {
      final numValue = value is num ? value : double.tryParse(value.toString());
      return numValue?.toStringAsFixed(decimalPlaces) ?? 'N/A';
    } catch (e) {
      return 'N/A';
    }
  }

  Map<String, String> _getDisplayValues(Feature feature) {
    if (widget.reverseConversion) {
      // Grid coordinates display (when in reverseConversion mode)
      return {
        'Easting (ft)': _safeFormatNumber(feature.properties['easting_ft']),
        'Northing (ft)': _safeFormatNumber(feature.properties['northing_ft']),
        'Easting (m)': _safeFormatNumber(feature.properties['easting_m']),
        'Northing (m)': _safeFormatNumber(feature.properties['northing_m']),
      };
    } else {
      // Geo coordinates display (normal mode)
      return {
        'Latitude': feature.lat.toStringAsFixed(6),
        'Longitude': feature.lon.toStringAsFixed(6),
        'Lat (DMS)': _decimalToDMS(feature.lat, isLat: true),
        'Lon (DMS)': _decimalToDMS(feature.lon, isLat: false),
      };
    }
  }

  Map<String, String> _getOriginalValues(Feature feature) {
    final props = feature.properties;
    final originalValues = <String, String>{};

    if (widget.reverseConversion) {
      // In grid-to-geo mode, show original geo coordinates
      originalValues.addAll({
        'Original Latitude': feature.lat.toStringAsFixed(6),
        'Original Longitude': feature.lon.toStringAsFixed(6),
      });
    } else {
      // In geo-to-grid mode, show original grid values (like in screenshot)
      originalValues.addAll({
        'Original Easting (ft)': _safeFormatNumber(
          props['easting'] ?? props['Original Easting'] ?? props['easting_ft'],
          2
        ),
        'Original Northing (ft)': _safeFormatNumber(
          props['northing'] ?? props['Original Northing'] ?? props['northing_ft'],
          2
        ),
      });
    }

    return originalValues;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.reverseConversion
              ? 'Grid Coordinates Viewer'
              : 'Geo Coordinates Viewer',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadGeoJson,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Ad banner at the top - Fixed container constraints
            if (_isAdLoaded && _bannerAd != null)
              Container(
                alignment: Alignment.center,
                width: double.infinity, // Use full width
                height: _bannerAd!.size.height.toDouble(),
                constraints: BoxConstraints(
                  minWidth: _bannerAd!.size.width.toDouble(),
                  maxWidth: MediaQuery.of(context).size.width,
                  minHeight: _bannerAd!.size.height.toDouble(),
                  maxHeight: _bannerAd!.size.height.toDouble(),
                ),
                child: AdWidget(ad: _bannerAd!),
              ),
            if (_isAdLoaded && _bannerAd != null) const SizedBox(height: 16),
            
            Autocomplete<String>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                return _getSuggestions(textEditingValue.text);
              },
              onSelected: (String selection) {
                _searchController.text = selection;
                _filterFeatures();
                _searchAndScroll(selection);
              },
              fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                return TextField(
                  controller: _searchController,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    labelText: 'Search by ID or Town',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (value) {
                    _filterFeatures();
                    if (_filteredFeatures.isNotEmpty) {
                      _searchAndScroll(_filteredFeatures.first.id);
                    }
                  },
                );
              },
            ),
            if (_searchResultMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _searchResultMessage!,
                style: TextStyle(color: AppColors.errorRed),
              ),
            ],
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: AppColors.darkRed,
                      ),
                    )
                  : _filteredFeatures.isEmpty
                  ? Center(
                      child: Text(
                        'No features found',
                        style: TextStyle(color: AppColors.textDark),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredFeatures.length,
                      itemBuilder: (context, index) {
                        final feature = _filteredFeatures[index];
                        final displayValues = _getDisplayValues(feature);
                        final originalValues = _getOriginalValues(feature);

                        return Card(
                          key: _cardKeys[index],
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(
                              color: AppColors.darkRed,
                              width: 1.5,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ID Section
                                Text(
                                  'ID: ${feature.id}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: AppColors.darkRed,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Divider(height: 1),
                                const SizedBox(height: 12),

                                // Converted Values Section
                                if (widget.reverseConversion) ...[
                                  const Text(
                                    'Converted Values:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        Text(
                                          'Easting (ft): ',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        Text(
                                          displayValues['Easting (ft)'] ??
                                              'N/A',
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        Text(
                                          'Northing (ft): ',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        Text(
                                          displayValues['Northing (ft)'] ??
                                              'N/A',
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        Text(
                                          'Easting (m): ',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        Text(
                                          displayValues['Easting (m)'] ?? 'N/A',
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        Text(
                                          'Northing (m): ',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        Text(
                                          displayValues['Northing (m)'] ??
                                              'N/A',
                                        ),
                                      ],
                                    ),
                                  ),
                                ] else ...[
                                  // Default Geo Coordinates display
                                  ...displayValues.entries.map(
                                    (entry) => Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          Text(
                                            '${entry.key}: ',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                          Text(entry.value),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],

                                // Original Values Section
                                if (originalValues.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  const Divider(height: 1),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Original Values:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  if (widget.reverseConversion) ...[
                                    // For grid-to-geo mode, show original geo coordinates
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          Text(
                                            'Original Latitude: ',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                          Text(
                                            originalValues['Original Latitude'] ??
                                                'N/A',
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          Text(
                                            'Original Longitude: ',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                          Text(
                                            originalValues['Original Longitude'] ??
                                                'N/A',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ] else ...[
                                    // For geo-to-grid mode, show original grid values
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          Text(
                                            'Original Easting (ft): ',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                          Text(
                                            originalValues['Original Easting (ft)'] ??
                                                'N/A',
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          Text(
                                            'Original Northing (ft): ',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                          Text(
                                            originalValues['Original Northing (ft)'] ??
                                                'N/A',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],

                                // View on Map Button
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: ElevatedButton(
                                    onPressed: () => _launchGoogleMaps(
                                      feature.lat,
                                      feature.lon,
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.darkRed,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                        horizontal: 16,
                                      ),
                                    ),
                                    child: const Text('View on Map'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}