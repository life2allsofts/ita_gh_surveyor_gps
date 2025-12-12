import 'package:flutter/material.dart';
import 'dart:async';

class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key});

  @override
  _TermsScreenState createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  String _termsContent = 'Loading Terms of Service...';

  @override
  void initState() {
    super.initState();
    _loadTerms();
  }

  Future<void> _loadTerms() async {
    try {
      final content = await DefaultAssetBundle.of(context)
          .loadString('assets/policies/terms.txt');
      setState(() {
        _termsContent = content;
      });
    } catch (e) {
      setState(() {
        _termsContent = '''
TERMS OF SERVICE & END USER LICENSE AGREEMENT
FOR ITA-SURVEYOR-GPS
Last Updated: December 10, 2025

🌟 **PROFESSIONALLY VERIFIED NATIONWIDE ACCURACY** 🌟

Our app's accuracy has been professionally verified across multiple regions:

✅ **ACCRA (Greater Accra Region)**
• Control Point: SGGA EX/06/1 (EX SMD HQ 37)
• Location: Survey Department Headquarters, Cantonments
• Verification: Perfect match with professional coordinates

✅ **NANDOM (Upper West Region)**
• Control Point: SG N 16/60/2
• Location: Near 7th Day Adventist Church, Nandom  
• Verification: Perfect match with professional coordinates

✅ **PRESTEA (Western Region)**
• Control Point: SGW 3/03/306B1
• Location: Near Stadium Lane, Prestea
• Verification: Perfect match with professional coordinates

PROVEN: Professional-grade accuracy with differences measured in decimals of feet!

1. ACCEPTANCE OF TERMS
By downloading, installing, or using ITA-Surveyor-GPS ("the App"), you agree to be bound by these Terms of Service. If you do not agree to these terms, do not use the App.

2. APP DESCRIPTION
ITA-Surveyor-GPS is a Geospatial Suite comprising:
a) Ghana Grid Converter: Converts Ghana Grid coordinates to Geographic coordinates and vice versa
b) Control Points Finder: Provides access to surveying control points in Ghana

3. INTENDED USE
The App is ESPECIALLY designed for:
• GEOSPATIAL/GIS/SURVEYING STUDENTS - The primary beneficiaries
• Land surveyors and surveying professionals
• Geomatics/Geodetic engineering students and professionals
• Geography and Geology students
• Civil engineering students (specializing in surveying)
• University and polytechnic students across Ghana
• Real estate professionals and valuers
• Bankers processing mortgage applications
• Engineers planning equipment deployment
• Land owners and property developers
• Diaspora community members buying land in Ghana

SPECIAL NOTE FOR STUDENTS: 
This app was created remembering our own struggles as students trying to 
manually convert Ghana Grid coordinates. We designed it to make your 
academic journey easier and prepare you for professional practice.

4. UNIQUE VALUE PROPOSITION
While desktop software exists for Ghana Grid conversions, ITA-Surveyor-GPS is the 
FIRST mobile app that brings this capability to smartphones with professional 
accuracy. The app operates OFFLINE-FIRST, allowing surveyors and students to 
perform conversions in the field without internet connectivity. Conversions are 
so precise that differences in Northings and Eastings are measured in decimals 
of feet, matching desktop software accuracy.

KEY DIFFERENTIATORS:
• Mobile-first design for field use
• Offline functionality for remote areas
• Professional-grade accuracy (decimals of feet)
• Integrated control points database
• Instant conversions without office computers
• NATIONALLY VERIFIED accuracy across regions

5. ACCURACY VERIFICATION
Our app has undergone rigorous accuracy verification:

VERIFICATION METHODOLOGY:
1. Selected known control points across different regions
2. Used professional surveying coordinates as reference
3. Performed forward and reverse conversions
4. Verified results against established standards
5. Confirmed sub-centimeter accuracy nationwide

VERIFIED REGIONS:
• Greater Accra Region (Accra - Survey Department HQ)
• Upper West Region (Nandom - 7th Day Adventist area)  
• Western Region (Prestea - Stadium Lane area)
• All conversions verified with professional accuracy

6. LICENSE GRANT
We grant you a limited, non-exclusive, non-transferable, revocable license to:
• Use the App on compatible Android devices
• Perform coordinate conversions for personal or professional use
• Access control point data for surveying purposes
• Generate GeoJSON files for use in other applications

7. RESTRICTIONS
You may NOT:
• Reverse engineer, decompile, or disassemble the App
• Use the App for illegal surveying activities or land fraud
• Redistribute, sell, or license the App to third parties
• Remove or alter any copyright, trademark, or proprietary notices
• Use the App to create a competing product

8. INTELLECTUAL PROPERTY
All intellectual property rights in the App, including:
• Ghana Grid conversion algorithms
• Control points database
• User interface design
• Source code and documentation
Remain the exclusive property of Isaac Tetteh-Apotey.

9. EDUCATIONAL APPLICATION
This app has significant educational value for academic institutions:

ACADEMIC USE CASES:
• Assignment Verification: Students can verify their manual conversion results
• Teaching Aid: Lecturers can demonstrate conversion principles
• Exam Preparation: Students can practice with verified answers
• Research Tool: For academic projects involving spatial data
• Curriculum Enhancement: Integrating professional tools into coursework

ACADEMIC INTEGRATION:
We encourage educational institutions to:
• Include the app in surveying/geospatial curriculum
• Recommend it as a verification tool for assignments
• Use it for creating teaching materials
• Incorporate it into laboratory exercises
• Consider it for fieldwork preparation

10. REAL-WORLD VERIFICATION POWER
This app provides unprecedented verification capabilities:

FOR DIASPORA AND OVERSEAS BUYERS:
• Verify land location claims from anywhere in the world
• Confirm "prime location" marketing claims
• Check proximity to claimed landmarks
• Avoid paying premium prices for ordinary locations
• Peace of mind before sending money

FOR PROPERTY PROFESSIONALS:
• Quickly verify site plan accuracy
• Check multiple plots in minutes
• Identify potential survey errors
• Detect outdated coordinate references
• Prevent boundary disputes

REAL CASE STUDY (December 2024):
A user received two site plans. Using this app on their phone:
• Plan A: Coordinates matched claimed location ✅
• Plan B: Coordinates were 700 FEET from claimed location ❌
• Discovery: Either 2007 survey equipment limitations OR traced layout
• Value: Potentially saved from incorrect land purchase

KEY INSIGHT:
This verification was done ON A PHONE, instantly. Previously, this required:
1. Desktop computer with specialized software
2. Technical expertise
3. Hours of work
4. Office environment

Now: Any smartphone, anywhere, 30 seconds.

11. CONTROL POINTS REVOLUTION
Transforming how surveyors work in Ghana:

THE OLD WAY (Still happening today on WhatsApp):
1. Post in group: "Need coordinates for [Control Point ID]"
2. Wait hours/days for responses
3. Get incomplete or conflicting information
4. Travel to site without proper coordinates
5. Waste time searching or return unsuccessful

THE NEW WAY (With ITA-SURVEYOR-GPS):
1. Open app → Control Points tab
2. Enter Control Point ID (e.g., SGGA 1240 98 12)
3. INSTANT: Get exact coordinates
4. TAP: "View on Maps" for navigation
5. DONE: In 30 seconds, not days

12. CONTROL POINTS DATABASE TRANSPARENCY

CURRENT COVERAGE (December 2025):
The app currently includes approximately 300 control points with focus on:
• Accra Region - Comprehensive urban and peri-urban coverage (VERIFIED)
• Eastern Region - Major survey areas and towns
• Central Region - Including Kasoa and key locations
• Western Region - Specifically Prestea mining areas (VERIFIED)
• Upper West Region - Specifically Wa and Nandom districts (VERIFIED)

DATABASE GROWTH STRATEGY:
1. USER-DRIVEN EXPANSION: We add points based on user requests
2. REGIONAL PRIORITIZATION: Focus on areas with most user demand
3. REGULAR UPDATES: Monthly app updates with new points
4. COMMUNITY CONTRIBUTIONS: Verified professional contributions welcome

REQUESTING NEW POINTS:
Users can request additional control points by:
• Emailing tettehapotey@gmail.com
• Providing point ID and location details
• Including any available coordinate information
• Suggesting priority areas for expansion

13. DISCLAIMER OF WARRANTIES
THE APP IS PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND. WE DO NOT GUARANTEE:
• 100% accuracy in coordinate conversions
• Completeness of control point database
• Continuous availability of the App
• Compatibility with all devices or operating systems
• Error-free operation under all conditions

14. PROFESSIONAL USE DISCLAIMER
While the App is designed to assist professionals:
• It does not replace licensed surveying expertise
• Results should be verified with official sources
• Critical measurements require proper surveying equipment
• The App is a tool, not a certified surveying instrument

15. LIMITATION OF LIABILITY
TO THE MAXIMUM EXTENT PERMITTED BY LAW, WE ARE NOT LIABLE FOR:
• Surveying errors or inaccuracies resulting from App use
• Financial losses from incorrect coordinate data
• Professional consequences of decisions made using the App
• Data loss or corruption
• Indirect, incidental, or consequential damages

16. ADVERTISEMENTS
The free version contains advertisements:
• Ads support continued development and maintenance
• We use Google AdMob for ad delivery
• Ad content is determined by Google, not by us
• Ad-free versions may be available for purchase

17. DATA PRIVACY
We respect your privacy:
• All coordinate processing happens locally
• No personal data is collected
• No coordinate data is transmitted
• See our Privacy Policy for details

18. UPDATES AND MAINTENANCE
We may:
• Release updates with new features or bug fixes
• Update the control points database periodically
• Discontinue support for older app versions
• Modify or remove features as needed

19. TERMINATION
We may terminate your license if you:
• Violate these Terms of Service
• Use the App for illegal purposes
• Attempt to circumvent App protections
• Engage in activities that harm the App or its users

20. GOVERNING LAW
These Terms are governed by the laws of Ghana. Any disputes shall be resolved in Ghanaian courts.

21. CONTACT INFORMATION
For questions about these Terms:
Email: tettehapotey@gmail.com
Phone: +233-559846747
WhatsApp: +233-559846747

22. ENTIRE AGREEMENT
These Terms constitute the entire agreement between you and us regarding the App, superseding any prior agreements.

ACKNOWLEDGMENT
BY USING THE APP, YOU ACKNOWLEDGE THAT YOU HAVE READ THESE TERMS, UNDERSTAND THEM, AND AGREE TO BE BOUND BY THEM. YOU ALSO ACKNOWLEDGE THAT THE APP IS A TOOL FOR ASSISTANCE AND NOT A CERTIFIED SURVEYING INSTRUMENT.
''';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Terms of Service'),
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
                      _termsContent,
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
          'I Understand and Accept',
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
    );
  }
}