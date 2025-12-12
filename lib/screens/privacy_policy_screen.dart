import 'package:flutter/material.dart';
import 'dart:async';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  _PrivacyPolicyScreenState createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  String _privacyContent = 'Loading Privacy Policy...';

  @override
  void initState() {
    super.initState();
    _loadPrivacyPolicy();
  }

  Future<void> _loadPrivacyPolicy() async {
    try {
      final content = await DefaultAssetBundle.of(context)
          .loadString('assets/policies/privacy_policy.txt');
      setState(() {
        _privacyContent = content;
      });
    } catch (e) {
      setState(() {
        _privacyContent = '''
PRIVACY POLICY FOR ITA-SURVEYOR-GPS
Last Updated: December 10, 2025

1. INTRODUCTION
Welcome to ITA-Surveyor-GPS ("the App"). This Privacy Policy explains how we handle your information when you use our Geospatial Suite application. We are committed to protecting your privacy and ensuring the security of any information you provide while using our app.

2. INFORMATION WE DO NOT COLLECT
We want to be clear about what we DO NOT collect:
• We do NOT collect any personal identification information (name, email, phone number)
• We do NOT collect your exact GPS location data
• We do NOT collect any coordinate data you input or convert
• We do NOT collect any control point searches or results
• We do NOT collect any files you import or export
• We do NOT collect any browsing history or app usage patterns

3. LOCAL DATA PROCESSING
All data processing happens locally on your device:
• Coordinate conversions are performed entirely on your device
• Control point searches are performed on your device using the embedded database
• Imported CSV files are processed locally
• Generated GeoJSON files are stored locally on your device
• No geospatial data is transmitted to external servers

4. OFFLINE-FIRST ARCHITECTURE
Our app is designed as OFFLINE-FIRST, meaning:
• All core conversions happen locally on your device
• No internet required for Ghana Grid conversions
• Control points are stored in an embedded database
• Your surveying data never leaves your device
• Perfect for sensitive or confidential projects
• Works in remote locations with no network coverage

5. ACCURACY GUARANTEE
The app uses verified transformation algorithms that provide:
• Conversion accuracy to decimals of feet
• Consistency with professional desktop software
• Reliable results for fieldwork decisions
• Quality suitable for academic and professional use
• Nationally verified accuracy across multiple regions

6. ADVERTISEMENTS
The app displays advertisements through Google AdMob. Advertisements may:
• Be contextually relevant to surveying and mapping
• Support the free version of the app
• Use standard advertising identifiers (not personal information)
You can manage ad preferences through your device settings or Google's ad settings.

7. ANALYTICS (ANONYMOUS)
We use anonymous analytics to understand app performance:
• Crash reports to identify and fix bugs
• Basic usage statistics (app opens, screen views)
• Performance metrics
All analytics data is anonymized and cannot be traced back to individual users.

8. REQUIRED PERMISSIONS
The app requests the following permissions:
• File Storage Access: To import CSV files and export GeoJSON files
• Internet Access: For displaying Google Maps and advertisements
No other permissions are required for core functionality.

9. THIRD-PARTY SERVICES
The app integrates with:
• Google Maps: For displaying converted coordinates (requires internet)
• Google AdMob: For displaying advertisements
• Firebase: For anonymous crash reporting
Each service operates under its own privacy policy when handling data.

10. STUDENT USE & ACADEMIC DATA PRIVACY
We encourage educational use of the App:
• Students can use the App for academic projects
• Assignment coordinates remain private on your device
• No academic work is transmitted or stored externally
• Individual student performance data is never collected
• Professors can recommend the App for coursework

11. LAND VERIFICATION SECURITY
For property verification use:
• Your land coordinates remain 100% private
• No property data is transmitted or stored
• Searches are not logged or tracked
• Multiple property comparisons stay on device
• Sensitive land information is protected

12. DATABASE IMPROVEMENT FEEDBACK
To improve the control points database, users may:
• Report missing control points
• Suggest accuracy corrections
• Request regional expansions
• Provide additional point details

FEEDBACK HANDLING:
• Point requests are anonymized for analysis
• No personal information linked to requests
• Feedback used only for database improvement
• Contributors acknowledged anonymously if desired

13. DATA RETENTION AND DELETION
• All files you create are stored locally on your device
• You can delete files through your device's file manager
• No data is retained on our servers
• Clearing app data will remove all locally stored files

14. CHILDREN'S PRIVACY
The app is not directed to children under 13. We do not knowingly collect any information from children under 13.

15. DATA SECURITY
We implement appropriate technical measures to ensure:
• Local data storage is secure
• No sensitive information is transmitted
• The app operates without collecting personal data

16. TRANSPARENT GROWTH
We believe in transparent development:
• Current control points coverage clearly stated (300+ points in 5 regions)
• Growth plans publicly shared
• User feedback directly influences priorities
• Regular updates communicated to users

17. CHANGES TO THIS PRIVACY POLICY
We may update this Privacy Policy periodically. The "Last Updated" date at the top will reflect changes. Continued use of the app after changes constitutes acceptance of the updated policy.

18. YOUR CONSENT
By using the app, you consent to:
• Anonymous analytics collection
• Display of contextual advertisements
• Local processing of your data
• The terms outlined in this Privacy Policy

19. CONTACT INFORMATION
If you have questions about this Privacy Policy, contact us at:
Email: tettehapotey@gmail.com
Phone: +233-559846747
WhatsApp: +233-559846747

20. GOVERNING LAW
This Privacy Policy is governed by the laws of Ghana.

21. ACKNOWLEDGMENT
You acknowledge that you have read and understood this Privacy Policy and agree to its terms.
''';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Privacy Policy'),
        backgroundColor: Colors.blue[800],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[50]!, Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _privacyContent,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: Colors.grey[800],
                      ),
                    ),
                    SizedBox(height: 20),
                    _buildAcceptanceButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAcceptanceButton() {
    return Center(
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[800],
          padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        ),
        child: Text(
          'I Understand',
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
    );
  }
}