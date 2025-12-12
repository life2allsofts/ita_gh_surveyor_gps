// tutorial_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ita_gh_surveyor_gps/models/tutorial_step.dart';
import 'package:ita_gh_surveyor_gps/screens/main_navigation_screen.dart';
import 'package:ita_gh_surveyor_gps/utils/sample_downloader.dart';

class TutorialScreen extends StatefulWidget {
  final bool showOnFirstLaunch;
  
  const TutorialScreen({super.key, this.showOnFirstLaunch = false});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  int _currentStep = 0;
  late PageController _pageController;
  
  final List<TutorialStep> _tutorialSteps = [
    TutorialStep(
      title: 'Welcome to ITA-Surveyor-GPS',
      content: '''
This app helps you convert Ghana Grid coordinates to Geographic coordinates and vice versa.

🔬 **NATIONALLY VERIFIED ACCURACY**
• Accra (Survey Dept HQ) ✓
• Nandom (Upper West) ✓
• Prestea (Western Region) ✓

Let's learn how to use it!
''',
      image: Icons.gps_fixed,
    ),
    TutorialStep(
      title: 'Conversion Mode',
      content: 'Toggle between:\n\n• GRID TO GEO: Convert Ghana Grid to Lat/Long\n• GEO TO GRID: Convert Lat/Long to Ghana Grid\n\nMake sure you select the correct mode!',
      image: Icons.swap_horiz,
    ),
    TutorialStep(
      title: 'Manual Entry: Grid to Geo',
      content: '''
USE THIS VERIFIED DATA TO TEST:
ID: SGGA EX/06/1
Easting: 1,199,669.57 ft
Northing: 333,455.78 ft

EXPECTED RESULTS:
Latitude: 5.588219°N
Longitude: 0.175130°W

STEPS:
1. Tap "Enter Coordinates Manually"
2. Enter ID/Name
3. Enter Easting (ft) → Tap "Set Easting"
4. Enter Northing (ft) → Tap "Set Northing"
5. Tap "Add Coordinates"
6. Tap "Convert and View"
7. Tap "View on Map" to see location
''',
      image: Icons.edit_location,
      hasCopyButton: true,
      copyText: 'SGGA EX/06/1, 1199669.57, 333455.78',
      copyLabel: 'Copy Test Coordinates',
    ),
    TutorialStep(
      title: 'Manual Entry: Geo to Grid',
      content: '''
USE THIS VERIFIED DATA TO TEST:
ID: SGGA EX/06/1
Latitude: 5.588219°N
Longitude: 0.175130°W

EXPECTED RESULTS:
Easting: 1,199,669.57 ft
Northing: 333,455.78 ft

STEPS:
1. Toggle to "Geo to Grid" mode
2. Tap "Enter Coordinates Manually"
3. Select DD or DMS format
4. Enter ID/Name
5. Enter Latitude → Select Hemisphere (N/S)
6. Enter Longitude → Select Hemisphere (E/W)
7. Tap "Add Coordinates"
8. Tap "Convert and View"
''',
      image: Icons.edit_location_alt,
      hasCopyButton: true,
      copyText: 'SGGA EX/06/1, 5.588219, -0.175130',
      copyLabel: 'Copy Test Coordinates',
    ),
    TutorialStep(
      title: 'CSV Import: Grid to Geo',
      content: '''
CREATE CSV WITH THESE HEADINGS:
ID, Northing, Easting

VERIFIED TEST DATA:
ID,Northing,Easting
SGGA EX/06/1,333455.777,1199669.571
SG N 16/60/2,2241939.72,267125.04
SGW 3/03/306B1,278338.10,486341.21

STEPS:
1. Make sure toggle is "Grid to Geo"
2. Tap "Import CSV File"
3. Allow storage access
4. Select CSV file
5. View results
6. Tap "View on Map" for any point

💡 **TIP:** Sample CSV files are included in the app!
''',
      image: Icons.upload_file,
      hasCopyButton: true,
      hasDownloadButton: true,
      copyText: '''ID,Northing,Easting
SGGA EX/06/1,333455.777,1199669.571
SG N 16/60/2,2241939.72,267125.04
SGW 3/03/306B1,278338.10,486341.21''',
      copyLabel: 'Copy CSV Data',
      downloadType: 'grid_to_geo',
      downloadLabel: 'Download Sample CSV',
    ),
    TutorialStep(
      title: 'CSV Import: Geo to Grid',
      content: '''
CREATE CSV WITH THESE HEADINGS:
ID, Latitude, Longitude

VERIFIED TEST DATA:
ID,Latitude,Longitude
SGGA EX/06/1,5.588219,-0.175130
SG N 16/60/2,10.845183,-2.763999
SGW 3/03/306B1,5.435755,-2.137597

STEPS:
1. Make sure toggle is "Geo to Grid"
2. Tap "Import CSV File"
3. Allow storage access
4. Select CSV file
5. View converted grid coordinates

Note: Use negative values for West longitudes

💡 **TIP:** Sample CSV files are included in the app!
''',
      image: Icons.download,
      hasCopyButton: true,
      hasDownloadButton: true,
      copyText: '''ID,Latitude,Longitude
SGGA EX/06/1,5.588219,-0.175130
SG N 16/60/2,10.845183,-2.763999
SGW 3/03/306B1,5.435755,-2.137597''',
      copyLabel: 'Copy CSV Data',
      downloadType: 'geo_to_grid',
      downloadLabel: 'Download Sample CSV',
    ),
    TutorialStep(
      title: 'Control Points Finder',
      content: '''
FIND ANY CONTROL POINT IN SECONDS!

REAL EXAMPLES FROM WHATSAPP:
• "Need coordinates for SGGA 1240 98 12"
• "Directions to SG N 16/60/2 in Nandom"
• "Which point is closer to Kasoa?"

HOW TO USE:
1. Go to Control Points tab (bottom navigation)
2. Enter Pillar ID OR Town name
   • Auto-complete shows matches as you type
3. Tap on the control point you need
4. View all details in pop-up:
   • Coordinates (multiple formats)
   • Location description
   • Additional notes
5. Options:
   • "Navigate" - View on Google Maps
   • "Copy" - Copy coordinates to clipboard
   • "Close" - Exit pop-up

VERIFIED POINTS TO TEST:
• Search: "SGGA EX/06/1" (Accra - Survey Dept)
• Search: "Nandom" (Shows all Nandom points)
• Search: "Prestea" (Shows all Prestea points)

📊 DATABASE: 300+ verified points across Ghana
''',
      image: Icons.pin_drop,
      hasCopyButton: true,
      copyText: 'SGGA EX/06/1\nSG N 16/60/2\nSGW 3/03/306B1',
      copyLabel: 'Copy Test IDs',
    ),
    TutorialStep(
      title: 'Real-World Scenarios',
      content: '''
HOW THIS SOLVES REAL PROBLEMS:

SCENARIO 1: FIELD SURVEYOR
• Location: Remote site, no network
• Problem: Need control point coordinates
• Before: Return to office, search files
• With App: Search offline → Get coordinates → Continue work

SCENARIO 2: STUDENT ASSIGNMENT
• Task: Find coordinates for SG N 16/60/2
• Before: Search multiple textbooks, ask lecturer
• With App: Instant search → Verified coordinates → Submit

SCENARIO 3: DIASPORA LAND VERIFICATION
• Situation: Buying land from abroad
• Need: Verify site plan location
• Solution: Get grid coordinates → Convert → View on maps → Confirm

🎯 **KEY BENEFITS:**
✅ Nationally Verified Accuracy
✅ Offline-First Design
✅ Solves Real Surveying Problems
✅ Perfect for Students & Professionals
''',
      image: Icons.lightbulb,
    ),
    TutorialStep(
      title: 'Ready to Start!',
      content: '''
You're now ready to use ITA-Surveyor-GPS!

📁 **SAMPLE FILES INCLUDED:**
The app includes sample CSV files you can use for testing:
• grid_to_geo_sample.csv - Grid to Geographic conversion
• geo_to_grid_sample.csv - Geographic to Grid conversion

📞 **Need Help?**
Email: tettehapotey@gmail.com
Phone: +233-559846747
WhatsApp: +233-559846747

🌟 **REMEMBER:**
• Always verify critical measurements
• This is a tool, not a certified instrument
• Professional judgment is still required

Happy surveying! 🗺️
''',
      image: Icons.flag,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildTutorialPage(TutorialStep step) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            step.image,
            size: 80,
            color: Colors.blue[800],
          ),
          const SizedBox(height: 24),
          Text(
            step.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text(
                    step.content,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                  if (step.hasCopyButton || step.hasDownloadButton)
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Column(
                        children: [
                          if (step.hasCopyButton)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.copy, size: 18),
                                label: Text(step.copyLabel ?? 'Copy to Clipboard'),
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: step.copyText ?? ''),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Copied to clipboard!'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green[700],
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          if (step.hasDownloadButton)
                            // In your tutorial_screen.dart, update the download button:
ElevatedButton.icon(
  icon: const Icon(Icons.download, size: 18),
  label: Text(step.downloadLabel ?? 'Download Sample CSV'),
  onPressed: () async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Text('Opening file saver...'),
          ],
        ),
      ),
    );

