import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:ita_gh_surveyor_gps/utils/geojson_converter.dart';
import 'package:ita_gh_surveyor_gps/geojson_viewer_page.dart';
import 'package:ita_gh_surveyor_gps/utils/coordinate_converter.dart';
import 'package:ita_gh_surveyor_gps/widgets/coordinate_input_field.dart';

class ManualEntryScreen extends StatefulWidget {
  final String outputPath;
  final bool isGridToGeo;

  const ManualEntryScreen({
    super.key,
    required this.outputPath,
    required this.isGridToGeo,
  });

  @override
  State<ManualEntryScreen> createState() => _ManualEntryScreenState();
}

class _ManualEntryScreenState extends State<ManualEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final List<Map<String, double>> _coordinates = [];
  bool _isLoading = false;

  // Keep existing controllers for backward compatibility
  final _eastingController = TextEditingController();
  final _northingController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  // New state variables for coordinate input
  double? _currentLatitude;
  double? _currentLongitude;
  double? _currentEasting;
  double? _currentNorthing;

  @override
  void dispose() {
    _idController.dispose();
    _eastingController.dispose();
    _northingController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  void _addCoordinate() {
    if (_formKey.currentState!.validate()) {
      final newCoordinate = <String, double>{};
      
      if (widget.isGridToGeo) {
        // Use new coordinate system if available, fallback to old
        if (_currentEasting != null && _currentNorthing != null) {
          newCoordinate['easting'] = _currentEasting!;
          newCoordinate['northing'] = _currentNorthing!;
        } else if (_eastingController.text.isNotEmpty && _northingController.text.isNotEmpty) {
          // Fallback to old text field system
          newCoordinate['easting'] = double.parse(_eastingController.text);
          newCoordinate['northing'] = double.parse(_northingController.text);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter coordinate values')),
          );
          return;
        }
      } else {
        // Geographic coordinates (latitude/longitude)
        if (_currentLatitude != null && _currentLongitude != null) {
          newCoordinate['latitude'] = _currentLatitude!;
          newCoordinate['longitude'] = _currentLongitude!;
        } else if (_latitudeController.text.isNotEmpty && _longitudeController.text.isNotEmpty) {
          // Fallback to old text field system
          newCoordinate['latitude'] = double.parse(_latitudeController.text);
          newCoordinate['longitude'] = double.parse(_longitudeController.text);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter coordinate values')),
          );
          return;
        }
      }

      setState(() {
        _coordinates.add(newCoordinate);
        // Clear all input methods
        _eastingController.clear();
        _northingController.clear();
        _latitudeController.clear();
        _longitudeController.clear();
        _currentLatitude = null;
        _currentLongitude = null;
        _currentEasting = null;
        _currentNorthing = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Coordinate added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _saveCoordinates() async {
    if (_idController.text.isEmpty || _coordinates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an ID and at least one coordinate')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await GhanaGridConverter.convertManualPoints(
        id: _idController.text,
        coordinates: _coordinates,
        outputPath: widget.outputPath,
        isGridToGeo: widget.isGridToGeo,
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GeoJsonViewerPage(geoJsonPath: widget.outputPath),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildInputFields() {
    return widget.isGridToGeo
        ? Column(
            children: [
              // NEW: Enhanced coordinate input for grid coordinates
              CoordinateInputField(
                onCoordinateEntered: (value) {
                  setState(() {
                    _currentEasting = value;
                  });
                },
                isLatitude: false,
                label: 'Easting (ft)',
                isGridCoordinate: true,
              ),
              const SizedBox(height: 10),
              CoordinateInputField(
                onCoordinateEntered: (value) {
                  setState(() {
                    _currentNorthing = value;
                  });
                },
                isLatitude: false,
                label: 'Northing (ft)',
                isGridCoordinate: true,
              ),
              const SizedBox(height: 10),
              // OLD: Keep original text fields for backward compatibility
              const Text(
                'Or use traditional input:',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              TextFormField(
                controller: _eastingController,
                decoration: const InputDecoration(labelText: 'Easting (ft) - Direct Input'),
                keyboardType: TextInputType.number,
                validator: (value) => null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _northingController,
                decoration: const InputDecoration(labelText: 'Northing (ft) - Direct Input'),
                keyboardType: TextInputType.number,
                validator: (value) => null,
              ),
            ],
          )
        : Column(
            children: [
              // NEW: Enhanced coordinate input for geographic coordinates
              CoordinateInputField(
                onCoordinateEntered: (value) {
                  setState(() {
                    _currentLatitude = value;
                  });
                },
                isLatitude: true,
                label: 'Latitude',
              ),
              const SizedBox(height: 10),
              CoordinateInputField(
                onCoordinateEntered: (value) {
                  setState(() {
                    _currentLongitude = value;
                  });
                },
                isLatitude: false,
                label: 'Longitude',
              ),
              const SizedBox(height: 10),
              // OLD: Keep original text fields for backward compatibility
              const Text(
                'Or use decimal degrees only:',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              TextFormField(
                controller: _latitudeController,
                decoration: const InputDecoration(labelText: 'Latitude - Decimal Degrees Only'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) => null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _longitudeController,
                decoration: const InputDecoration(labelText: 'Longitude - Decimal Degrees Only'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) => null,
              ),
            ],
          );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isGridToGeo ? 'Manual Grid Entry' : 'Manual Geo Entry'),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _idController,
                  decoration: const InputDecoration(labelText: 'ID/Name'),
                  validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 20),
                _buildInputFields(),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _addCoordinate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkRed,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('Add Coordinate', style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Added Coordinates:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                
                // Coordinate List
                if (_coordinates.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'No coordinates added yet',
                      style: TextStyle(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ..._coordinates.asMap().entries.map((entry) {
                    final index = entry.key;
                    final coord = entry.value;
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text(widget.isGridToGeo
                            ? 'Easting: ${coord['easting']?.toStringAsFixed(2)} ft, Northing: ${coord['northing']?.toStringAsFixed(2)} ft'
                            : 'Lat: ${coord['latitude']?.toStringAsFixed(6)}, Lon: ${coord['longitude']?.toStringAsFixed(6)}'),
                        subtitle: !widget.isGridToGeo 
                            ? Text('DMS: ${CoordinateConverter.decimalToDMS(coord['latitude']!, isLatitude: true)}\n'
                                    'DMS: ${CoordinateConverter.decimalToDMS(coord['longitude']!, isLatitude: false)}')
                            : null,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => setState(() => _coordinates.removeAt(index)),
                        ),
                      ),
                    );
                  }),
                
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveCoordinates,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkRed,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Convert and View', style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 20), // Extra padding at bottom
              ],
            ),
          ),
        ),
      ),
    );
  }
}