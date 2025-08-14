import pyproj
import csv
import json
import os
from typing import Dict, List, Union

def validate_coordinate(value: float, min_val: float, max_val: float, name: str) -> float:
    """Validate coordinate values are within expected ranges."""
    if not (min_val <= value <= max_val):
        raise ValueError(f"Invalid {name} value: {value}. Expected between {min_val} and {max_val}")
    return value

def grid_to_latlon(easting_ft: float, northing_ft: float) -> Dict[str, float]:
    """Convert Ghana Grid (feet) to WGS84 Lat/Lon using custom projection."""
    try:
        # Validate input coordinates (approximate Ghana bounds)
        easting_ft = validate_coordinate(easting_ft, 0, 2000000, "easting")
        northing_ft = validate_coordinate(northing_ft, 0, 3000000, "northing")
        
        # Define custom projection
        ghana_proj = (
            '+proj=tmerc +lat_0=4.669382 +lon_0=-1 +k=0.99975 +x_0=274286.8 +y_0=0 +ellps=clrk80 +units=m +no_defs'
        )
        
        # Create transformer with custom projection
        transformer = pyproj.Transformer.from_proj(
            ghana_proj,
            "EPSG:4326",   # WGS84
            always_xy=True
        )
        
        # Convert feet to meters
        easting_m = easting_ft * 0.3048
        northing_m = northing_ft * 0.3048
        
        # Perform transformation
        lon, lat = transformer.transform(easting_m, northing_m)
        
        # Validate output coordinates (Ghana approximate bounds)
        validate_coordinate(lat, 4.5, 11.5, "latitude")
        validate_coordinate(lon, -3.5, 1.5, "longitude")
        
        return {"lat": lat, "lon": lon}
    
    except Exception as e:
        raise ValueError(f"Grid to Lat/Lon conversion failed: {str(e)}")

def ghana_grid_feet_to_geojson(input_csv: str, output_geojson: str) -> Dict[str, Union[str, int]]:
    """Convert CSV of Ghana Grid coordinates to GeoJSON using custom projection."""
    features: List[Dict] = []
    processed = 0
    errors = 0
    
    # Print paths for debugging
    print(f"📂 Input CSV path: {os.path.abspath(input_csv)}")
    print(f"💾 Output GeoJSON will be saved to: {os.path.abspath(output_geojson)}")
    
    try:
        with open(input_csv, mode='r', encoding='utf-8-sig') as csv_file:
            dialect = csv.Sniffer().sniff(csv_file.read(1024))
            csv_file.seek(0)
            
            reader = csv.DictReader(csv_file, dialect=dialect)
            
            required = {'easting', 'northing'}
            if not required.issubset(reader.fieldnames):
                missing = required - set(reader.fieldnames)
                raise ValueError(f"Missing required columns: {missing}")
            
            for row in reader:
                try:
                    easting = float(row['easting'].strip())
                    northing = float(row['northing'].strip())
                    
                    result = grid_to_latlon(easting, northing)
                    
                    feature = {
                        "type": "Feature",
                        "geometry": {
                            "type": "Point",
                            "coordinates": [result['lon'], result['lat']]
                        },
                        "properties": {
                            **{k: v for k, v in row.items() if k not in ['easting', 'northing']},
                            "original_easting_ft": easting,
                            "original_northing_ft": northing
                        }
                    }
                    features.append(feature)
                    processed += 1
                    
                except Exception as e:
                    errors += 1
                    print(f"⚠️ Error processing row {reader.line_num}: {str(e)}")
                    continue
    
    except Exception as e:
        return {
            "status": "error",
            "message": f"CSV processing failed: {str(e)}",
            "processed": processed,
            "errors": errors
        }
    
    geojson = {
        "type": "FeatureCollection",
        "features": features
    }
    
    try:
        os.makedirs(os.path.dirname(output_geojson), exist_ok=True)
        with open(output_geojson, 'w', encoding='utf-8') as f:
            json.dump(geojson, f, indent=2)
        
        print(f"✅ Successfully created GeoJSON at: {os.path.abspath(output_geojson)}")
        return {
            "status": "success",
            "path": output_geojson,
            "processed": processed,
            "errors": errors
        }
    
    except Exception as e:
        return {
            "status": "error",
            "message": f"GeoJSON write failed: {str(e)}",
            "processed": processed,
            "errors": errors
        }

# Example usage:
if __name__ == "__main__":
    # Get the directory where this script is located
    script_dir = os.path.dirname(os.path.abspath(__file__))
    
    # Define paths relative to script location
    input_path = os.path.join(script_dir, "pillars.csv")
    output_path = os.path.join(script_dir, "pillars_converted.geojson")
    
    result = ghana_grid_feet_to_geojson(input_path, output_path)
    print("\nConversion Result:")
    print(json.dumps(result, indent=2))
