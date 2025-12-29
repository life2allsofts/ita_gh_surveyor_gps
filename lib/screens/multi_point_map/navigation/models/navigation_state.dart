import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class NavigationState {
  LatLng? currentLocation;
  Map<String, dynamic>? navigationData;
  bool isNavigating = false;
  bool hasArrived = false;
  bool gpsEnabled = false;
  bool isSimulationMode = true;
  Position? lastGpsPosition;
  double? gpsAccuracy;
  String selectedUnit = 'Meters';
  
  // ΔX and ΔY tracking
  double? deltaX;
  double? deltaY;
  
  // For simulation
  double simulationX = 0;
  double simulationY = 0;
  
  NavigationState();
  
  NavigationState copyWith({
    LatLng? currentLocation,
    Map<String, dynamic>? navigationData,
    bool? isNavigating,
    bool? hasArrived,
    bool? gpsEnabled,
    bool? isSimulationMode,
    Position? lastGpsPosition,
    double? gpsAccuracy,
    String? selectedUnit,
    double? deltaX,
    double? deltaY,
    double? simulationX,
    double? simulationY,
  }) {
    return NavigationState()
      ..currentLocation = currentLocation ?? this.currentLocation
      ..navigationData = navigationData ?? this.navigationData
      ..isNavigating = isNavigating ?? this.isNavigating
      ..hasArrived = hasArrived ?? this.hasArrived
      ..gpsEnabled = gpsEnabled ?? this.gpsEnabled
      ..isSimulationMode = isSimulationMode ?? this.isSimulationMode
      ..lastGpsPosition = lastGpsPosition ?? this.lastGpsPosition
      ..gpsAccuracy = gpsAccuracy ?? this.gpsAccuracy
      ..selectedUnit = selectedUnit ?? this.selectedUnit
      ..deltaX = deltaX ?? this.deltaX
      ..deltaY = deltaY ?? this.deltaY
      ..simulationX = simulationX ?? this.simulationX
      ..simulationY = simulationY ?? this.simulationY;
  }
}