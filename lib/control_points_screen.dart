// control_points_screen.dart - UPDATED WITH BUTTONS
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ita_gh_surveyor_gps/screens/control_point_detail_screen.dart';

class ControlPointsScreen extends StatefulWidget {
  const ControlPointsScreen({super.key});

  @override
  State<ControlPointsScreen> createState() => _ControlPointsScreenState();
}

class _ControlPointsScreenState extends State<ControlPointsScreen> {
  List<Feature> _controlPoints = [];
  List<Feature> _filteredPoints = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;
  String _searchMessage = '';
  
  // Ad-related variables
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  late List<GlobalKey> _cardKeys;
  
  // Interstitial Ad variables
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadControlPoints();
    _searchController.addListener(_filterPoints);
    _loadBannerAd();
    _loadInterstitialAd();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }

  void _loadBannerAd() {
    final adUnitId = Platform.isAndroid 
        ? 'ca-app-pub-4334052584109954/3711544443'
        : 'ca-app-pub-4334052584109954/7691970296';
    
    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          ad.dispose();
          Future.delayed(const Duration(seconds: 30), () {
            if (mounted) _loadBannerAd();
          });
        },
      ),
    )..load();
  }

  void _loadInterstitialAd() {
    final adUnitId = Platform.isAndroid
        ? 'ca-app-pub-4334052584109954/2942455509'
        : 'ca-app-pub-4334052584109954/2942455509';

    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(
        keywords: ['maps', 'navigation', 'surveying', 'ghana', 'gps'],
      ),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;
          
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (InterstitialAd ad) {
              ad.dispose();
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
              ad.dispose();
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          Future.delayed(const Duration(seconds: 60), () {
            if (mounted) _loadInterstitialAd();
          });
        },
      ),
    );
  }

  void _showInterstitialAd() {
    if (_isInterstitialAdLoaded && _interstitialAd != null) {
      _interstitialAd!.show();
    }
  }

  Future<void> _launchGoogleMapsWithAd(double lat, double lon) async {
    _showInterstitialAd();
    await Future.delayed(const Duration(milliseconds: 100));
    await _launchGoogleMaps(lat, lon);
  }

  Future<void> _loadControlPoints() async {
    setState(() {
      _isLoading = true;
      _searchMessage = '';
    });

    try {
      final jsonString = await rootBundle.loadString('assets/control_points.geojson');
      final jsonData = json.decode(jsonString);
      final features = jsonData['features'] as List<dynamic>;
      
      final points = features.map((feature) {
        final properties = Map<String, dynamic>.from(feature['properties']);
        final geometry = feature['geometry'];
        final coordinates = geometry['coordinates'] as List<dynamic>;
        
        return Feature(
          id: properties['id'] ?? 'N/A',
          lat: coordinates[1] as double,
          lon: coordinates[0] as double,
          town: properties['town'],
          properties: properties,
        );
      }).toList();

      setState(() {
        _controlPoints = points;
        _filteredPoints = points;
        _cardKeys = List.generate(_controlPoints.length, (index) => GlobalKey());
      });
    } catch (e) {
      setState(() => _searchMessage = 'Error loading points: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _filterPoints() {
    final query = _searchController.text.trim();
    setState(() {
      _filteredPoints = _controlPoints.where((point) => 
        point.matchesQuery(query)).toList();
      
      _searchMessage = _filteredPoints.isEmpty && query.isNotEmpty
          ? 'No points match "$query"'
          : '';
    });
  }

  List<String> _getSuggestions(String query) {
    if (query.isEmpty) return [];
    
    final allSuggestions = <String>[];
    final lowerQuery = query.toLowerCase();
    
    for (final point in _controlPoints) {
      if (point.id.toLowerCase().contains(lowerQuery)) {
        allSuggestions.add(point.id);
      }
      if (point.town != null && point.town!.toLowerCase().contains(lowerQuery)) {
        allSuggestions.add(point.town!);
      }
    }

    return allSuggestions.toSet().toList();
  }

  void _searchAndScroll(String id) {
    final index = _controlPoints.indexWhere((point) => point.id == id);
    if (index != -1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Scrollable.ensureVisible(
          _cardKeys[index].currentContext!,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  void _openControlPointDetails(Feature point) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ControlPointDetailScreen(
          controlPoint: point,
          onNavigateToMaps: () {
            _launchGoogleMapsWithAd(point.lat, point.lon);
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          onExportToCSV: () {
            // Export will be handled in the detail screen
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Control Point Navigator'),
      ),
      body: Column(
        children: [
          if (_isAdLoaded && _bannerAd != null)
            Container(
              alignment: Alignment.center,
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
          
          Padding(
            padding: const EdgeInsets.all(16),
            child: Autocomplete<String>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                return _getSuggestions(textEditingValue.text);
              },
              onSelected: (String selection) {
                _searchController.text = selection;
                _searchAndScroll(selection);
              },
              fieldViewBuilder: (
                BuildContext context,
                TextEditingController controller,
                FocusNode focusNode,
                VoidCallback onFieldSubmitted,
              ) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    labelText: 'Search by ID or Town',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        controller.clear();
                        _filterPoints();
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              },
              optionsViewBuilder: (
                BuildContext context,
                AutocompleteOnSelected<String> onSelected,
                Iterable<String> options,
              ) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4.0,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: 200,
                        maxWidth: MediaQuery.of(context).size.width - 32,
                      ),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: options.length,
                        itemBuilder: (BuildContext context, int index) {
                          final option = options.elementAt(index);
                          return InkWell(
                            onTap: () => onSelected(option),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(option),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_searchMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                _searchMessage,
                style: TextStyle(color: AppColors.errorRed),
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildPointsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPointsList() {
    if (_filteredPoints.isEmpty) {
      return const Center(child: Text('No control points found'));
    }

    return ListView.builder(
      itemCount: _filteredPoints.length,
      itemBuilder: (context, index) {
        final point = _filteredPoints[index];
        
        return Card(
          key: _cardKeys[index],
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: Icon(
              point.properties['status'] == 'Damaged'
                  ? Icons.warning
                  : Icons.location_pin,
              color: AppColors.darkRed,
              size: 30,
            ),
            title: Text(
              point.id,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(point.town ?? 'Unknown location'),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.visibility, size: 16),
                      label: const Text('Details'),
                      onPressed: () => _openControlPointDetails(point),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: const Size(0, 30),
                      ),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.map, size: 16),
                      label: const Text('View on Maps'),
                      onPressed: () => _launchGoogleMapsWithAd(point.lat, point.lon),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: const Size(0, 30),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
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
}