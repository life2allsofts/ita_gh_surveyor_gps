import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';

class KMLExportDialog extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onExport;
  final bool showAreaHint;
  final int pointCount;

  const KMLExportDialog({
    super.key,
    required this.title,
    required this.description,
    required this.onExport,
    this.showAreaHint = false,
    required this.pointCount,
  });

  static Future<void> show({
    required BuildContext context,
    required String title,
    required String description,
    required VoidCallback onExport,
    bool showAreaHint = false,
    required int pointCount,
  }) {
    return showDialog(
      context: context,
      builder: (context) => KMLExportDialog(
        title: title,
        description: description,
        onExport: onExport,
        showAreaHint: showAreaHint,
        pointCount: pointCount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Export $pointCount point${pointCount > 1 ? 's' : ''} as KML file:'),
          const SizedBox(height: 8),
          const Text('• View in Google Earth'),
          const Text('• Import into GIS software'),
          const Text('• Share with colleagues'),
          if (showAreaHint && pointCount >= 3) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: const Text(
                'For area calculation and polygon export, use the Area Calculation feature',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            onExport();
          },
          child: const Text('Export KML'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.darkRed,
          ),
        ),
      ],
    );
  }
}