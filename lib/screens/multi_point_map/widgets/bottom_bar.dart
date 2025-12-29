import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import '../utils/distance_calculator.dart';

class BottomBar extends StatelessWidget {
  final List<Feature> points;
  final VoidCallback onShowList;
  final VoidCallback onShowArea;
  final VoidCallback onShowBearing;
  final VoidCallback onExportKML;

  const BottomBar({
    super.key,
    required this.points,
    required this.onShowList,
    required this.onShowArea,
    required this.onShowBearing,
    required this.onExportKML,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final isVerySmallScreen = screenWidth < 360;

    final totalDistance = points.length > 1
        ? DistanceCalculator.calculateTotalDistance(points)
        : 0.0;
    final canCalculateArea = points.length >= 3;
    final canCalculateBearing = points.length >= 2;
    final canExportKML = points.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopRow(
            totalDistance,
            canCalculateArea,
            canCalculateBearing,
            canExportKML,
            isSmallScreen,
            isVerySmallScreen,
          ),
          _buildAreaInfoSection(),
          _buildBearingInfoSection(canCalculateBearing),
          _buildKMLInfoSection(canExportKML, isSmallScreen),
          _buildStatsSection(totalDistance, isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildTopRow(
    double totalDistance,
    bool canCalculateArea,
    bool canCalculateBearing,
    bool canExportKML,
    bool isSmallScreen,
    bool isVerySmallScreen,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left side - Point count and perimeter
        Flexible(
          flex: isSmallScreen ? 2 : 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${points.length} point${points.length > 1 ? 's' : ''}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: isSmallScreen ? 16 : 18,
                ),
              ),
              if (points.length > 1)
                Text(
                  'Perimeter: ${totalDistance.toStringAsFixed(2)} km',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 11 : 13,
                    color: Colors.grey[600],
                  ),
                ),
            ],
          ),
        ),

        // Right side - Action buttons
        Flexible(
          flex: isSmallScreen ? 3 : 4,
          child: _buildActionButtons(
            canCalculateArea,
            canCalculateBearing,
            canExportKML,
            isSmallScreen,
            isVerySmallScreen,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    bool canCalculateArea,
    bool canCalculateBearing,
    bool canExportKML,
    bool isSmallScreen,
    bool isVerySmallScreen,
  ) {
    if (isVerySmallScreen) {
      // For very small screens, use a dropdown menu
      return Row(
        children: [
          Expanded(
            child: _buildIconButton(
              icon: Icons.map,
              tooltip: 'Export KML',
              onPressed: canExportKML ? onExportKML : null,
              color: canExportKML ? Colors.green[700] : Colors.grey[400],
              isSmallScreen: true,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildIconButton(
              icon: Icons.list,
              tooltip: 'List Points',
              onPressed: onShowList,
              color: Colors.grey[700],
              isSmallScreen: true,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildIconButton(
              icon: Icons.navigation,
              tooltip: 'Bearing & Distance',
              onPressed: canCalculateBearing ? onShowBearing : null,
              color: canCalculateBearing ? Colors.blue[700] : Colors.grey[400],
              isSmallScreen: true,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildIconButton(
              icon: Icons.square_foot,
              tooltip: 'Area Calculation',
              onPressed: canCalculateArea ? onShowArea : null,
              color: canCalculateArea ? AppColors.darkRed : Colors.grey[400],
              isSmallScreen: true,
            ),
          ),
        ],
      );
    } else if (isSmallScreen) {
      // For small screens, use smaller buttons with icons only
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildIconButton(
            icon: Icons.map,
            tooltip: 'Export KML',
            onPressed: canExportKML ? onExportKML : null,
            color: canExportKML ? Colors.green[700] : Colors.grey[400],
            isSmallScreen: true,
          ),
          const SizedBox(width: 4),
          _buildIconButton(
            icon: Icons.list,
            tooltip: 'List',
            onPressed: onShowList,
            color: Colors.grey[700],
            isSmallScreen: true,
          ),
          const SizedBox(width: 4),
          _buildIconButton(
            icon: Icons.navigation,
            tooltip: 'B&D',
            onPressed: canCalculateBearing ? onShowBearing : null,
            color: canCalculateBearing ? Colors.blue[700] : Colors.grey[400],
            isSmallScreen: true,
          ),
          const SizedBox(width: 4),
          _buildIconButton(
            icon: Icons.square_foot,
            tooltip: 'Area',
            onPressed: canCalculateArea ? onShowArea : null,
            color: canCalculateArea ? AppColors.darkRed : Colors.grey[400],
            isSmallScreen: true,
          ),
        ],
      );
    } else {
      // For normal screens, use full buttons with text
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildIconButton(
            icon: Icons.map,
            tooltip: 'Export KML for Google Earth',
            onPressed: canExportKML ? onExportKML : null,
            color: canExportKML ? Colors.green[700] : Colors.grey[400],
            isSmallScreen: false,
          ),
          const SizedBox(width: 8),
          _buildTextButton(
            icon: Icons.list,
            label: 'List',
            onPressed: onShowList,
            backgroundColor: Colors.grey[100],
          ),
          const SizedBox(width: 8),
          _buildTextButton(
            icon: Icons.navigation,
            label: 'B&D',
            onPressed: canCalculateBearing ? onShowBearing : null,
            backgroundColor: canCalculateBearing
                ? Colors.blue[700]!
                : Colors.grey[300]!,
            textColor: canCalculateBearing ? Colors.white : Colors.grey[600]!,
          ),
          const SizedBox(width: 8),
          _buildTextButton(
            icon: Icons.square_foot,
            label: 'Area',
            onPressed: canCalculateArea ? onShowArea : null,
            backgroundColor: canCalculateArea
                ? AppColors.darkRed
                : Colors.grey[300]!,
            textColor: canCalculateArea ? Colors.white : Colors.grey[600]!,
          ),
        ],
      );
    }
  }

  Widget _buildIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    required Color? color,
    required bool isSmallScreen,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: onPressed != null ? color?.withOpacity(0.1) : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: onPressed != null ? color ?? Colors.grey : Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: IconButton(
        icon: Icon(icon, size: isSmallScreen ? 18 : 20),
        color: onPressed != null ? color : Colors.grey[400],
        onPressed: onPressed,
        tooltip: tooltip,
        padding: const EdgeInsets.all(8),
        constraints: BoxConstraints(
          minWidth: isSmallScreen ? 36 : 40,
          minHeight: isSmallScreen ? 36 : 40,
        ),
      ),
    );
  }

  Widget _buildTextButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    required Color? backgroundColor,
    Color textColor = Colors.black87,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, style: TextStyle(fontSize: 14)),
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 40),
      ),
    );
  }

  Widget _buildAreaInfoSection() {
    if (points.length >= 3) {
      return const Column(
        children: [
          SizedBox(height: 8),
          // AreaDisplay would be shown here
        ],
      );
    } else if (points.length > 1) {
      return Column(
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.info, size: 16, color: Colors.blue),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Add ${3 - points.length} more point${points.length == 1 ? 's' : ''} for area',
                    style: const TextStyle(fontSize: 12, color: Colors.blue),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return const SizedBox();
  }

  Widget _buildBearingInfoSection(bool canCalculateBearing) {
    if (canCalculateBearing) {
      return Column(
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.navigation, size: 16, color: Colors.green),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${points.length} lines for bearing/distance',
                    style: const TextStyle(fontSize: 12, color: Colors.green),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (points.length == 1) {
      return Column(
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange[200]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.info, size: 16, color: Colors.orange),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Add 1 more point for bearing',
                    style: const TextStyle(fontSize: 12, color: Colors.orange),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return const SizedBox();
  }

  Widget _buildKMLInfoSection(bool canExportKML, bool isSmallScreen) {
    if (canExportKML) {
      return Column(
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.purple[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.purple[200]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.map, size: 16, color: Colors.purple),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isSmallScreen
                        ? 'Export to Google Earth'
                        : 'Export to Google Earth for visualization',
                    style: const TextStyle(fontSize: 12, color: Colors.purple),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  color: Colors.purple,
                  onPressed: onExportKML,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 24,
                    minHeight: 24,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return const SizedBox();
  }

  Widget _buildStatsSection(double totalDistance, bool isSmallScreen) {
    if (points.length <= 1) return const SizedBox();

    return Column(
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildStatCard(
                icon: Icons.arrow_right_alt,
                label: isSmallScreen ? 'Avg' : 'Avg Dist',
                value:
                    '${(totalDistance / (points.length - 1)).toStringAsFixed(isSmallScreen ? 1 : 2)} km',
              ),
              const SizedBox(width: 6),
              _buildStatCard(
                icon: Icons.place,
                label: 'Lat Range',
                value: '${DistanceCalculator.getLatRange(points)}°',
              ),
              const SizedBox(width: 6),
              _buildStatCard(
                icon: Icons.place,
                label: 'Lon Range',
                value: '${DistanceCalculator.getLonRange(points)}°',
              ),
              if (points.length >= 2) ...[
                const SizedBox(width: 6),
                _buildStatCard(
                  icon: Icons.navigation,
                  label: 'Lines',
                  value: '${points.length}',
                ),
              ],
              const SizedBox(width: 6),
              _buildStatCard(icon: Icons.map, label: 'KML', value: 'Yes'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.darkRed),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 9, color: Colors.grey[600]),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
