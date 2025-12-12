import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:ita_gh_surveyor_gps/utils/geojson_converter.dart';
import 'package:ita_gh_surveyor_gps/geojson_viewer_page.dart';
import 'package:ita_gh_surveyor_gps/utils/coordinate_converter.dart';
import 'package:ita_gh_surveyor_gps/widgets/coordinate_input_field.dart';

class ManualEntryScreen extends StatefulWidget {
  final String outputPath;
  final bool isGridToGeo;

  const ManualEntryScreen({
    super.key,
    required this.outputPath,
    required this.isGridToGeo,
  });

  @override
  State<ManualEntryScreen> createState() => _ManualEntryScreenState();
}

class _ManualEntryScreenState extends State<ManualEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final List<Map<String, double>> _coordinates = [];
  bool _isLoading = false;

  // Keep existing controllers for backward compatibility
  final _eastingController = TextEditingController();
  final _northingController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  // New state variables for coordinate input
  double? _currentLatitude;
  double? _currentLongitude;
  double? _currentEasting;
  double? _currentNorthing;

  // ==================== AD VARIABLES ====================
  
  // Banner Ad variables
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;
  
  // Interstitial Ad variables
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd(); // Load banner ad when screen initializes
    _loadInterstitialAd(); // Load interstitial ad on startup
  }

  @override
  void dispose() {
    _idController.dispose();
    _eastingController.dispose();
    _northingController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _bannerAd?.dispose(); // Dispose banner ad
    _interstitialAd?.dispose(); // Dispose interstitial ad
    super.dispose();
  }

  // ==================== BANNER AD METHODS ====================
  
  void _loadBannerAd() {
    final adUnitId = Platform.isAndroid
        ? 'ca-app-pub-4334052584109954/3711544443' // Your existing banner ID
        : 'ca-app-pub-4334052584109954/7691970296';

    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          setState(() {
            _isBannerAdLoaded = true;
          });
          print('✅ Manual screen banner ad loaded successfully');
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          print('❌ Manual screen banner ad failed to load: $error');
          ad.dispose();
          // Retry after delay
          Future.delayed(const Duration(seconds: 30), () {
            if (mounted) _loadBannerAd();
          });
        },
        onAdOpened: (Ad ad) => print('Manual screen banner ad opened'),
        onAdClosed: (Ad ad) => print('Manual screen banner ad closed'),
        onAdImpression: (Ad ad) => print('Manual screen banner ad impression'),
      ),
    )..load();
  }

  // ==================== INTERSTITIAL AD METHODS ====================
  
  void _loadInterstitialAd() {
    final adUnitId = Platform.isAndroid
        ? 'ca-app-pub-4334052584109954/2942455509' // Your interstitial ad unit ID
        : 'ca-app-pub-4334052584109954/2942455509';

    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(
        keywords: ['conversion', 'surveying', 'coordinates', 'manual entry'],
      ),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;
          print('✅ Manual screen interstitial ad loaded successfully');
          
          // Set up callbacks for when ad is shown/dismissed[citation:2]
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (InterstitialAd ad) {
              print('Manual screen interstitial ad dismissed');
              ad.dispose();
              _loadInterstitialAd(); // Pre-load the next ad
            },
            onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
              print('Failed to show manual screen interstitial: $error');
              ad.dispose();
              _loadInterstitialAd();
            },
            onAdShowedFullScreenContent: (InterstitialAd ad) {
              print('Manual screen interstitial ad showed full screen content');
            },
            onAdImpression: (InterstitialAd ad) {
              print('Manual screen interstitial ad impression recorded');
            },
            onAdClicked: (InterstitialAd ad) {
              print('Manual screen interstitial ad was clicked');
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          print('❌ Manual screen interstitial failed to load: $error');
          // Retry after delay
          Future.delayed(const Duration(seconds: 60), () {
            if (mounted) _loadInterstitialAd();
          });
        },
      ),
    );
  }

  void _showInterstitialAd() {
    if (_isInterstitialAdLoaded && _interstitialAd != null) {
      print('Showing manual screen interstitial ad now.');
      _interstitialAd!.show();
    } else {
      print('Manual screen interstitial ad not ready or not loaded');
      // If ad isn't ready, just proceed with navigation
      _proceedToGeoJsonViewer();
    }
  }

  // ==================== APP FUNCTIONALITY METHODS ====================

  void _addCoordinate() {
    if (_formKey.currentState!.validate()) {
      final newCoordinate = <String, double>{};
      
      if (widget.isGridToGeo) {
        // Use new coordinate system if available, fallback to old
        if (_currentEasting != null && _currentNorthing != null) {
          newCoordinate['easting'] = _currentEasting!;
          newCoordinate['northing'] = _currentNorthing!;
        } else if (_eastingController.text.isNotEmpty && _northingController.text.isNotEmpty) {
          // Fallback to old text field system
          newCoordinate['easting'] = double.parse(_eastingController.text);
          newCoordinate['northing'] = double.parse(_northingController.text);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter coordinate values')),
          );
          return;
        }
      } else {
        // Geographic coordinates (latitude/longitude)
        if (_currentLatitude != null && _currentLongitude != null) {
          newCoordinate['latitude'] = _currentLatitude!;
          newCoordinate['longitude'] = _currentLongitude!;
        } else if (_latitudeController.text.isNotEmpty && _longitudeController.text.isNotEmpty) {
          // Fallback to old text field system
          newCoordinate['latitude'] = double.parse(_latitudeController.text);
          newCoordinate['longitude'] = double.parse(_longitudeController.text);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter coordinate values')),
          );
          return;
        }
      }

      setState(() {
        _coordinates.add(newCoordinate);
        // Clear all input methods
        _eastingController.clear();
        _northingController.clear();
        _latitudeController.clear();
        _longitudeController.clear();
        _currentLatitude = null;
        _currentLongitude = null;
        _currentEasting = null;
        _currentNorthing = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Coordinate added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _saveCoordinates() async {
    if (_idController.text.isEmpty || _coordinates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an ID and at least one coordinate')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await GhanaGridConverter.convertManualPoints(
        id: _idController.text,
        coordinates: _coordinates,
        outputPath: widget.outputPath,
        isGridToGeo: widget.isGridToGeo,
      );

      // Show interstitial ad BEFORE navigation
      _showInterstitialAd();
      
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  void _proceedToGeoJsonViewer() {
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GeoJsonViewerPage(geoJsonPath: widget.outputPath),
        ),
      );
    }
    if (mounted) setState(() => _isLoading = false);
  }

  // ==================== UI WIDGETS ====================

  Widget _buildInputFields() {
    return widget.isGridToGeo
        ? Column(
            children: [
              // NEW: Enhanced coordinate input for grid coordinates
              CoordinateInputField(
                onCoordinateEntered: (value) {
                  setState(() {
                    _currentEasting = value;
                  });
                },
                isLatitude: false,
                label: 'Easting (ft)',
                isGridCoordinate: true,
              ),
              const SizedBox(height: 10),
              CoordinateInputField(
                onCoordinateEntered: (value) {
                  setState(() {
                    _currentNorthing = value;
                  });
                },
                isLatitude: false,
                label: 'Northing (ft)',
                isGridCoordinate: true,
              ),
              const SizedBox(height: 10),
              // OLD: Keep original text fields for backward compatibility
              const Text(
                'Or use traditional input:',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              TextFormField(
                controller: _eastingController,
                decoration: const InputDecoration(labelText: 'Easting (ft) - Direct Input'),
                keyboardType: TextInputType.number,
                validator: (value) => null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _northingController,
                decoration: const InputDecoration(labelText: 'Northing (ft) - Direct Input'),
                keyboardType: TextInputType.number,
                validator: (value) => null,
              ),
            ],
          )
        : Column(
            children: [
              // NEW: Enhanced coordinate input for geographic coordinates
              CoordinateInputField(
                onCoordinateEntered: (value) {
                  setState(() {
                    _currentLatitude = value;
                  });
                },
                isLatitude: true,
                label: 'Latitude',
              ),
              const SizedBox(height: 10),
              CoordinateInputField(
                onCoordinateEntered: (value) {
                  setState(() {
                    _currentLongitude = value;
                  });
                },
                isLatitude: false,
                label: 'Longitude',
              ),
              const SizedBox(height: 10),
              // OLD: Keep original text fields for backward compatibility
              const Text(
                'Or use decimal degrees only:',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              TextFormField(
                controller: _latitudeController,
                decoration: const InputDecoration(labelText: 'Latitude - Decimal Degrees Only'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) => null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _longitudeController,
                decoration: const InputDecoration(labelText: 'Longitude - Decimal Degrees Only'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) => null,
              ),
            ],
          );
  }

  Widget _buildBannerAd() {
    if (!_isBannerAdLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      alignment: Alignment.center,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(4),
      ),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isGridToGeo ? 'Manual Grid Entry' : 'Manual Geo Entry'),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Banner Ad at the top[citation:1]
              _buildBannerAd(),
              
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _idController,
                        decoration: const InputDecoration(labelText: 'ID/Name'),
                        validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 20),
                      _buildInputFields(),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _addCoordinate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkRed,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: const Text('Add Coordinate', style: TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Added Coordinates:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      
                      // Coordinate List
                      if (_coordinates.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'No coordinates added yet',
                            style: TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                        )
                      else
                        ..._coordinates.asMap().entries.map((entry) {
                          final index = entry.key;
                          final coord = entry.value;
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              title: Text(widget.isGridToGeo
                                  ? 'Easting: ${coord['easting']?.toStringAsFixed(2)} ft, Northing: ${coord['northing']?.toStringAsFixed(2)} ft'
                                  : 'Lat: ${coord['latitude']?.toStringAsFixed(6)}, Lon: ${coord['longitude']?.toStringAsFixed(6)}'),
                              subtitle: !widget.isGridToGeo 
                                  ? Text('DMS: ${CoordinateConverter.decimalToDMS(coord['latitude']!, isLatitude: true)}\n'
                                          'DMS: ${CoordinateConverter.decimalToDMS(coord['longitude']!, isLatitude: false)}')
                                  : null,
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => setState(() => _coordinates.removeAt(index)),
                              ),
                            ),
                          );
                        }),
                      
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _saveCoordinates,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkRed,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Convert and View', style: TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(height: 20), // Extra padding at bottom
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}