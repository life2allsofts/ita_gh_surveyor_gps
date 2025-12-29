# ITA-Gh-Surveyor GPS - Geospatial Suite

<div align="center">

<img src="assets/images/app_logo.png" width="200" height="200" alt="ITA-Gh-Surveyor GPS Logo">

**A Revolutionary 2-in-1 Geospatial Suite for Ghana's Land Sector**

*Bridging Geomatics Engineering and Software Engineering to Solve Real-World Problems*

[![Flutter](https://img.shields.io/badge/Flutter-3.19-blue.svg)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.3-blue.svg)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Config-orange.svg)](https://firebase.google.com)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

</div>

## 🎯 Overview

ITA-Gh-Surveyor GPS is a groundbreaking mobile application that combines two essential tools for Ghana's land administration sector:

### 1. 🇬🇭 Ghana Grid Converter
- **First-ever mobile solution** in Ghana for converting grid coordinates from site plans to geographic coordinates
- Enables instant visualization of plot locations on Google Maps
- Supports both manual entry and CSV file imports
- Converts between Ghana Grid coordinates and Geographic coordinates (WGS84)

### 2. 🎯 Control Points Locator
- Comprehensive database of survey control points across Ghana
- Search by pillar ID or town name
- Direct navigation integration with Google Maps
- Essential for field surveyors and GPS post-processing

## 🚀 Key Features

### For Ghana Grid Converter:
- 🔄 **Bidirectional Conversion**: Grid ↔ Geographic coordinates
- 📱 **Mobile-First**: First mobile solution of its kind in Ghana
- 📁 **CSV Import**: Bulk process multiple coordinates
- 🗺️ **Google Maps Integration**: Instant visualization of converted coordinates
- 📊 **Multiple Formats**: Display in decimal degrees and DMS (Degrees, Minutes, Seconds)

### For Control Points Locator:
- 🔍 **Smart Search**: Search by pillar ID or town name
- 🧭 **Navigation**: Get driving directions to control points
- 📍 **Location Preview**: Preview on Google Maps before visiting
- 💾 **Offline Access**: Local storage of control points data
- 📄 **Data Export**: Generate PDF reports for cadastral submissions

## 🏆 Target Users & Impact

### 🏦 Financial Institutions
- **Mortgage Verification**: Banks can instantly verify property locations
- **Fraud Prevention**: Prevent land documentation fraud by verifying actual plot locations
- **Risk Assessment**: Better assess property collateral values

### 👥 Land Professionals
- **Surveyors**: Field verification and control point access
- **Valuers**: Instant comparable analysis with precise locations
- **Lands Commission**: Potential revenue stream from control point data access

### 👨‍💼 Property Owners & Investors
- **Overseas Landowners**: Verify property locations remotely
- **Lost Plot Recovery**: Find lost plots using site plan coordinates
- **Due Diligence**: Verify property claims before purchase

## 💰 Business Model & Revenue Potential

### Control Points Monetization Strategy:
- **Subscription Model**: Licensed surveyors pay for access to premium control points data
- **Revenue Stream**: Creates sustainable income for Lands Commission
- **Quality Control**: Cadastral plans only approved with app-generated PDF submissions
- **Data Integrity**: Ensures use of official, verified control points

## 🛠️ Technical Architecture

``dart
// Core Technologies
Flutter 3.19+     - Cross-platform mobile framework
Dart 3.3+         - Programming language
Firebase          - Backend services
Google Maps API   - Location services
Google Mobile Ads - Monetization
Key Packages:
google_maps_flutter - Map visualization

file_picker - CSV file handling

url_launcher - External app integration

google_mobile_ads - Ad monetization

firebase_core - Firebase integration

📱 Installation & Setup
Prerequisites:
Flutter SDK 3.19.0 or higher

Dart 3.3 or higher

Android Studio / VS Code

Google Maps API key

Firebase project

Installation Steps:
Clone the repository

bash
git clone https://github.com/life2allsofts/ita-gh-surveyor-gps.git
cd ita-gh-surveyor-gps
Install dependencies

bash
flutter pub get
Configure environment

Add your Google Maps API key in android/app/src/main/AndroidManifest.xml

Configure Firebase in lib/firebase_options.dart

Run the application

bash
flutter run
🎨 Project Structure
text
ita-gh-surveyor-gps/
├── android/                  # Android platform-specific code
├── ios/                      # iOS platform-specific code
├── lib/                      # Main Dart source code
│   ├── models/
│   │   └── feature.dart      # Data models for features
│   ├── services/
│   │   └── geojson_parser.dart # GeoJSON parsing service
│   ├── utils/
│   │   ├── colors.dart       # App color scheme
│   │   ├── geojson_converter.dart # Coordinate conversion logic
│   │   └── ads_manager.dart  # Ad management utilities
│   ├── control_points_screen.dart # Control points interface
│   ├── firebase_options.dart # Firebase configuration
│   ├── geojson_viewer_page.dart # GeoJSON visualization
│   ├── main.dart             # App entry point
│   └── manual_entry_screen.dart # Manual coordinate input
├── assets/                   # Static assets
│   ├── icon/
│   │   ├── Icon.png
│   │   └── app_icon.png
│   ├── images/
│   │   └── app_logo.png
│   └── policies/
│       ├── control_points.geojson # Control points database
│       ├── csv_geojson_converter.py # Python conversion script
│       ├── eula.txt          # End User License Agreement
│       ├── faq.txt           # Frequently Asked Questions
│       ├── logo-1.png
│       └── logo.png
├── web/                      # Web platform-specific code
├── pubspec.yaml             # Dart dependencies
└── README.md               # This file
🔧 Configuration
Firebase Setup:
Create a new Firebase project

Add Android and iOS apps to your project

Download configuration files

Update lib/firebase_options.dart

Google Maps API:
Enable Maps SDK for Android and iOS

Generate API keys with proper restrictions

Add keys to platform-specific configuration files

AdMob Configuration:
Set up AdMob account and ad units

Configure ad unit IDs in lib/utils/ads_manager.dart

Update app-ads.txt with your publisher IDs

📈 Usage Examples
For Ghana Grid Converter:
Select conversion direction (Grid to Geo or Geo to Grid)

Choose input method: CSV import or manual entry

View results on interactive map

Export data for documentation

For Control Points Locator:
Search for control points by ID or town

Preview location on embedded map

Get directions via Google Maps

Use coordinates for GPS post-processing

🔗 Additional Resources
EULA: See assets/policies/eula.txt for End User License Agreement

FAQ: Check assets/policies/faq.txt for Frequently Asked Questions

Control Points Data: Raw data available in assets/policies/control_points.geojson

Python Converter: Standalone conversion script at assets/policies/csv_geojson_converter.py

🤝 Contributing
We welcome contributions from the community! Please read our contributing guidelines and code of conduct.

Development Workflow:
Fork the repository

Create a feature branch (git checkout -b feature/amazing-feature)

Commit your changes (git commit -m 'Add amazing feature')

Push to the branch (git push origin feature/amazing-feature)

Open a Pull Request

🔧 Development Notes
AI Collaboration
This project was developed through AI-assisted programming, demonstrating how domain experts can leverage AI to build sophisticated software solutions without traditional coding backgrounds.

Key Learning Points
Flutter framework for cross-platform development

Firebase integration for backend services

Google Maps API implementation

AdMob monetization setup

GeoJSON data handling

💼 Business Strategy
Phase 1: MVP Launch
Publish to Google Play Store

Gather user feedback from surveyors

Refine based on professional input

Phase 2: Monetization
Implement subscription model for control points

Partner with Lands Commission

Add premium features

Phase 3: Expansion
Web platform version

API for developers

Regional expansion in West Africa

📄 License
This project is licensed under the MIT License - see the LICENSE file for details.

👨‍💻 Developer
Isaac Tetteh-Apotey

📧 Email: tettehapotey@gmail.com

📱 Phone: +233-559846747

🌐 Portfolio: life2allsofts.github.io

💼 LinkedIn: [Isaac Tetteh-Apotey](https://www.linkedin.com/in/isaac-tetteh-apotey-67408b89/)

Professional Background:
Geomatics Engineer with 15+ years experience

Quantic MSSE Candidate (Expected 2026)

Ghana Institution of Surveyors (GhIS) Member

Full-Stack Developer specializing in geospatial solutions

🆘 Support
For support, email tettehapotey@gmail.com or create an issue in this repository.

🔮 Future Enhancements
Real-time GPS integration

Advanced spatial analysis tools

Cloud synchronization

Multi-language support

Offline map caching

Advanced reporting features

Integration with Lands Commission systems

<div align="center">
Built with ❤️ for Ghana's Land Sector
</div>

<div align="center">
Transforming Land Administration Through Technology
</div> 

**Next Version:** [v1.2.0 - Professional Area Calculation](./README-v1.1.0.md)