import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ita_gh_surveyor_gps/models/feature.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/controllers/navigation_controller.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/widgets/banner_ad_widget.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/widgets/navigation_status_card.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/widgets/target_point_card.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:ita_gh_surveyor_gps/screens/multi_point_map/navigation/services/ad_service.dart';

class NavigationToPointPage extends StatefulWidget {
  final Feature targetPoint;
  final List<Feature> allPoints;
  final String title;
  final bool useGridCoordinates;

  const NavigationToPointPage({
    super.key,
    required this.targetPoint,
    required this.allPoints,
    required this.title,
    required this.useGridCoordinates,
  });

  @override
  State<NavigationToPointPage> createState() => _NavigationToPointPageState();
}

class _NavigationToPointPageState extends State<NavigationToPointPage> {
  late NavigationController _navigationController;
  final NavigationAdService _adService = NavigationAdService();
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;

  @override
  void initState() {
    super.initState();
    _navigationController = NavigationController(
      targetPoint: widget.targetPoint,
      useGridCoordinates: widget.useGridCoordinates,
    );
    _initializeAds();
    _navigationController.initialize();
  }

  @override
  void dispose() {
    _navigationController.dispose();
    _adService.dispose();
    super.dispose();
  }

  void _initializeAds() async {
    _bannerAd = await _adService.loadBannerAd(
      onBannerLoaded: (loaded) => setState(() => _isBannerLoaded = loaded),
    );
    _adService.loadInterstitialAd();
  }

  void _handleNavigationToggle() {
    if (_adService.shouldShowInterstitial()) {
      _adService.showInterstitial();
    }
    _navigationController.toggleNavigation();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text(widget.title),
      backgroundColor: AppColors.darkRed,
      actions: [
        IconButton(
          icon: const Icon(Icons.compass_calibration),
          onPressed: _navigationController.calibrateCompass,
          color: Colors.blue,
        ),
        DropdownButton<String>(
          value: _navigationController.selectedUnit,
          onChanged: (value) => _navigationController.updateUnit(value!),
          items: _navigationController.units.map((unit) {
            return DropdownMenuItem<String>(
              value: unit,
              child: Text(unit, style: const TextStyle(color: Colors.white)),
            );
          }).toList(),
        ),
        IconButton(
          icon: Icon(_navigationController.isSimulationMode 
              ? Icons.gps_off 
              : Icons.gps_fixed),
          onPressed: _navigationController.toggleGpsMode,
          color: _navigationController.isSimulationMode ? Colors.orange : Colors.green,
        ),
        IconButton(
          icon: Icon(_navigationController.isNavigating 
              ? Icons.pause 
              : Icons.play_arrow),
          onPressed: _handleNavigationToggle,
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _navigationController.resetNavigation,
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Banner Ad
                BannerAdWidget(
                  bannerAd: _bannerAd,
                  isLoaded: _isBannerLoaded,
                ),
                
                // GPS Status
                _buildGpsStatusCard(),
                
                const SizedBox(height: 16),
                
                // Target Point
                TargetPointCard(
                  targetPoint: widget.targetPoint,
                  useGridCoordinates: widget.useGridCoordinates,
                ),
                
                const SizedBox(height: 16),
                
                // Navigation Status
                NavigationStatusCard(
                  isNavigating: _navigationController.isNavigating,
                  hasArrived: _navigationController.hasArrived,
                  navigationData: _navigationController.navigationData,
                  selectedUnit: _navigationController.selectedUnit,
                ),
                
                // Additional content can be added here...
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGpsStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  _navigationController.isSimulationMode 
                      ? Icons.gps_off 
                      : Icons.gps_fixed,
                  color: _navigationController.isSimulationMode 
                      ? Colors.orange 
                      : Colors.green,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('NAVIGATION MODE', style: TextStyle(fontSize: 12)),
                      Text(
                        _navigationController.isSimulationMode 
                            ? 'Simulation Mode' 
                            : 'GPS Active',
                        style: TextStyle(
                          color: _navigationController.isSimulationMode 
                              ? Colors.orange 
                              : Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _navigationController.toggleGpsMode,
                  child: Text(_navigationController.isSimulationMode 
                      ? 'Use GPS' 
                      : 'Use Sim'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    if (_navigationController.hasArrived) {
      return FloatingActionButton.extended(
        onPressed: () => _navigationController.completeNavigation(context),
        icon: const Icon(Icons.check),
        label: const Text('Complete'),
        backgroundColor: Colors.green,
      );
    }
    
    return FloatingActionButton.extended(
      onPressed: _handleNavigationToggle,
      icon: Icon(_navigationController.isNavigating 
          ? Icons.pause 
          : Icons.navigation),
      label: Text(_navigationController.isNavigating ? 'Pause' : 'Navigate'),
      backgroundColor: _navigationController.isNavigating ? Colors.orange : Colors.blue,
    );
  }
}