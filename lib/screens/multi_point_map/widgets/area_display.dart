import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';

class AreaDisplay {
  static Widget buildAreaDisplay(Map<String, dynamic> areaData) {
    if (!areaData['isValidPolygon']) {
      return _buildInsufficientPointsWarning();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📐 AREA CALCULATION',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Metric Units:',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          _buildAreaRow(
            'Square Meters',
            '${areaData['squareMeters'].toStringAsFixed(2)} m²',
          ),
          _buildAreaRow(
            'Hectares',
            '${areaData['hectares'].toStringAsFixed(4)} ha',
          ),

          const SizedBox(height: 8),
          const Text(
            'Imperial Units:',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          _buildAreaRow(
            'Square Feet',
            '${areaData['squareFeet'].toStringAsFixed(2)} ft²',
          ),
          _buildAreaRow(
            'Acres',
            '${areaData['acres'].toStringAsFixed(4)} acres',
          ),

          const SizedBox(height: 8),
          Text(
            'Based on ${areaData['points']} boundary points',
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // Update the showAreaDetailsDialog to remove plots:
  static void showAreaDetailsDialog({
    required BuildContext context,
    required Map<String, dynamic> areaData,
    required VoidCallback onGenerateReport,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📐 Area Calculation Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Boundary Points', '${areaData['points']}'),
              _buildDetailRow('Calculation Method', 'Shoelace Formula'),
              _buildDetailRow(
                'Coordinate System',
                areaData['coordinateSystem']?.toString() ?? 'Unknown',
              ),
              const Divider(height: 20),

              const Text(
                'Metric Units:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              _buildDetailRow(
                'Square Meters',
                '${areaData['squareMeters'].toStringAsFixed(2)} m²',
              ),
              _buildDetailRow(
                'Hectares',
                '${areaData['hectares'].toStringAsFixed(4)} ha',
              ),

              const SizedBox(height: 12),
              const Text(
                'Imperial Units:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              _buildDetailRow(
                'Square Feet',
                '${areaData['squareFeet'].toStringAsFixed(2)} ft²',
              ),
              _buildDetailRow(
                'Acres',
                '${areaData['acres'].toStringAsFixed(4)} acres',
              ),

              const Divider(height: 20),
              const Text(
                'Conversion Factors:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('• 1 foot = 0.3048 meters'),
              const Text('• 1 sq ft = 0.09290304 sq m'),
              const Text('• 1 acre = 43,560 sq ft'),
              const Text('• 1 acre = 4046.8564224 sq m'),
              const Text('• 1 hectare = 10,000 sq m'),
              const Text('• 1 hectare = 2.47105 acres'),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.yellow[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.yellow[200]!),
                ),
                child: const Text(
                  'Note: Calculations use precise conversion factors for accuracy.',
                  style: TextStyle(fontSize: 12, color: Colors.orange),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: onGenerateReport,
            child: const Text('Generate Report'),
          ),
        ],
      ),
    );
  }

  static Widget _buildInsufficientPointsWarning() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: Colors.orange),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'At least 3 points are required to calculate an area.',
              style: TextStyle(color: Colors.orange[700], fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildAreaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
          ),
        ],
      ),
    );
  }

  static Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  static Future<void> generateAreaReport(
    BuildContext context,
    Map<String, dynamic> areaData,
  ) async {
    final report = _createAreaReport(areaData);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Area Report'),
        content: const Text('Export the area calculation report as:'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _shareTextReport(report);
            },
            child: const Text('Share as Text'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _saveReportAsCSV(context, areaData);
            },
            child: const Text('Save as CSV'),
          ),
        ],
      ),
    );
  }

  static String _createAreaReport(Map<String, dynamic> areaData) {
    final buffer = StringBuffer();

    buffer.writeln('========================================');
    buffer.writeln('      CADASTRAL SURVEY REPORT');
    buffer.writeln('      ITA GH SURVEYOR GPS');
    buffer.writeln('========================================');
    buffer.writeln('');
    buffer.writeln('Report Date: ${DateTime.now()}');
    buffer.writeln('Boundary Points: ${areaData['points']}');
    buffer.writeln('');
    buffer.writeln('=== AREA CALCULATION RESULTS ===');
    buffer.writeln('');
    buffer.writeln(
      'Square Meters: ${areaData['squareMeters'].toStringAsFixed(2)} m²',
    );
    buffer.writeln('Hectares: ${areaData['hectares'].toStringAsFixed(4)} ha');
    buffer.writeln('Acres: ${areaData['acres'].toStringAsFixed(4)} acres');
    buffer.writeln(
      'Plots (100ft × 50ft): ${areaData['plots'].toStringAsFixed(2)} plots',
    );
    buffer.writeln('');
    buffer.writeln('=== CONVERSION FACTORS ===');
    buffer.writeln('1 Hectare = 2.47105 Acres');
    buffer.writeln('1 Acre = 4046.86 Square Meters');
    buffer.writeln('1 Plot = 464.5 Square Meters');
    buffer.writeln('');
    buffer.writeln('=== METHODOLOGY ===');
    buffer.writeln('Calculation: Gauss Area Formula');
    buffer.writeln('Coordinates: WGS84 Geographic');
    buffer.writeln('Earth Radius: 6,371,000 meters');
    buffer.writeln('');
    buffer.writeln('=== DISCLAIMER ===');
    buffer.writeln('This report is for preliminary calculations.');
    buffer.writeln('For official cadastral surveys, always verify');
    buffer.writeln('with ground measurements by licensed surveyors.');
    buffer.writeln('');
    buffer.writeln('========================================');

    return buffer.toString();
  }

  static Future<void> _shareTextReport(String report) async {
    try {
      final dir = await getTemporaryDirectory();
      final filePath =
          '${dir.path}/area_report_${DateTime.now().millisecondsSinceEpoch}.txt';
      final file = File(filePath);
      await file.writeAsString(report);

      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Cadastral Area Calculation Report',
        subject: 'Survey Area Report - ITA GH Surveyor GPS',
      );
    } catch (e) {
      // Error handling
    }
  }

  static Future<void> _saveReportAsCSV(
    BuildContext context,
    Map<String, dynamic> areaData,
  ) async {
    try {
      final csvBuffer = StringBuffer();

      csvBuffer.writeln('Category,Measurement,Value,Unit');
      csvBuffer.writeln('Boundary,Points,${areaData['points']},count');
      csvBuffer.writeln(
        'Area,Square Meters,${areaData['squareMeters'].toStringAsFixed(2)},m²',
      );
      csvBuffer.writeln(
        'Area,Hectares,${areaData['hectares'].toStringAsFixed(4)},ha',
      );
      csvBuffer.writeln(
        'Area,Acres,${areaData['acres'].toStringAsFixed(4)},acres',
      );
      csvBuffer.writeln(
        'Area,Plots,${areaData['plots'].toStringAsFixed(2)},plots',
      );
      csvBuffer.writeln('Date,Generated,${DateTime.now()},');
      csvBuffer.writeln('Software,Name,ITA GH Surveyor GPS,');
      csvBuffer.writeln('Software,Version,1.1.0,');

      final csvContent = csvBuffer.toString();
      final fileName =
          'area_report_${DateTime.now().millisecondsSinceEpoch}.csv';

      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/$fileName';
      final file = File(filePath);
      await file.writeAsString(csvContent);

      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Area Calculation CSV Report',
        subject: 'Survey Area Data - ITA GH Surveyor GPS',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating CSV: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }
}
