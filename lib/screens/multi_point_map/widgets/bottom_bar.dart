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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
          // Top row: Points count and perimeter
          _buildStatsRow(totalDistance, isSmallScreen),
          
          const SizedBox(height: 8),
          
          // Second row: Action buttons
          _buildActionButtonsRow(
            canCalculateArea,
            canCalculateBearing,
            canExportKML,
            isSmallScreen,
            isVerySmallScreen,
          ),
          
          // Info sections (area, bearing, KML)
          _buildAreaInfoSection(),
          _buildBearingInfoSection(canCalculateBearing),
          _buildKMLInfoSection(canExportKML, isSmallScreen),
          
          // Additional stats (only shown if there are points)
          if (points.length > 1) _buildAdditionalStatsSection(totalDistance, isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildStatsRow(double totalDistance, bool isSmallScreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Points count
        Text(
          '${points.length} Point${points.length > 1 ? 's' : ''}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isSmallScreen ? 14 : 16,
            color: AppColors.darkRed,
          ),
        ),
        
        // Perimeter
        if (points.length > 1)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Text(
              'Perimeter: ${totalDistance.toStringAsFixed(2)} km',
              style: TextStyle(
                fontSize: isSmallScreen ? 11 : 12,
                color: Colors.blue[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtonsRow(
    bool canCalculateArea,
    bool canCalculateBearing,
    bool canExportKML,
    bool isSmallScreen,
    bool isVerySmallScreen,
  ) {
    return SizedBox(
      height: isSmallScreen ? 44 : 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // KML Export Button
          _buildActionButton(
            icon: Icons.map,
            label: isSmallScreen ? 'KML' : 'Export KML',
            tooltip: 'Export KML for Google Earth',
            onPressed: canExportKML ? onExportKML : null,
            color: canExportKML ? Colors.green[700] : Colors.grey[400],
            isSmallScreen: isSmallScreen,
            isEnabled: canExportKML,
          ),
          
          // NAV Button (formerly List) - Navigation to points
          _buildActionButton(
            icon: Icons.navigation, // Changed from Icons.list
            label: 'Nav', // Changed from 'List'
            tooltip: 'Navigate to Points (List + Navigation)',
            onPressed: onShowList,
            color: Colors.blue[700], // Changed from grey[700] to blue
            isSmallScreen: isSmallScreen,
            isEnabled: true,
          ),
          
          // B&D Button (with new compass icon)
          _buildActionButton(
            icon: Icons.explore, // Changed from Icons.navigation
            label: isSmallScreen ? 'Bearing' : 'B&D',
            tooltip: 'Calculate Bearing & Distance',
            onPressed: canCalculateBearing ? onShowBearing : null,
            color: canCalculateBearing ? Colors.purple[700] : Colors.grey[400], // Changed to purple
            isSmallScreen: isSmallScreen,
            isEnabled: canCalculateBearing,
          ),
          
          // Area Button - Full width with distinct styling
          Expanded(
            child: _buildAreaButton(canCalculateArea, isSmallScreen),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required String tooltip,
    required VoidCallback? onPressed,
    required Color? color,
    required bool isSmallScreen,
    required bool isEnabled,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: isSmallScreen ? 16 : 18,
          color: isEnabled ? Colors.white : Colors.grey[600],
        ),
        label: Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 12 : 13,
            color: isEnabled ? Colors.white : Colors.grey[600],
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled ? color : Colors.grey[300],
          foregroundColor: isEnabled ? Colors.white : Colors.grey[600],
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 8 : 12,
            vertical: 6,
          ),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 2,
        ),
      ),
    );
  }

  Widget _buildAreaButton(bool canCalculateArea, bool isSmallScreen) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: canCalculateArea 
                ? AppColors.darkRed.withOpacity(0.3)
                : Colors.grey.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: canCalculateArea ? onShowArea : null,
        icon: Icon(
          Icons.square_foot,
          size: isSmallScreen ? 18 : 20,
          color: canCalculateArea ? Colors.white : Colors.grey[600],
        ),
        label: Text(
          'Area',
          style: TextStyle(
            fontSize: isSmallScreen ? 13 : 14,
            fontWeight: FontWeight.w600,
            color: canCalculateArea ? Colors.white : Colors.grey[600],
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: canCalculateArea ? AppColors.darkRed : Colors.grey[300],
          foregroundColor: canCalculateArea ? Colors.white : Colors.grey[600],
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 10 : 14,
            vertical: 8,
          ),
          minimumSize: const Size(double.infinity, 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildAreaInfoSection() {
    if (points.length >= 3) {
      return Column(
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.square_foot, size: 16, color: AppColors.darkRed),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Ready to calculate area for ${points.length} points',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.darkRed,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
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
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.blue,
                    ),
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
                Icon(Icons.explore, size: 16, color: Colors.purple[700]), // Changed icon
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${points.length} lines for bearing/distance',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.purple[700], // Changed color
                      fontWeight: FontWeight.w500,
                    ),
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
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.orange,
                    ),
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
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.purple,
                      fontWeight: FontWeight.w500,
                    ),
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

  Widget _buildAdditionalStatsSection(double totalDistance, bool isSmallScreen) {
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
                label: isSmallScreen ? 'Avg Dist' : 'Avg Distance',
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
              const SizedBox(width: 6),
              _buildStatCard(
                icon: Icons.navigation, // Navigation icon for lines
                label: 'Lines',
                value: '${points.length}',
              ),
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