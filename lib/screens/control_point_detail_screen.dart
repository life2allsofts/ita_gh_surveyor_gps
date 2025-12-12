// control_point_detail_screen.dart 
import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';

class ControlPointDetailScreen extends StatefulWidget {
  final Feature controlPoint;
  final VoidCallback onNavigateToMaps;
  final VoidCallback onExportToCSV;
  
  const ControlPointDetailScreen({
    Key? key,
    required this.controlPoint,
    required this.onNavigateToMaps,
    required this.onExportToCSV,
  }) : super(key: key);

  @override
  State<ControlPointDetailScreen> createState() => _ControlPointDetailScreenState();
}

class _ControlPointDetailScreenState extends State<ControlPointDetailScreen> {
  // Ad-related variables
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  
  // Interstitial Ad variables
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;
  
  // Track copy status for feedback
  Map<String, bool> _copiedStatus = {};
  Timer? _copyFeedbackTimer;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    _loadInterstitialAd();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    _copyFeedbackTimer?.cancel();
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
        keywords: ['export', 'csv', 'surveying', 'data', 'ghana'],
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

  Future<void> _copyToClipboard(String text, String key) async {
    await Clipboard.setData(ClipboardData(text: text));
    
    setState(() {
      _copiedStatus[key] = true;
    });
    
    _copyFeedbackTimer?.cancel();
    _copyFeedbackTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copiedStatus[key] = false;
        });
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied $key to clipboard'),
        backgroundColor: AppColors.darkRed,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatPropertyKey(String key) {
    // Special formatting for specific keys
    if (key.toLowerCase() == 'original easting') {
      return 'Original Easting';
    } else if (key.toLowerCase() == 'original northing (ft)') {
      return 'Original Northing (ft)';
    }
    
    // Format other keys: replace underscores with spaces and capitalize first letter of each word
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isNotEmpty 
            ? word[0].toUpperCase() + word.substring(1).toLowerCase() 
            : '')
        .join(' ');
  }

  String _sanitizeFileName(String name) {
    // Remove or replace characters that are invalid for filenames
    return name
        .replaceAll(' ', '_')
        .replaceAll('/', '_')
        .replaceAll('(', '_')
        .replaceAll(')', '_')
        .replaceAll('\\', '_')
        .replaceAll('*', '_')
        .replaceAll('?', '_')
        .replaceAll('"', '_')
        .replaceAll('<', '_')
        .replaceAll('>', '_')
        .replaceAll('|', '_')
        .replaceAll(':', '_');
  }

  Future<void> _exportToCSV() async {
    try {
      // 1. Show interstitial ad
      _showInterstitialAd();
      
      // 2. Prepare CSV content
      final csvBuffer = StringBuffer();
      final headers = ['ID', 'Town', 'Latitude', 'Longitude'] + 
          widget.controlPoint.properties.keys.map(_formatPropertyKey).toList();
      csvBuffer.writeln(headers.join(','));
      final data = [
        widget.controlPoint.id,
        widget.controlPoint.town ?? 'Unknown',
        widget.controlPoint.lat.toStringAsFixed(6),
        widget.controlPoint.lon.toStringAsFixed(6),
      ] + widget.controlPoint.properties.values.map((v) => v.toString()).toList();
      csvBuffer.writeln(data.join(','));

      // 3. Create a valid, sanitized file name
      String sanitizedId = _sanitizeFileName(widget.controlPoint.id);
      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String fileName = 'control_point_${sanitizedId}_$timestamp.csv';
      
      // 4. Show dialog with options
      await showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Export CSV File'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Export Control Point: ${widget.controlPoint.id}'),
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
                  _shareCSV(csvBuffer.toString(), fileName);
                },
                child: const Text('SHARE VIA APPS'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _saveCSVWithFilePicker(csvBuffer.toString(), fileName);
                },
                child: const Text('SAVE TO DEVICE'),
              ),
            ],
          );
        },
      );
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error exporting CSV: ${e.toString()}'),
          backgroundColor: AppColors.errorRed,
          duration: const Duration(seconds: 4),
        ),
      );
      print('Export error: $e');
    }
  }

  Future<void> _shareCSV(String csvContent, String fileName) async {
    try {
      // Save to temporary directory first
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/$fileName';
      final file = File(filePath);
      await file.writeAsString(csvContent);
      
      // Verify file was created
      if (!await file.exists()) {
        throw Exception('Failed to create temporary file for sharing');
      }
      
      // Share via apps
      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Control Point ${widget.controlPoint.id} - Survey Data',
        subject: 'Control Point Data Export',
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSV shared successfully!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error sharing CSV: $e'),
          backgroundColor: AppColors.errorRed,
          duration: const Duration(seconds: 3),
        ),
      );
      print('Share error: $e');
    }
  }

  Future<void> _saveCSVWithFilePicker(String csvContent, String fileName) async {
    try {
      // Show loading indicator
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

      // Convert the CSV string to bytes
      final csvBytes = Uint8List.fromList(utf8.encode(csvContent));
      
      // Use file_picker to save the file
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save CSV File',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['csv'],
        bytes: csvBytes,
      );
      
      // Close loading dialog
      if (mounted) Navigator.of(context).pop();
      
      if (outputPath == null) {
        // User cancelled
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Save cancelled'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
        return;
      }
      
      // Show success message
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
      
      print('File saved to: $outputPath');
      
    } catch (e) {
      // Close loading dialog if still showing
      if (mounted) Navigator.of(context).pop();
      
      String errorMessage = 'Failed to save file';
      
      // More specific error messages
      if (e.toString().contains('Permission denied')) {
        errorMessage = 'Storage permission denied. Please check app permissions.';
      } else if (e.toString().contains('Invalid argument')) {
        errorMessage = 'Could not save file. Please try a different location.';
      } else if (e.toString().contains('cancel')) {
        errorMessage = 'Save was cancelled.';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.errorRed,
          duration: const Duration(seconds: 4),
        ),
      );
      print('Save error details: $e');
    }
  }

  Widget _buildDetailItem({
    required String label,
    required String value,
    required String copyKey,
    bool showCopyButton = true,
  }) {
    final formattedLabel = _formatPropertyKey(label);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formattedLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value,
                  style: TextStyle(
                    color: AppColors.textDark.withOpacity(0.8),
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          if (showCopyButton)
            IconButton(
              icon: Icon(
                _copiedStatus[copyKey] == true 
                    ? Icons.check 
                    : Icons.copy,
                color: _copiedStatus[copyKey] == true 
                    ? Colors.green 
                    : AppColors.darkRed,
                size: 20,
              ),
              onPressed: () => _copyToClipboard(value, formattedLabel),
              tooltip: 'Copy to clipboard',
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.controlPoint.id),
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
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main details
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                widget.controlPoint.properties['status'] == 'Damaged'
                                    ? Icons.warning
                                    : Icons.location_pin,
                                color: AppColors.darkRed,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  widget.controlPoint.id,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _buildDetailItem(
                            label: 'ID',
                            value: widget.controlPoint.id,
                            copyKey: 'id',
                          ),
                          _buildDetailItem(
                            label: 'Town',
                            value: widget.controlPoint.town ?? 'Unknown',
                            copyKey: 'town',
                          ),
                          _buildDetailItem(
                            label: 'Latitude',
                            value: widget.controlPoint.lat.toStringAsFixed(6),
                            copyKey: 'latitude',
                          ),
                          _buildDetailItem(
                            label: 'Longitude',
                            value: widget.controlPoint.lon.toStringAsFixed(6),
                            copyKey: 'longitude',
                          ),
                          _buildDetailItem(
                            label: 'Coordinates',
                            value: '${widget.controlPoint.lat.toStringAsFixed(6)}, ${widget.controlPoint.lon.toStringAsFixed(6)}',
                            copyKey: 'coordinates',
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Additional properties
                  if (widget.controlPoint.properties.isNotEmpty)
                    Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(top: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Additional Properties',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...widget.controlPoint.properties.entries.map(
                              (entry) => _buildDetailItem(
                                label: entry.key,
                                value: entry.value.toString(),
                                copyKey: entry.key,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  // Action buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      children: [
                        // View on Maps button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.map, size: 24),
                            label: const Text(
                              'View on Maps',
                              style: TextStyle(fontSize: 16),
                            ),
                            onPressed: widget.onNavigateToMaps,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[700],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        // Export to CSV button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.download, size: 24),
                            label: const Text(
                              'Export to CSV',
                              style: TextStyle(fontSize: 16),
                            ),
                            onPressed: _exportToCSV,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[700],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        // Copy All Details button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.copy_all, size: 24),
                            label: const Text(
                              'Copy All Details',
                              style: TextStyle(fontSize: 16),
                            ),
                            onPressed: () {
                              final details = StringBuffer();
                              details.writeln('ID: ${widget.controlPoint.id}');
                              details.writeln('Town: ${widget.controlPoint.town ?? 'Unknown'}');
                              details.writeln('Latitude: ${widget.controlPoint.lat.toStringAsFixed(6)}');
                              details.writeln('Longitude: ${widget.controlPoint.lon.toStringAsFixed(6)}');
                              details.writeln('Coordinates: ${widget.controlPoint.lat.toStringAsFixed(6)}, ${widget.controlPoint.lon.toStringAsFixed(6)}');
                              
                              for (final entry in widget.controlPoint.properties.entries) {
                                details.writeln('${_formatPropertyKey(entry.key)}: ${entry.value}');
                              }
                              
                              _copyToClipboard(details.toString(), 'all_details');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.darkRed,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}