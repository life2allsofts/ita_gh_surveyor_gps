// widgets/coordinate_input_field.dart
import 'package:flutter/material.dart';
import '../utils/coordinate_converter.dart';

class CoordinateInputField extends StatefulWidget {
  final Function(double) onCoordinateEntered;
  final bool isLatitude;
  final String label;
  final bool isGridCoordinate;

  const CoordinateInputField({
    Key? key,
    required this.onCoordinateEntered,
    required this.isLatitude,
    required this.label,
    this.isGridCoordinate = false,
  }) : super(key: key);

  @override
  _CoordinateInputFieldState createState() => _CoordinateInputFieldState();
}

class _CoordinateInputFieldState extends State<CoordinateInputField> {
  final TextEditingController _ddController = TextEditingController();
  final TextEditingController _degreesController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();
  final TextEditingController _secondsController = TextEditingController();
  
  CoordinateFormat _selectedFormat = CoordinateFormat.DMS;
  String _hemisphere = 'N';

  @override
  void initState() {
    super.initState();
    _hemisphere = widget.isLatitude ? 'N' : 'E';
  }

  void _processCoordinate() {
    try {
      double coordinateValue;
      
      if (_selectedFormat == CoordinateFormat.DMS && !widget.isGridCoordinate) {
        // Validate DMS inputs for geographic coordinates
        if (_degreesController.text.isEmpty || 
            _minutesController.text.isEmpty || 
            _secondsController.text.isEmpty) {
          _showError('Please fill all DMS fields');
          return;
        }

        int degrees = int.parse(_degreesController.text);
        int minutes = int.parse(_minutesController.text);
        double seconds = double.parse(_secondsController.text);

        // Validate DMS ranges
        if (minutes < 0 || minutes >= 60) {
          _showError('Minutes must be between 0 and 59');
          return;
        }
        if (seconds < 0 || seconds >= 60) {
          _showError('Seconds must be between 0 and 59.999');
          return;
        }

        coordinateValue = CoordinateConverter.dmsToDecimalDegrees(
          degrees,
          minutes,
          seconds,
          hemisphere: _hemisphere,
        );

        // Validate Ghana coordinate ranges
        if (widget.isLatitude && !CoordinateConverter.isValidGhanaLatitude(coordinateValue)) {
          _showError('Latitude outside Ghana range (4.0°N - 11.5°N)');
          return;
        }
        if (!widget.isLatitude && !CoordinateConverter.isValidGhanaLongitude(coordinateValue)) {
          _showError('Longitude outside Ghana range (3.5°W - 1.5°E)');
          return;
        }

      } else {
        // Decimal Degrees or Grid coordinates
        if (_ddController.text.isEmpty) {
          _showError('Please enter ${widget.label} value');
          return;
        }
        
        if (widget.isGridCoordinate) {
          coordinateValue = double.parse(_ddController.text);
        } else {
          coordinateValue = CoordinateConverter.parseCoordinateInput(_ddController.text);
          
          // Validate Ghana coordinate ranges for geographic coordinates
          if (widget.isLatitude && !CoordinateConverter.isValidGhanaLatitude(coordinateValue)) {
            _showError('Latitude outside Ghana range (4.0°N - 11.5°N)');
            return;
          }
          if (!widget.isLatitude && !CoordinateConverter.isValidGhanaLongitude(coordinateValue)) {
            _showError('Longitude outside Ghana range (3.5°W - 1.5°E)');
            return;
          }
        }
      }

      // Pass to parent
      widget.onCoordinateEntered(coordinateValue);
      
      // Show success feedback
      _showSuccess('${widget.label} set: ${coordinateValue.toStringAsFixed(6)}');

    } on FormatException catch (e) {
      _showError('Invalid format: ${e.message}');
    } catch (e) {
      _showError('Error: ${e.toString()}');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      )
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.label,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            
            // Format Toggle (only show for geographic coordinates)
            if (!widget.isGridCoordinate) ...[
              Row(
                children: [
                  Text('Format:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                  SizedBox(width: 12),
                  Row(
                    children: [
                      Radio(
                        value: CoordinateFormat.DecimalDegrees,
                        groupValue: _selectedFormat,
                        onChanged: (value) {
                          setState(() {
                            _selectedFormat = value!;
                          });
                        },
                      ),
                      Text('DD', style: TextStyle(fontSize: 12)),
                      SizedBox(width: 12),
                      Radio(
                        value: CoordinateFormat.DMS,
                        groupValue: _selectedFormat,
                        onChanged: (value) {
                          setState(() {
                            _selectedFormat = value!;
                          });
                        },
                      ),
                      Text('DMS', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 8),
            ],
            
            // Conditional Input Fields
            if (_selectedFormat == CoordinateFormat.DMS && !widget.isGridCoordinate)
              _buildDMSInput()
            else
              _buildDDInput(),
            
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: _processCoordinate,
              child: Text('Set ${widget.label}'),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 40),
                backgroundColor: Colors.blue[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDMSInput() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _degreesController,
                decoration: InputDecoration(
                  labelText: 'Degrees',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 12),
              ),
            ),
            SizedBox(width: 6),
            Expanded(
              child: TextField(
                controller: _minutesController,
                decoration: InputDecoration(
                  labelText: 'Minutes',
                  border: OutlineInputBorder(),
                  isDense: true,
                  hintText: '0-59',
                ),
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 12),
              ),
            ),
            SizedBox(width: 6),
            Expanded(
              child: TextField(
                controller: _secondsController,
                decoration: InputDecoration(
                  labelText: 'Seconds',
                  border: OutlineInputBorder(),
                  isDense: true,
                  hintText: '0-59.999',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        // Hemisphere selector
        Row(
          children: [
            Text('Hemisphere:', style: TextStyle(fontSize: 12)),
            SizedBox(width: 12),
            DropdownButton<String>(
              value: _hemisphere,
              items: (widget.isLatitude ? ['N', 'S'] : ['E', 'W'])
                  .map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value, style: TextStyle(fontSize: 12)),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() {
                  _hemisphere = value!;
                });
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDDInput() {
    return TextField(
      controller: _ddController,
      decoration: InputDecoration(
        labelText: widget.isGridCoordinate ? 'Value' : 'Decimal Degrees',
        border: OutlineInputBorder(),
        hintText: widget.isGridCoordinate ? 'e.g., 12345.67' : 
                 widget.isLatitude ? 'e.g., 5.758472' : 'e.g., -0.198234',
        isDense: true,
      ),
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      style: TextStyle(fontSize: 12),
    );
  }
}

enum CoordinateFormat { DecimalDegrees, DMS }