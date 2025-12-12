import 'package:flutter/material.dart';
import 'dart:async';

class FAQScreen extends StatefulWidget {
  const FAQScreen({super.key});

  @override
  _FAQScreenState createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  String _faqContent = 'Loading FAQ...';

  @override
  void initState() {
    super.initState();
    _loadFAQ();
  }

  Future<void> _loadFAQ() async {
    try {
      final content = await DefaultAssetBundle.of(context)
          .loadString('assets/policies/faq.txt');
      setState(() {
        _faqContent = content;
      });
    } catch (e) {
      setState(() {
        _faqContent = '''
FREQUENTLY ASKED QUESTIONS - ITA-SURVEYOR-GPS
Last Updated: December 10, 2025

🔬 **NATIONALLY VERIFIED ACCURACY** 🔬
Our app's accuracy has been professionally verified across multiple regions:

✅ **ACCRA (Greater Accra Region)**
• Control Point: SGGA EX/06/1 (EX SMD HQ 37)
• Location: Survey Department Headquarters, Cantonments
• Grid: 1,199,669.57ft E, 333,455.78ft N
• Geographic: 5.588219°N, -0.175130°W
• Status: PERFECT MATCH! ✓

✅ **NANDOM (Upper West Region)**
• Control Point: SG N 16/60/2
• Location: Near 7th Day Adventist Church, Nandom
• Grid: 267,125.04ft E, 2,241,939.72ft N  
• Geographic: 10.845183°N, -2.763999°W
• Status: PERFECT MATCH! ✓

✅ **PRESTEA (Western Region)**
• Control Point: SGW 3/03/306B1
• Location: Near Stadium Lane, Prestea
• Grid: 486,341.21ft E, 278,338.10ft N
• Geographic: 5.435755°N, -2.137597°W
• Status: PERFECT MATCH! ✓

PROVEN: Professional-grade accuracy nationwide!

Q: What does this app do?
A: ITA-Surveyor-GPS is a Geospatial Suite comprising of the Ghana Grid converter which can convert grid coordinates to geographic coordinates and vice versa. It enables anyone to enter grid values from a cadastral plan and convert it to geographical coordinates and view it on Google Maps. This makes it possible for users to be able to locate their lost plot on Google Maps and navigate to the location.

Q: Who can use this app?
A: The app is ESPECIALLY designed for:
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
   • Diaspora community buying land in Ghana

Q: How is this different from desktop software?
A: THIS IS THE KEY DIFFERENCE:
   • Desktop software exists but requires computers
   • Our app brings Ghana Grid conversion TO YOUR MOBILE PHONE
   • Work in the field, on-site, during fieldwork
   • Instant conversions without returning to the office
   • Perfect accuracy: differences in Northings/Eastings are in decimals of feet
   • OFFLINE-FIRST: Works without internet in remote areas

Q: Does it work offline?
A: YES! This is an OFFLINE-FIRST app:
   • All coordinate conversions work 100% offline
   • Control points database is embedded offline
   • Only Google Maps viewing requires internet
   • Perfect for remote areas without network coverage
   • Field surveyors can work anywhere, anytime

Q: How accurate are the conversions?
A: EXTREMELY ACCURATE (PROVEN):
   • Conversions match professional desktop software
   • Differences in Northings/Eastings are in decimals of FEET
   • Uses official Ghana Grid transformation parameters
   • Precision suitable for professional surveying work
   • Verified against known control points nationwide

Q: Does the app work only in Accra?
A: NO! Verified nationwide accuracy:
   
   ✅ ACCRA (Greater Accra):
   • Control Point: SGGA EX/06/1
   • Location: Survey Department HQ, Cantonments
   • Accuracy: Perfect match!
   
   ✅ NANDOM (Upper West Region):
   • Control Point: SG N 16/60/2  
   • Location: Near 7th Day Adventist Church, Nandom
   • Accuracy: Perfect match!
   
   ✅ PRESTEA (Western Region):
   • Control Point: SGW 3/03/306B1
   • Location: Near Stadium Lane, Prestea
   • Accuracy: Perfect match!
   
   PROVEN: Works accurately across Ghana!

Q: Is this app useful for students?
A: ABSOLUTELY! This app is especially valuable for:
   • Geospatial/GIS/Surveying students
   • Geography and Geology students
   • Engineering students (Civil, Geomatic)
   • Students learning coordinate systems
   • Anyone studying mapping or cadastral plans
   
   When we were students, we struggled with manual coordinate conversions. 
   This app solves that problem instantly!

Q: Can students use this for academic assignments?
A: YES! This is one of the MOST VALUABLE uses:
   
   FOR STUDENTS:
   • Verify your manual coordinate conversion assignments
   • Check homework answers before submission
   • Understand the conversion process step-by-step
   • Practice with different coordinate sets
   • Prepare for exams and practical tests
   
   FOR LECTURERS/PROFESSORS:
   • Quickly verify student assignment submissions
   • Create teaching examples and exercises
   • Demonstrate conversion principles in class
   • Generate test questions with verified answers
   • Check the accuracy of textbook examples

Q: Can this help people buying land from abroad?
A: ABSOLUTELY! This is a MAJOR use case:
   
   SITUATION: You're overseas, someone is buying land for you in Ghana
   PROBLEM: They say "it's expensive because it's near [landmark]"
   SOLUTION: Get the site plan → Enter grid coordinates → View on Google Maps
   
   REAL-WORLD EXAMPLE:
   "Someone told me land was expensive because it's near the university.
   I entered the coordinates and found it was actually 2km away!
   This app saved me from overpaying by thousands!"

Q: Can I verify if a site plan is accurate?
A: YES! This is CRITICAL for land verification:
   
   HOW IT WORKS:
   1. Receive a site plan with Ghana Grid coordinates
   2. Enter coordinates into the app
   3. Tap "View on Google Maps"
   4. INSTANTLY see the actual location
   
   REAL CASE (Just happened!):
   • Received 2 site plans for plots
   • One showed correct location ✅
   • Other was 700 FEET AWAY! ⚠️
   • Why? 2007 survey equipment limitations OR fake site plan
   • App exposed potential fraud or error

Q: How does the Control Points Finder help surveyors?
A: REVOLUTIONIZING FIELD WORK! Real examples from WhatsApp groups:

   REAL SCENARIO 1:
   Surveyor asks: "Please can anyone help me with coordinates for SGGA 1240 98 12?"
   BEFORE: Wait hours/days for someone to respond, search paper records
   WITH APP: Enter ID → Get coordinates instantly → View on maps → Done in 30 seconds!

   REAL SCENARIO 2:
   Surveyor asks: "Directions to control point SG N 16/60/2 in Nandom?"
   BEFORE: Call colleagues, search old notes, get vague directions
   WITH APP: Search "Nandom" → See all points → Select point → View on Google Maps with navigation!

   REAL SCENARIO 3:
   Surveyor asks: "Which control point is closer to Kasoa?"
   BEFORE: Check multiple documents, guess based on town names
   WITH APP: Search "Kasoa" → See ALL Kasoa points → Compare distances → Select nearest!

Q: What control points are currently available?
A: CURRENT DATABASE (as of December 2025):
   • 300+ control points covering key regions
   • ACCRA REGION: Comprehensive coverage (VERIFIED)
   • EASTERN REGION: Major towns and survey areas
   • CENTRAL REGION: Including Kasoa and surrounding areas
   • WESTERN REGION: Specifically Prestea area (VERIFIED)
   • UPPER WEST REGION: Specifically Wa and Nandom areas (VERIFIED)
   
   GROWING DATABASE:
   We're actively expanding based on user feedback!
   Missing a control point? Email us at tettehapotey@gmail.com
   We'll prioritize adding points users request most.

Q: How do I convert grid coordinates to geographic coordinates?
A: 
   1. Go to the Converter screen
   2. Toggle to "Grid to Geo" mode
   3. Import a CSV file or enter coordinates manually
   4. The app will convert and display results
   5. You can view the converted points on Google Maps

Q: What file formats are supported?
A: The app supports CSV files for import and generates GeoJSON files for export.

Q: Can I save my converted data?
A: Yes, all conversions are saved as GeoJSON files that can be exported and used in other GIS applications.

Q: Is this app free?
A: The app is free to use with ads. An ad-free version may be available for purchase.

Q: How do I report bugs or suggest features?
A: Contact us via:
   • Email: tettehapotey@gmail.com
   • Phone: +233-559846747

CONTACT SUPPORT:
Email: tettehapotey@gmail.com
Phone: +233-559846747
''';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Frequently Asked Questions'),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      _faqContent,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                _buildContactSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Need more help?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Contact us at: tettehapotey@gmail.com',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 10),
            Text(
              'Phone: +233-559846747',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 10),
            Text(
              'WhatsApp: +233-559846747',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}