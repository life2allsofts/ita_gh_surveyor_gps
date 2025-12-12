// sample_downloader.dart
import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class SampleDownloader {
  
  // Grid to Geo sample CSV content
  static const String gridToGeoCSV = '''id,northing,easting
SGGA EX/06/1,333455.777,1199669.571
SG N 16/60/2,2241939.72,267125.04
SGW 3/03/306B1,278338.10,486341.21''';

  // Geo to Grid sample CSV content
  static const String geoToGridCSV = '''id,latitude,longitude
SGGA EX/06/1,5.588219,-0.175130
SG N 16/60/2,10.845183,-2.763999
SGW 3/03/306B1,5.435755,-2.137597''';

  static Future<void> downloadGridToGeoSample(BuildContext context) async {
    await _downloadSampleCSV(
      context: context,
      csvContent: gridToGeoCSV,
      defaultFileName: 'grid_to_geo_sample.csv',
      dialogTitle: 'Save Grid to Geo Sample',
      sampleType: 'Grid to Geo',
    );
  }

  static Future<void> downloadGeoToGridSample(BuildContext context) async {
    await _downloadSampleCSV(
      context: context,
      csvContent: geoToGridCSV,
      defaultFileName: 'geo_to_grid_sample.csv',
      dialogTitle: 'Save Geo to Grid Sample',
      sampleType: 'Geo to Grid',
    );
  }

  static Future<void> _downloadSampleCSV({
    required BuildContext context,
    required String csvContent,
    required String defaultFileName,
    required String dialogTitle,
    required String sampleType,
  }) async {
    try {
      // Show loading dialog with specific sample type
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(color: Colors.blue[800]),
              const SizedBox(width: 20),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Opening file saver...'),
                  const SizedBox(height: 4),
                  Text(
                    '$sampleType Sample',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      // Convert CSV string to bytes
      final csvBytes = Uint8List.fromList(utf8.encode(csvContent));
      
      // Use file_picker to save the file
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: dialogTitle,
        fileName: defaultFileName,
        type: FileType.custom,
        allowedExtensions: ['csv'],
        bytes: csvBytes,
        lockParentWindow: true,
      );
      
      // Close loading dialog
      if (context.mounted) Navigator.of(context).pop();
      
      if (outputPath == null) {
        // User cancelled
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Save cancelled'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }
      
      // Parse and clean the file path
      final fileInfo = _parseFilePath(outputPath);
      
      // Show success message with helpful information
      _showSuccessMessage(
        context: context,
        fileName: defaultFileName,
        fileInfo: fileInfo,
        sampleType: sampleType,
      );
      
      print('✅ $sampleType sample saved to: $outputPath');
      print('📁 Clean path: ${fileInfo['cleanPath']}');
      print('📁 Directory: ${fileInfo['directory']}');
      
    } catch (e) {
      // Close loading dialog if still showing
      if (context.mounted) Navigator.of(context).pop();
      
      // Show user-friendly error message
      _showError(context, e);
      print('❌ Download error: $e');
    }
  }

  static Map<String, String> _parseFilePath(String fullPath) {
    String cleanPath = fullPath;
    
    // Remove document/raw prefix if present (Android content URI)
    if (cleanPath.startsWith('/document/raw:')) {
      cleanPath = cleanPath.replaceFirst('/document/raw:', '');
    }
    
    // Get file name and directory
    final file = File(cleanPath);
    final fileName = file.path.split('/').last;
    final directory = file.parent.path;
    
    // Determine location type
    String locationType = 'Custom Folder';
    if (directory.contains('/Download') || directory.contains('/Downloads')) {
      locationType = 'Downloads Folder';
    } else if (directory.contains('/Documents')) {
      locationType = 'Documents Folder';
    } else if (directory.contains('/DCIM')) {
      locationType = 'Pictures Folder';
    }
    
    return {
      'fullPath': fullPath,
      'cleanPath': cleanPath,
      'fileName': fileName,
      'directory': directory,
      'locationType': locationType,
    };
  }

  static void _showSuccessMessage({
    required BuildContext context,
    required String fileName,
    required Map<String, String> fileInfo,
    required String sampleType,
  }) {
    // Show snackbar first
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Sample saved successfully!'),
                  const SizedBox(height: 2),
                  Text(
                    'Saved to: ${_getShortPath(fileInfo['directory']!)}',
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'DETAILS',
          textColor: Colors.white,
          onPressed: () {
            _showFileDetailsDialog(
              context: context,
              fileName: fileName,
              fileInfo: fileInfo,
              sampleType: sampleType,
            );
          },
        ),
      ),
    );
  }

  static void _showFileDetailsDialog({
    required BuildContext context,
    required String fileName,
    required Map<String, String> fileInfo,
    required String sampleType,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('File Saved Successfully'),
        icon: const Icon(Icons.download_done, color: Colors.green, size: 48),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sample Type
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$sampleType SAMPLE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // File Info Card
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // File Name
                      Row(
                        children: [
                          const Icon(Icons.insert_drive_file, size: 18, color: Colors.blue),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              fileName,
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      // Location Type
                      Row(
                        children: [
                          const Icon(Icons.folder, size: 18, color: Colors.orange),
                          const SizedBox(width: 8),
                          Text(
                            fileInfo['locationType']!,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      // Full Path (selectable)
                      const Text(
                        'Full Path:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: SelectableText(
                          fileInfo['cleanPath']!,
                          style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Usage Instructions
              const Text(
                'How to use this sample:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildInstruction(
                icon: Icons.file_upload,
                text: 'Import this CSV file in the app for conversion',
              ),
              _buildInstruction(
                icon: Icons.edit,
                text: 'Add more rows to the CSV for batch processing',
              ),
              _buildInstruction(
                icon: Icons.share,
                text: 'Share with colleagues for collaboration',
              ),
              const SizedBox(height: 12),
              
              // Tip
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '💡 Tip: You can create a dedicated folder (like "Survey Samples") to keep all your test files organized!',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showOpenInstructions(context, fileInfo['cleanPath']!);
            },
            child: const Text('OPEN FILE'),
          ),
        ],
      ),
    );
  }

  static Widget _buildInstruction({required IconData icon, required String text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.blue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  static void _showOpenInstructions(BuildContext context, String filePath) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How to Open Your File',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Your file has been saved. To open it:',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            
            _buildStep(
              step: 1,
              title: 'Open File Manager',
              description: 'Open your device\'s file manager app',
            ),
            _buildStep(
              step: 2,
              title: 'Navigate to Folder',
              description: 'Go to the folder you selected during save',
            ),
            _buildStep(
              step: 3,
              title: 'Find the File',
              description: 'Look for: ${filePath.split('/').last}',
            ),
            _buildStep(
              step: 4,
              title: 'Open with App',
              description: 'Tap to open with spreadsheet app',
            ),
            
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('GOT IT, THANKS!'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildStep({
    required int step,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.blue[800],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                step.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _getShortPath(String path) {
    final parts = path.split('/');
    if (parts.length <= 3) return path;
    
    // Show last 2-3 parts
    return '.../${parts.sublist(parts.length - 3).join('/')}';
  }

  static void _showError(BuildContext context, Object error) {
    String errorMessage = 'Failed to save file';
    
    if (error.toString().contains('Permission denied')) {
      errorMessage = 'Please select a different folder with write access';
    } else if (error.toString().contains('cancel')) {
      return; // Don't show error for user cancellation
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}