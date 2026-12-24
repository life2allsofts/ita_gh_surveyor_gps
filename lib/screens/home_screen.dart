// screens/home_screen.dart - UPDATED WITH COPY EMAIL DIALOG
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:file_picker/file_picker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart'; // Keep for other URLs
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

// Local imports
import 'package:ita_gh_surveyor_gps/geojson_viewer_page.dart';
import 'package:ita_gh_surveyor_gps/manual_entry_screen.dart';
import 'package:ita_gh_surveyor_gps/screens/faq_screen.dart';
import 'package:ita_gh_surveyor_gps/screens/privacy_policy_screen.dart';
import 'package:ita_gh_surveyor_gps/screens/terms_screen.dart';
import 'package:ita_gh_surveyor_gps/screens/tutorial_screen.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';
import 'package:ita_gh_surveyor_gps/utils/geojson_converter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _status = '';
  bool _isLoading = false;
  bool _isGridToGeo = true;
  
  // Track toggle interactions for smart ad frequency
  int _toggleCount = 0;
  DateTime? _lastToggleTime;
  
  // Ad-related variables
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  
  // Interstitial Ad variables
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;
  
  // Toggle ad variables
  InterstitialAd? _toggleInterstitialAd;
  bool _isToggleAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd(); // Load banner ad when screen initializes
    _loadInterstitialAd(); // Load main interstitial ad on startup
    _loadToggleInterstitialAd(); // Load dedicated ad for toggle
    _checkFirstLaunch();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    _toggleInterstitialAd?.dispose();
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PrivacyPolicyScreen(),
                      ),
                    );
                  },
                  child: const Text('Privacy Policy'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TermsScreen(),
                      ),
                    );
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
                // Show tutorial after accepting terms
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TutorialScreen(showOnFirstLaunch: true),
                  ),
                );
              },
              child: const Text('I Agree & Continue'),
            ),
          ],
        ),
      );
    }
  }

  // ==================== BANNER AD METHODS ====================
  
  void _loadBannerAd() {
    final adUnitId = Platform.isAndroid
        ? 'ca-app-pub-4334052584109954/3711544443' // Your existing banner ID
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
          print('Banner ad failed to load: $error');
          ad.dispose();
          Future.delayed(const Duration(seconds: 30), () {
            if (mounted) _loadBannerAd();
          });
        },
      ),
    )..load();
  }

  // ==================== MAIN INTERSTITIAL AD METHODS ====================
  
  void _loadInterstitialAd() {
    final adUnitId = Platform.isAndroid
        ? 'ca-app-pub-4334052584109954/2942455509' // YOUR NEW INTERSTITIAL AD UNIT ID
        : 'ca-app-pub-4334052584109954/2942455509'; // Use same for iOS or get specific iOS ID

    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(
        // Optional: Add keywords to get more relevant ads
        keywords: ['surveying', 'ghana', 'tools', 'conversion', 'education', 'engineering'],
      ),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;
          print('✅ Main interstitial ad loaded successfully');
          
          // Set up callbacks for when ad is shown/dismissed
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (InterstitialAd ad) {
              print('Main interstitial ad dismissed');
              ad.dispose();
              _loadInterstitialAd(); // Pre-load the next ad
            },
            onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
              print('Failed to show main interstitial: $error');
              ad.dispose();
              _loadInterstitialAd();
            },
            onAdShowedFullScreenContent: (InterstitialAd ad) {
              print('Main interstitial ad showed full screen content');
            },
            onAdImpression: (InterstitialAd ad) {
              print('Main interstitial ad impression recorded');
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          print('❌ Main interstitial failed to load: $error');
          // Retry after delay
          Future.delayed(const Duration(seconds: 60), () {
            if (mounted) _loadInterstitialAd();
          });
        },
      ),
    );
  }

  // ==================== TOGGLE INTERSTITIAL AD METHODS ====================
  
  void _loadToggleInterstitialAd() {
    final adUnitId = Platform.isAndroid
        ? 'ca-app-pub-4334052584109954/2942455509' // Same ad unit ID or different one
        : 'ca-app-pub-4334052584109954/2942455509';

    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(
        keywords: ['toggle', 'switch', 'conversion', 'mode', 'settings', 'surveying'],
      ),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _toggleInterstitialAd = ad;
          _isToggleAdLoaded = true;
          print('✅ Toggle interstitial ad loaded successfully');
          
          // Set up callbacks for when ad is shown/dismissed
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (InterstitialAd ad) {
              print('Toggle interstitial ad dismissed');
              ad.dispose();
              _loadToggleInterstitialAd(); // Pre-load the next ad
            },
            onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
              print('Failed to show toggle interstitial: $error');
              ad.dispose();
              _loadToggleInterstitialAd();
            },
            onAdShowedFullScreenContent: (InterstitialAd ad) {
              print('Toggle interstitial ad showed full screen content');
            },
            onAdImpression: (InterstitialAd ad) {
              print('Toggle interstitial ad impression recorded');
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          print('❌ Toggle interstitial failed to load: $error');
          // Retry after delay
          Future.delayed(const Duration(seconds: 45), () {
            if (mounted) _loadToggleInterstitialAd();
          });
        },
      ),
    );
  }

  void _showInterstitialAd() {
    if (_isInterstitialAdLoaded && _interstitialAd != null) {
      print('Showing main interstitial ad now.');
      _interstitialAd!.show();
    } else {
      print('Main interstitial ad not ready or not loaded');
    }
  }

  void _showToggleInterstitialAd() {
    if (_isToggleAdLoaded && _toggleInterstitialAd != null) {
      print('Showing toggle interstitial ad now.');
      _toggleInterstitialAd!.show();
    } else {
      print('Toggle interstitial ad not ready or not loaded');
    }
  }

  // ==================== TOGGLE HANDLING WITH AD STRATEGY ====================

  void _handleToggleChange(bool value) {
    // Update the toggle state
    setState(() {
      _isGridToGeo = value;
    });
    
    // Increment toggle count
    _toggleCount++;
    
    // Record current time
    final now = DateTime.now();
    
    // Smart ad showing strategy:
    // 1. Show ad on every 3rd toggle (but not too frequently)
    // 2. Minimum 30 seconds between toggle ads
    // 3. First toggle after app start gets an ad
    // 4. If user is toggling rapidly, show ad less frequently
    
    bool shouldShowAd = false;
    
    if (_lastToggleTime == null) {
      // First toggle since app start - show ad
      shouldShowAd = true;
      print('🎯 First toggle - showing ad');
    } else {
      final timeSinceLastAd = now.difference(_lastToggleTime!);
      
      if (_toggleCount % 3 == 0 && timeSinceLastAd.inSeconds > 30) {
        // Every 3rd toggle, but only if at least 30 seconds have passed
        shouldShowAd = true;
        print('🎯 3rd toggle (count: $_toggleCount) - showing ad');
      } else if (timeSinceLastAd.inSeconds > 120) {
        // If it's been more than 2 minutes since last toggle ad, show one
        shouldShowAd = true;
        print('🎯 2+ minutes since last toggle ad - showing ad');
      }
    }
    
    if (shouldShowAd) {
      _showToggleInterstitialAd();
      _toggleCount = 0; // Reset counter after showing ad
      _lastToggleTime = now;
    } else {
      print('Toggle count: $_toggleCount - No ad this time');
    }
    
    // Log toggle action
    print('🔄 Toggle changed to: ${value ? "Grid to Geo" : "Geo to Grid"}');
  }

  // ==================== APP FUNCTIONALITY METHODS ====================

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
        
        // Show interstitial ad AFTER successful import
        _showInterstitialAd();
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
      
      // Show interstitial ad AFTER returning from manual entry
      _showInterstitialAd();
    }
  }

  // ==================== CONTACT SUPPORT (UPDATED) ====================
  
  Future<void> _showContactSupportDialog() async {
    final email = 'tettehapotey@gmail.com';
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please email us at:'),
            const SizedBox(height: 10),
            SelectableText(
              email,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3498DB),
              ),
            ),
            const SizedBox(height: 10),
            const Text('You can copy this email to your clipboard.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _copyToClipboard(email);
              Navigator.pop(context);
              _showSnackBar('Email address copied to clipboard');
            },
            child: const Text('Copy Email'),
          ),
        ],
      ),
    );
  }

  Future<void> _copyToClipboard(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (e) {
      print('Copy to clipboard error: $e');
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ==================== UI WIDGETS ====================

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Toggle labels
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Grid to Geo',
                style: TextStyle(
                  color: _isGridToGeo ? AppColors.darkRed : Colors.grey,
                  fontWeight: _isGridToGeo ? FontWeight.bold : FontWeight.normal,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _isGridToGeo ? Colors.green[50] : Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isGridToGeo ? Colors.green[200]! : Colors.blue[200]!,
                  ),
                ),
                child: Text(
                  _isGridToGeo ? 'Active' : 'Inactive',
                  style: TextStyle(
                    fontSize: 10,
                    color: _isGridToGeo ? Colors.green[700] : Colors.blue[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // The actual toggle switch
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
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
                const SizedBox(width: 12),
                Switch(
                  value: _isGridToGeo,
                  onChanged: _handleToggleChange,
                  activeThumbColor: AppColors.darkRed,
                  inactiveThumbColor: AppColors.lightGold,
                  activeTrackColor: AppColors.darkRed.withOpacity(0.3),
                  inactiveTrackColor: AppColors.lightGold.withOpacity(0.3),
                  trackOutlineColor: MaterialStateProperty.resolveWith<Color?>(
                    (Set<MaterialState> states) {
                      if (states.contains(MaterialState.selected)) {
                        return AppColors.darkRed;
                      }
                      return AppColors.lightGold;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Geo to Grid',
                  style: TextStyle(
                    color: !_isGridToGeo ? AppColors.darkRed : Colors.grey,
                    fontWeight: !_isGridToGeo ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          
          // Description based on current mode
          Text(
            _isGridToGeo 
                ? 'Convert Ghana Grid coordinates to Latitude/Longitude'
                : 'Convert Latitude/Longitude to Ghana Grid coordinates',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactSocialIcon(FaIconData icon, String url) {
    return IconButton(
      icon: FaIcon(icon, size: 20),
      color: AppColors.darkRed,
      onPressed: () async {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      },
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
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(4),
          ),
          child: AdWidget(ad: _bannerAd!),
        );
      },
    );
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
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: AppColors.lightGold),
            onSelected: (value) {
              switch (value) {
                case 'tutorial':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TutorialScreen(),
                    ),
                  );
                  // Show ad after tutorial completion
                  Future.delayed(const Duration(milliseconds: 500), () {
                    _showInterstitialAd();
                  });
                  break;
                case 'faq':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FAQScreen(),
                    ),
                  );
                  break;
                case 'privacy':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PrivacyPolicyScreen(),
                    ),
                  );
                  break;
                case 'terms':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TermsScreen(),
                    ),
                  );
                  break;
                case 'contact':
                  _showContactSupportDialog(); // UPDATED: Show dialog instead of launching email
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'tutorial',
                child: ListTile(
                  leading: Icon(Icons.school, color: Colors.purple),
                  title: Text('How to Use Tutorial'),
                  subtitle: Text('Step-by-step guide'),
                ),
              ),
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
                  _buildAdBanner(), // Banner ad at the top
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
                  // Optional: Debug info for testing (remove in production)
                  if (kDebugMode) ...[
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Text(
                              'Ad Debug Info',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[700],
                              ),
                            ),
                            Text(
                              'Main Interstitial: ${_isInterstitialAdLoaded ? "✅ Loaded" : "❌ Not Loaded"}',
                              style: const TextStyle(fontSize: 10),
                            ),
                            Text(
                              'Toggle Interstitial: ${_isToggleAdLoaded ? "✅ Loaded" : "❌ Not Loaded"}',
                              style: const TextStyle(fontSize: 10),
                            ),
                            Text(
                              'Toggle Count: $_toggleCount',
                              style: const TextStyle(fontSize: 10),
                            ),
                            if (_lastToggleTime != null)
                              Text(
                                'Last Toggle Ad: ${_lastToggleTime!.toLocal().toString()}',
                                style: const TextStyle(fontSize: 10),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}