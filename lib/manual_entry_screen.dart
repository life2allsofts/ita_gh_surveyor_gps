import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:ita_gh_surveyor_gps/utils/geojson_converter.dart';
import 'package:ita_gh_surveyor_gps/geojson_viewer_page.dart';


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

  final _eastingController = TextEditingController();
  final _northingController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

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
        newCoordinate['easting'] = double.parse(_eastingController.text);
        newCoordinate['northing'] = double.parse(_northingController.text);
      } else {
        newCoordinate['latitude'] = double.parse(_latitudeController.text);
        newCoordinate['longitude'] = double.parse(_longitudeController.text);
      }

      setState(() {
        _coordinates.add(newCoordinate);
        _eastingController.clear();
        _northingController.clear();
        _latitudeController.clear();
        _longitudeController.clear();
      });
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
              TextFormField(
                controller: _eastingController,
                decoration: const InputDecoration(labelText: 'Easting (ft)'),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _northingController,
                decoration: const InputDecoration(labelText: 'Northing (ft)'),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
            ],
          )
        : Column(
            children: [
              TextFormField(
                controller: _latitudeController,
                decoration: const InputDecoration(labelText: 'Latitude'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _longitudeController,
                decoration: const InputDecoration(labelText: 'Longitude'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
            ],
          );
  }

  Widget _buildCoordinateList() {
    if (_coordinates.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('No coordinates added yet'),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _coordinates.length,
      itemBuilder: (context, index) {
        final coord = _coordinates[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            title: Text(widget.isGridToGeo
                ? 'Easting: ${coord['easting']?.toStringAsFixed(2)} ft, Northing: ${coord['northing']?.toStringAsFixed(2)} ft'
                : 'Lat: ${coord['latitude']?.toStringAsFixed(6)}, Lon: ${coord['longitude']?.toStringAsFixed(6)}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => setState(() => _coordinates.removeAt(index)),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isGridToGeo ? 'Manual Grid Entry' : 'Manual Geo Entry'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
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
              Expanded(child: _buildCoordinateList()),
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
            ],
          ),
        ),
      ),
    );
  }
}