class VerifiedPoints {
  static const Map<String, Map<String, dynamic>> gridPoints = {
    'SGGA EX/06/1': {
      'id': 'SGGA EX/06/1',
      'name': 'Survey Department HQ, Cantonments',
      'northing': 333455.777,
      'easting': 1199669.571,
      'latitude': 5.588219,
      'longitude': -0.175130,
      'region': 'Greater Accra',
      'verified': true,
    },
    'SG N 16/60/2': {
      'id': 'SG N 16/60/2',
      'name': 'Near 7th Day Adventist Church, Nandom',
      'northing': 2241939.72,
      'easting': 267125.04,
      'latitude': 10.845183,
      'longitude': -2.763999,
      'region': 'Upper West',
      'verified': true,
    },
    'SGW 3/03/306B1': {
      'id': 'SGW 3/03/306B1',
      'name': 'Near Stadium Lane, Prestea',
      'northing': 278338.10,
      'easting': 486341.21,
      'latitude': 5.435755,
      'longitude': -2.137597,
      'region': 'Western',
      'verified': true,
    },
  };

  static const String gridToGeoCsv = '''
ID,Northing,Easting
SGGA EX/06/1,333455.777,1199669.571
SG N 16/60/2,2241939.72,267125.04
SGW 3/03/306B1,278338.10,486341.21
''';

  static const String geoToGridCsv = '''
ID,Latitude,Longitude
SGGA EX/06/1,5.588219,-0.175130
SG N 16/60/2,10.845183,-2.763999
SGW 3/03/306B1,5.435755,-2.137597
''';
}