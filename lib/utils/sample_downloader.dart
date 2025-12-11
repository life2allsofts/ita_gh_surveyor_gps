import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class SampleDownloader {
  static Future<void> downloadGridToGeoSample(BuildContext context) async {
    try {
      final filePath = await _saveToPublicDownloads(
        assetPath: 'assets/samples/grid_to_geo_sample.csv',
        fileName: 'grid_to_geo_sample.csv',
      );
      
      if (filePath != null) {
        await _showSuccessDialog(context, filePath, 'Grid to Geo Sample');
      } else {
        // Fallback to clipboard
        await _showErrorFallback(context, 'Could not save to Downloads', 'grid_to_geo');
      }
    } catch (e) {
      await _showErrorFallback(context, e.toString(), 'grid_to_geo');
    }
  }

  static Future<void> downloadGeoToGridSample(BuildContext context) async {
    try {
      final filePath = await _saveToPublicDownloads(
        assetPath: 'assets/samples/geo_to_grid_sample.csv',
        fileName: 'geo_to_grid_sample.csv',
      );
      
      if (filePath != null) {
        await _showSuccessDialog(context, filePath, 'Geo to Grid Sample');
      } else {
        // Fallback to clipboard
        await _showErrorFallback(context, 'Could not save to Downloads', 'geo_to_grid');
      }
    } catch (e) {
      await _showErrorFallback(context, e.toString(), 'geo_to_grid');
    }
  }

  // Add this method - the simplified public downloads function
  static Future<String?> _saveToPublicDownloads({
    required String assetPath,
    required String fileName,
  }) async {
    try {
      // Common paths for Android Downloads folder
      final List<String> possiblePaths = [
        '/storage/emulated/0/Download',
        '/storage/emulated/0/Downloads',
        '/sdcard/Download',
        '/sdcard/Downloads',
      ];
      
      String? downloadsPath;
      
      for (final path in possiblePaths) {
        final dir = Directory(path);
        if (await dir.exists()) {
          downloadsPath = path;
          break;
        }
      }
      
      if (downloadsPath == null) {
        // Fallback to private storage
        return await _saveToPrivateStorage(assetPath, fileName);
      }
      
      // Create app folder
      final appFolder = Directory('$downloadsPath/ITA-Surveyor GPS');
      if (!await appFolder.exists()) {
        await appFolder.create(recursive: true);
      }
      
      // Load and save file
      final byteData = await rootBundle.load(assetPath);
      final filePath = '${appFolder.path}/$fileName';
      await File(filePath).writeAsBytes(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes, 
          byteData.lengthInBytes
        ),
      );
      
      print('✅ File saved to public folder: $filePath');
      return filePath;
    } catch (e) {
      print('❌ Public save failed: $e');
      return await _saveToPrivateStorage(assetPath, fileName);
    }
  }

  // Keep this method for private storage fallback
  static Future<String> _saveToPrivateStorage(
    String assetPath, 
    String fileName
  ) async {
    try {
      // Get app's private documents directory
      final directory = await getApplicationDocumentsDirectory();
      
      // Create downloads folder
      final downloadsDir = Directory('${directory.path}/downloads');
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }
      
      // Load asset
      final byteData = await rootBundle.load(assetPath);
      final buffer = byteData.buffer;
      
      // Create file path
      final filePath = '${downloadsDir.path}/$fileName';
      final file = File(filePath);
      
      // Write file
      await file.writeAsBytes(
        buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
      );
      
      print('📁 File saved to private folder: $filePath');
      return filePath;
    } catch (e) {
      print('❌ Private save failed: $e');
      rethrow;
    }
  }

  static Future<void> _showSuccessDialog(
    BuildContext context, 
    String filePath, 
    String fileName
  ) async {
    final isPublic = filePath.contains('Download') || 
                     filePath.contains('Downloads') ||
                     filePath.contains('emulated');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text(isPublic ? 'Saved to Downloads!' : 'Sample Downloaded'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isPublic
                ? '✅ File saved to your Downloads folder'
                : '✅ File saved to app storage'),
            SizedBox(height: 12),
            Text('📍 **File Location:**', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: SelectableText(
                filePath,
                style: TextStyle(
                  fontSize: 10,
                  fontFamily: 'monospace',
                  color: Colors.grey[700],
                ),
              ),
            ),
            SizedBox(height: 12),
            if (isPublic) ...[
              Text('📱 **How to Access:**', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('• Open your File Manager app'),
              Text('• Go to Downloads folder'),
              Text('• Look for "ITA-Surveyor GPS" folder'),
              SizedBox(height: 12),
            ],
            Text('⚡ **Quick Options:**', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('• Import directly in the app'),
            Text('• Share with colleagues'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
          ElevatedButton.icon(
            icon: Icon(Icons.share),
            label: Text('Share File'),
            onPressed: () async {
              Navigator.pop(context);
              await _shareFile(context, filePath, fileName);
            },
          ),
        ],
      ),
    );
  }

  static Future<void> _shareFile(
    BuildContext context, 
    String filePath, 
    String fileName
  ) async {
    try {
      await Share.shareXFiles(
        [XFile(filePath)],
        text: '''
📍 **ITA-Surveyor GPS Sample File: $fileName**

Use this sample CSV to test coordinate conversions.

📁 **File Location:** $filePath

Get the app from Play Store!
        ''',
        subject: 'ITA-Surveyor GPS Sample CSV',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not share file: ${e.toString()}'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  static Future<void> _showErrorFallback(
    BuildContext context, 
    String error, 
    String type
  ) async {
    print('❌ Download error: $error');
    
    // Fallback: Copy to clipboard
    final data = type == 'grid_to_geo'
        ? '''ID,Northing,Easting
SGGA EX/06/1,333455.777,1199669.571
SG N 16/60/2,2241939.72,267125.04
SGW 3/03/306B1,278338.10,486341.21'''
        : '''ID,Latitude,Longitude
SGGA EX/06/1,5.588219,-0.175130
SG N 16/60/2,10.845183,-2.763999
SGW 3/03/306B1,5.435755,-2.137597''';
    
    await Clipboard.setData(ClipboardData(text: data));
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Using Clipboard Instead'),
        content: Text(
          'File download to Downloads folder failed.\n\n'
          '✅ **Alternative:** Sample data copied to clipboard!\n\n'
          'You can paste it into:\n'
          '• Excel / Google Sheets\n'
          '• Any spreadsheet app\n'
          '• Text editor to save as CSV',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }
}