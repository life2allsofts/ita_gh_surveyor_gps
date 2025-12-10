import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:file_picker/file_picker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:ita_gh_surveyor_gps/geojson_viewer_page.dart';
import 'package:ita_gh_surveyor_gps/manual_entry_screen.dart';
import 'package:ita_gh_surveyor_gps/control_points_screen.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:ita_gh_surveyor_gps/utils/geojson_converter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'dart:io';

// Import the new screens
import 'screens/faq_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/terms_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Google Mobile Ads
  await MobileAds.instance.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ITA-Gh-Surveyor GPS',
      debugShowCheckedModeBanner: false,
      theme: _buildAppTheme(),
      home: const MainNavigationScreen(),
    );
  }
}

ThemeData _buildAppTheme() {
  return ThemeData(
    primaryColor: AppColors.darkRed,
    colorScheme: ColorScheme.light(
      primary: AppColors.darkRed,
      secondary: AppColors.lightGold,
    ),
    scaffoldBackgroundColor: AppColors.scaffoldBackground,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.darkRed,
      foregroundColor: AppColors.lightGold,
      elevation: 4,
      centerTitle: true,
      titleTextStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(color: AppColors.textDark),
      bodyMedium: TextStyle(color: AppColors.textDark),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.darkRed),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkRed,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
  );
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ControlPointsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppColors.darkRed,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.gps_fixed),
            label: 'Converter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Control Points',
          ),
        ],
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _status = '';
  bool _isLoading = false;
  bool _isGridToGeo = true;

  // Ad-related variables
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd(); // Load ad when screen initializes
    _checkFirstLaunch();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  Future<void> _checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    bool firstLaunch = prefs.getBool('first_launch') ?? true;
    
    if (firstLaunch && mounted) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Welcome to ITA-Gh-Surveyor GPS!'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Please review our policies:'),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(context,
                      MaterialPageRoute(builder: (_) => PrivacyPolicyScreen()));
                  },
                  child: const Text('Privacy Policy'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(context,
                      MaterialPageRoute(builder: (_) => TermsScreen()));
                  },
                  child: const Text('Terms of Service'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                prefs.setBool('first_launch', false);
                Navigator.pop(context);
              },
              child: const Text('I Agree & Continue'),
            ),
          ],
        ),
      );
    }
  }

  void _loadBannerAd() {
    final adUnitId = Platform.isAndroid
        ? 'ca-app-pub-4334052584109954/3711544443'
        : 'ca-app-pub-4334052584109954/7691970296';

    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          ad.dispose();
          Future.delayed(const Duration(seconds: 30), () {
            if (mounted) _loadBannerAd();
          });
        },
      ),
    )..load();
  }

  Future<void> _handleFileImport() async {
    setState(() {
      _isLoading = true;
      _status = '';
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result == null || result.files.single.path == null) {
        setState(() => _isLoading = false);
        return;
      }

      final dir = await getApplicationDocumentsDirectory();
      final outputPath =
          '${dir.path}/converted_${DateTime.now().millisecondsSinceEpoch}.geojson';

      final csvFile = File(result.files.single.path!);
      final outputFile = await GhanaGridConverter.convertCoordinates(
        inputPath: csvFile.path,
        outputPath: outputPath,
        isGridToGeo: _isGridToGeo,
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GeoJsonViewerPage(
              geoJsonPath: outputFile,
              reverseConversion: !_isGridToGeo,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _status = '❌ Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleManualEntry() async {
    final dir = await getApplicationDocumentsDirectory();
    final outputPath =
        '${dir.path}/manual_${DateTime.now().millisecondsSinceEpoch}.geojson';

    if (mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ManualEntryScreen(
            outputPath: outputPath,
            isGridToGeo: _isGridToGeo,
          ),
        ),
      );
    }
  }

  Widget _buildLogo(double logoSize) {
    return Column(
      children: [
        Image.asset(
          'assets/images/app_logo.png',
          height: logoSize,
          width: logoSize,
          errorBuilder: (context, error, stackTrace) =>
              Icon(Icons.map, size: logoSize * 0.6, color: AppColors.darkRed),
        ),
        const SizedBox(height: 16),
        Text(
          'ITA-GH-Surveyor GPS',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: logoSize * 0.24,
            fontWeight: FontWeight.bold,
            color: AppColors.darkRed,
          ),
        ),
        const SizedBox(height: 8),
        Column(
          children: [
            Text(
              'Ghana Grid Converter &',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: logoSize * 0.14,
                color: AppColors.textDark.withOpacity(0.7),
              ),
            ),
            Text(
              'Control Points Locator',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: logoSize * 0.14,
                color: AppColors.textDark.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    required double width,
  }) {
    return SizedBox(
      width: width,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontSize: 14)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 2,
        ),
      ),
    );
  }

  Widget _buildConversionToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Grid to Geo',
            style: TextStyle(
              color: _isGridToGeo ? AppColors.darkRed : Colors.grey,
              fontWeight: _isGridToGeo ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Switch(
            value: _isGridToGeo,
            onChanged: (value) => setState(() => _isGridToGeo = value),
            activeThumbColor: AppColors.darkRed,
            inactiveThumbColor: AppColors.lightGold,
          ),
          Text(
            'Geo to Grid',
            style: TextStyle(
              color: !_isGridToGeo ? AppColors.darkRed : Colors.grey,
              fontWeight: !_isGridToGeo ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactSocialIcon(IconData icon, String url) {
    return IconButton(
      icon: FaIcon(icon, size: 20),
      color: AppColors.darkRed,
      onPressed: () => launchUrl(Uri.parse(url)),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
    );
  }

  Widget _buildAdBanner() {
    if (!_isAdLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final adWidth = _bannerAd!.size.width.toDouble();
        final adHeight = _bannerAd!.size.height.toDouble();
        final containerWidth = adWidth > maxWidth ? maxWidth : adWidth;

        return Container(
          width: containerWidth,
          height: adHeight,
          alignment: Alignment.center,
          child: AdWidget(ad: _bannerAd!),
        );
      },
    );
  }

  Future<void> _launchEmail(String email) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email,
    );
    
    if (await canLaunch(emailLaunchUri.toString())) {
      await launch(emailLaunchUri.toString());
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch email client')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double containerMaxWidth = screenWidth > 600 ? 600 : screenWidth * 0.9;
    double logoSize = screenWidth > 600 ? 140 : 100;
    double buttonWidth = screenWidth > 600 ? 250 : 180;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ITA-Gh-Surveyor GPS'),
        actions: [
          // Add menu button to app bar
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: AppColors.lightGold),
            onSelected: (value) {
              switch (value) {
                case 'faq':
                  Navigator.push(context, 
                    MaterialPageRoute(builder: (_) => FAQScreen()));
                  break;
                case 'privacy':
                  Navigator.push(context,
                    MaterialPageRoute(builder: (_) => PrivacyPolicyScreen()));
                  break;
                case 'terms':
                  Navigator.push(context,
                    MaterialPageRoute(builder: (_) => TermsScreen()));
                  break;
                case 'contact':
                  _launchEmail('tettehapotey@gmail.com');
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'faq',
                child: ListTile(
                  leading: Icon(Icons.help_outline, color: Colors.blue),
                  title: Text('FAQ'),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'privacy',
                child: ListTile(
                  leading: Icon(Icons.privacy_tip, color: Colors.green),
                  title: Text('Privacy Policy'),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'terms',
                child: ListTile(
                  leading: Icon(Icons.description, color: Colors.orange),
                  title: Text('Terms of Service'),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'contact',
                child: ListTile(
                  leading: Icon(Icons.mail, color: Colors.red),
                  title: Text('Contact Support'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: containerMaxWidth,
              minWidth: 0,
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildAdBanner(),
                  if (_isAdLoaded && _bannerAd != null) const SizedBox(height: 20),
                  _buildLogo(logoSize),
                  const SizedBox(height: 20),
                  _buildConversionToggle(),
                  const SizedBox(height: 20),
                  _buildActionButton(
                    icon: Icons.upload_file,
                    label: 'Import CSV File',
                    color: AppColors.darkRed,
                    onPressed: _handleFileImport,
                    width: buttonWidth,
                  ),
                  const SizedBox(height: 12),
                  _buildActionButton(
                    icon: Icons.add_location_alt,
                    label: 'Enter Coordinates Manually',
                    color: const Color(0xFFB87333),
                    onPressed: _handleManualEntry,
                    width: buttonWidth,
                  ),
                  if (_isLoading) ...[
                    const SizedBox(height: 20),
                    CircularProgressIndicator(color: AppColors.darkRed),
                  ],
                  if (_status.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.errorRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _status,
                        style: TextStyle(color: AppColors.errorRed),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    'Connect with us',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkRed,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      children: [
                        _buildCompactSocialIcon(
                          FontAwesomeIcons.facebook,
                          'https://web.facebook.com/itettehapotey/',
                        ),
                        const SizedBox(width: 8),
                        _buildCompactSocialIcon(
                          FontAwesomeIcons.x,
                          'https://x.com/life2allsofts?t=Lec2wMbHUklxk0rltqjybg&s=09',
                        ),
                        const SizedBox(width: 8),
                        _buildCompactSocialIcon(
                          FontAwesomeIcons.instagram,
                          'https://www.instagram.com/life2allsofts/',
                        ),
                        const SizedBox(width: 8),
                        _buildCompactSocialIcon(
                          FontAwesomeIcons.github,
                          'https://life2allsofts.github.io/',
                        ),
                        const SizedBox(width: 8),
                        _buildCompactSocialIcon(
                          FontAwesomeIcons.linkedin,
                          'https://www.linkedin.com/in/isaac-tetteh-apotey-67408b89',
                        ),
                        const SizedBox(width: 8),
                        _buildCompactSocialIcon(
                          FontAwesomeIcons.youtube,
                          'https://www.youtube.com/@life2allsofts',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}