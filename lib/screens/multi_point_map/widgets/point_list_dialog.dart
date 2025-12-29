import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';

class PointListDialog {
  static void show({
    required BuildContext context,
    required List<Feature> points,
    required Function(Feature) onPointTap,
    required Function(Feature) onLaunchPoint,
    required Function(Feature) onNavigateToPoint,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                _buildDragHandle(),
                _buildHeader(context),
                _buildPointsList(
                  context,
                  scrollController,
                  points,
                  onPointTap,
                  onLaunchPoint,
                  onNavigateToPoint,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Widget _buildDragHandle() {
    return Container(
      width: 40,
      height: 4,
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  static Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Points List',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.darkRed,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  static Widget _buildPointsList(
    BuildContext context,
    ScrollController scrollController,
    List<Feature> points,
    Function(Feature) onPointTap,
    Function(Feature) onLaunchPoint,
    Function(Feature) onNavigateToPoint,
  ) {
    return Expanded(
      child: ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.all(20),
        itemCount: points.length,
        itemBuilder: (context, index) {
          final point = points[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _getMarkerColor(index),
                child: Text(
                  (index + 1).toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                point.id,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${point.lat.toStringAsFixed(6)}, ${point.lon.toStringAsFixed(6)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  if (point.town != null)
                    Text(
                      point.town!,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Navigation Button
                  IconButton(
                    icon: const Icon(Icons.navigation, size: 20),
                    onPressed: () {
                      Navigator.pop(context);
                      onNavigateToPoint(point);
                    },
                    tooltip: 'Navigate to Point',
                    color: Colors.blue[700],
                  ),
                  // Launch in Maps Button
                  IconButton(
                    icon: const Icon(Icons.map, size: 20),
                    onPressed: () => onLaunchPoint(point),
                    tooltip: 'Open in Maps',
                  ),
                  // Details Button
                  IconButton(
                    icon: const Icon(Icons.info, size: 20),
                    onPressed: () {
                      Navigator.pop(context);
                      onPointTap(point);
                    },
                    tooltip: 'Details',
                  ),
                ],
              ),
              onTap: () => onPointTap(point),
            ),
          );
        },
      ),
    );
  }

  static Color _getMarkerColor(int index) {
    final colors = [
      AppColors.darkRed,
      Colors.blue[700]!,
      Colors.green[700]!,
      Colors.orange[700]!,
      Colors.purple[700]!,
      Colors.teal[700]!,
      Colors.pink[700]!,
      Colors.indigo[700]!,
    ];
    return colors[index % colors.length];
  }
}