    try {
      // This will use the system file picker which handles permissions
      if (step.downloadType == 'grid_to_geo') {
        await SampleDownloader.downloadGridToGeoSample(context);
      } else if (step.downloadType == 'geo_to_grid') {
        await SampleDownloader.downloadGeoToGridSample(context);
      }
      
      // Close loading dialog
      if (mounted) Navigator.of(context).pop();
      
    } catch (e) {
      // Close loading dialog if still showing
      if (mounted) Navigator.of(context).pop();
      
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please choose a different location to save the file.'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue[700],
    foregroundColor: Colors.white,
  ),
),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            TextButton(
              onPressed: () {
                _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: const Row(
                children: [
                  Icon(Icons.arrow_back),
                  SizedBox(width: 4),
                  Text('Previous'),
                ],
              ),
            )
          else
            const SizedBox(width: 100),
          
          Row(
            children: List.generate(
              _tutorialSteps.length,
              (index) => Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentStep == index 
                      ? Colors.blue[800] 
                      : Colors.grey[300],
                ),
              ),
            ),
          ),
          
          ElevatedButton(
            onPressed: () {
              if (_currentStep < _tutorialSteps.length - 1) {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              } else {
                if (widget.showOnFirstLaunch) {
                  // Navigate to home screen
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MainNavigationScreen(),
                    ),
                  );
                } else {
                  Navigator.pop(context);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[800],
              foregroundColor: Colors.white,
            ),
            child: Text(
              _currentStep == _tutorialSteps.length - 1
                  ? widget.showOnFirstLaunch ? 'Get Started!' : 'Finish'
                  : 'Next',
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.showOnFirstLaunch ? 'Welcome!' : 'How to Use'),
        backgroundColor: Colors.blue[800],
        actions: widget.showOnFirstLaunch
            ? []
            : [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[50]!, Colors.white],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _tutorialSteps.length,
                onPageChanged: (index) {
                  setState(() => _currentStep = index);
                },
                itemBuilder: (context, index) {
                  return _buildTutorialPage(_tutorialSteps[index]);
                },
              ),
            ),
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }
}