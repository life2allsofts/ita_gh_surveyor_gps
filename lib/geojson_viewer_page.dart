import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map_screen.dart';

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
  
  // Selection mode variables
  Set<String> _selectedPoints = {};
  bool _selectionMode = false;
  
  // Ad-related variables
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadGeoJson();
    _searchController.addListener(_filterFeatures);
    _loadBannerAd();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _bannerAd?.dispose();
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
          setState(() => _isAdLoaded = true);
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
        _selectedPoints.clear();
        _selectionMode = false;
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

    for (final feature in _features) {
      if (feature.id.toLowerCase().contains(lowerQuery)) {
        allSuggestions.add(feature.id);
      }
      if (feature.town != null && feature.town!.toLowerCase().contains(lowerQuery)) {
        allSuggestions.add(feature.town!);
      }
    }

    return allSuggestions.toSet().toList();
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
      return {
        'Easting (ft)': _safeFormatNumber(feature.properties['easting_ft']),
        'Northing (ft)': _safeFormatNumber(feature.properties['northing_ft']),
        'Easting (m)': _safeFormatNumber(feature.properties['easting_m']),
        'Northing (m)': _safeFormatNumber(feature.properties['northing_m']),
      };
    } else {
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
      originalValues.addAll({
        'Original Latitude': feature.lat.toStringAsFixed(6),
        'Original Longitude': feature.lon.toStringAsFixed(6),
      });
    } else {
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

  // Selection mode methods
  void _toggleSelectionMode() {
    setState(() {
      _selectionMode = !_selectionMode;
      if (!_selectionMode) {
        _selectedPoints.clear();
      }
    });
  }

  void _togglePointSelection(String pointId) {
    setState(() {
      if (_selectedPoints.contains(pointId)) {
        _selectedPoints.remove(pointId);
      } else {
        _selectedPoints.add(pointId);
      }
    });
  }

  void _selectAllPoints() {
    setState(() {
      _selectedPoints.addAll(_filteredFeatures.map((f) => f.id));
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedPoints.clear();
    });
  }

  void _openSelectedPointsOnMap() {
    if (_selectedPoints.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select at least one point'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }
    
    final selectedFeatures = _features
        .where((feature) => _selectedPoints.contains(feature.id))
        .toList();
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MultiPointMapScreen(
          points: selectedFeatures,
          title: '${selectedFeatures.length} Selected Points',
        ),
      ),
    );
  }

  // CSV Export Functions
  String _generateCSVContent(List<Feature> features) {
    final csvBuffer = StringBuffer();
    
    final headers = ['ID', 'Town', 'Latitude', 'Longitude'];
    if (widget.reverseConversion) {
      headers.addAll(['Easting (ft)', 'Northing (ft)', 'Easting (m)', 'Northing (m)']);
    } else {
      headers.addAll(['Lat (DMS)', 'Lon (DMS)', 'Original Easting (ft)', 'Original Northing (ft)']);
    }
    csvBuffer.writeln(headers.join(','));
    
    for (final feature in features) {
      final displayValues = _getDisplayValues(feature);
      final originalValues = _getOriginalValues(feature);
      
      final row = [
        feature.id,
        feature.town ?? '',
        feature.lat.toString(),
        feature.lon.toString(),
      ];
      
      if (widget.reverseConversion) {
        row.addAll([
          displayValues['Easting (ft)'] ?? '',
          displayValues['Northing (ft)'] ?? '',
          displayValues['Easting (m)'] ?? '',
          displayValues['Northing (m)'] ?? '',
        ]);
      } else {
        row.addAll([
          displayValues['Lat (DMS)'] ?? '',
          displayValues['Lon (DMS)'] ?? '',
          originalValues['Original Easting (ft)'] ?? '',
          originalValues['Original Northing (ft)'] ?? '',
        ]);
      }
      
      final quotedRow = row.map((value) {
        if (value.contains(',') || value.contains('"')) {
          return '"${value.replaceAll('"', '""')}"';
        }
        return value;
      }).toList();
      
      csvBuffer.writeln(quotedRow.join(','));
    }
    
    return csvBuffer.toString();
  }

  String _formatPropertyKey(String key) {
    return key.replaceAll('_', ' ').replaceAllMapped(
      RegExp(r'\b\w'),
      (match) => match.group(0)!.toUpperCase(),
    );
  }

  String _sanitizeFileName(String input) {
    return input.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(RegExp(r'\s+'), '_');
  }

  Future<void> _showExportDialog(List<Feature> features, {bool isSinglePoint = false}) async {
    if (features.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No data to export'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final csvContent = _generateCSVContent(features);
    String sanitizedId = isSinglePoint ? _sanitizeFileName(features.first.id) : 'multiple';
    String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    String fileName = widget.reverseConversion 
        ? 'grid_coordinates_${sanitizedId}_$timestamp.csv'
        : 'geo_coordinates_${sanitizedId}_$timestamp.csv';

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(isSinglePoint ? 'Export Single Point' : 'Export Multiple Points'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isSinglePoint 
                ? 'Export: ${features.first.id}'
                : 'Export ${features.length} points'),
              const SizedBox(height: 8),
              Text(
                'File: $fileName',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _shareCSV(csvContent, fileName, features);
              },
              child: const Text('SHARE VIA APPS'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _saveCSVWithFilePicker(csvContent, fileName);
              },
              child: const Text('SAVE TO DEVICE'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _shareCSV(String csvContent, String fileName, List<Feature> features) async {
    try {
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/$fileName';
      final file = File(filePath);
      await file.writeAsString(csvContent);
      
      if (!await file.exists()) {
        throw Exception('Failed to create temporary file for sharing');
      }
      
      await Share.shareXFiles(
        [XFile(filePath)],
        text: features.length == 1
            ? 'Point ${features.first.id} - Coordinates Data'
            : '${features.length} Points - Coordinates Data',
        subject: 'Coordinates Data Export',
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('CSV shared successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing CSV: $e'),
            backgroundColor: AppColors.errorRed,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _saveCSVWithFilePicker(String csvContent, String fileName) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Saving file...'),
            ],
          ),
        ),
      );

      final csvBytes = Uint8List.fromList(utf8.encode(csvContent));
      
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save CSV File',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['csv'],
        bytes: csvBytes,
      );
      
      if (mounted) Navigator.of(context).pop();
      
      if (outputPath == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Save cancelled'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('✅ CSV saved successfully!'),
                const SizedBox(height: 4),
                Text(
                  'Saved as: $fileName',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
      
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      
      String errorMessage = 'Failed to save file';
      
      if (e.toString().contains('Permission denied')) {
        errorMessage = 'Storage permission denied. Please check app permissions.';
      } else if (e.toString().contains('Invalid argument')) {
        errorMessage = 'Could not save file. Please try a different location.';
      } else if (e.toString().contains('cancel')) {
        errorMessage = 'Save was cancelled.';
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.errorRed,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _selectionMode
            ? Text('${_selectedPoints.length} selected')
            : Text(
                widget.reverseConversion
                    ? 'Grid Coordinates Viewer'
                    : 'Geo Coordinates Viewer',
              ),
        actions: [
          if (!_selectionMode) ...[
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _isLoading ? null : _loadGeoJson,
            ),
            if (_filteredFeatures.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.download),
                onPressed: _isLoading ? null : () => _showExportDialog(_filteredFeatures),
                tooltip: 'Export all visible points',
              ),
            IconButton(
              icon: const Icon(Icons.map),
              onPressed: _toggleSelectionMode,
              tooltip: 'Select points for map view',
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.map),
              onPressed: _openSelectedPointsOnMap,
              tooltip: 'View selected points on map',
              color: _selectedPoints.isEmpty ? Colors.grey : Colors.white,
            ),
            IconButton(
              icon: const Icon(Icons.select_all),
              onPressed: _selectAllPoints,
              tooltip: 'Select all points',
            ),
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: _clearSelection,
              tooltip: 'Clear selection',
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _toggleSelectionMode,
              tooltip: 'Exit selection mode',
            ),
          ],
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_isAdLoaded && _bannerAd != null)
              Container(
                alignment: Alignment.center,
                width: double.infinity,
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
                          color: _selectedPoints.contains(feature.id)
                              ? AppColors.darkRed.withOpacity(0.1)
                              : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: _selectedPoints.contains(feature.id)
                                  ? AppColors.darkRed
                                  : AppColors.darkRed,
                              width: _selectedPoints.contains(feature.id) ? 3 : 1.5,
                            ),
                          ),
                          child: InkWell(
                            onTap: _selectionMode
                                ? () => _togglePointSelection(feature.id)
                                : null,
                            onLongPress: () {
                              if (!_selectionMode) {
                                _toggleSelectionMode();
                                _togglePointSelection(feature.id);
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            if (_selectionMode)
                                              Checkbox(
                                                value: _selectedPoints.contains(feature.id),
                                                onChanged: (value) => _togglePointSelection(feature.id),
                                              ),
                                            Expanded(
                                              child: Text(
                                                'ID: ${feature.id}',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                  color: AppColors.darkRed,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!_selectionMode)
                                        IconButton(
                                          icon: const Icon(Icons.download, size: 20),
                                          onPressed: () => _showExportDialog([feature], isSinglePoint: true),
                                          tooltip: 'Export this point to CSV',
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Divider(height: 1),
                                  const SizedBox(height: 12),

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

                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      ElevatedButton(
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
                                      if (!_selectionMode)
                                        ElevatedButton.icon(
                                          onPressed: () => _showExportDialog([feature], isSinglePoint: true),
                                          icon: const Icon(Icons.download, size: 16),
                                          label: const Text('Export'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green[700],
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8,
                                              horizontal: 16,
                                            ),
                                          ),
                                        ),
                                      if (_selectionMode)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: _selectedPoints.contains(feature.id)
                                                ? AppColors.darkRed
                                                : Colors.grey[300],
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            _selectedPoints.contains(feature.id) ? 'Selected' : 'Tap to select',
                                            style: TextStyle(
                                              color: _selectedPoints.contains(feature.id)
                                                  ? Colors.white
                                                  : Colors.grey[700],
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: _selectionMode
          ? FloatingActionButton.extended(
              onPressed: _selectedPoints.isEmpty ? null : _openSelectedPointsOnMap,
              icon: const Icon(Icons.map),
              label: Text('View ${_selectedPoints.length} on Map'),
              backgroundColor: _selectedPoints.isEmpty
                  ? Colors.grey
                  : AppColors.darkRed,
              foregroundColor: Colors.white,
            )
          : (_filteredFeatures.isNotEmpty
              ? FloatingActionButton.extended(
                  onPressed: _isLoading ? null : () => _showExportDialog(_filteredFeatures),
                  icon: const Icon(Icons.download),
                  label: Text('Export All (${_filteredFeatures.length})'),
                  backgroundColor: AppColors.darkRed,
                )
              : null),
    );
  }
}