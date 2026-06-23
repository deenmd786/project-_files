import 'dart:async';
import 'package:flutter/material.dart';
import 'package:nism_exam_prep/manager/ad_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ✅ Banner Ad Import Maintained
import 'package:google_mobile_ads/google_mobile_ads.dart';

// Models & Services
import '../models/series_model.dart';
import '../services/api_service.dart';

// Screens
import 'wallet_screen.dart';
import 'exam_details_screen.dart';
import 'workbook_screen.dart';
import 'profile_screen.dart';


// Widgets
import '../widgets/home_hero_banner.dart';
import '../widgets/wallet_dashboard_pill.dart';
import '../widgets/language_selector.dart';
import '../widgets/profile_avatar_button.dart';
import '../widgets/home_skeleton.dart';
import '../widgets/study_material_grid.dart';
import '../widgets/wallet_error_banner.dart';
import '../widgets/language_dialog.dart';

class HomeScreen extends StatefulWidget {
  final SeriesModel series;
  final Map<String, dynamic>? userData;

  const HomeScreen({Key? key, required this.series, this.userData}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isInitialLoading = true;
  bool _loadingWallet = false;
  String? _errorMessage;

  String _userName = "Student";
  String _userPhotoUrl = "";
  String? _userEmail;
  String? _selectedLanguage;
  Map<String, dynamic> _walletData = {};

  // ✅ Ad Variables Maintained for Banner
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;

  String _translate(String key) {
    final lang = _selectedLanguage ?? 'en';
    final localizedStrings = {
      'en': {'welcome': 'Welcome', 'practice_quiz': 'Practice Quiz', 'study_notes': 'Study Notes', 'test_series': 'Test Series', 'workbook': 'Workbook'},
      'hi': {'welcome': 'स्वागत है', 'practice_quiz': 'प्रैक्टिस क्विज़', 'study_notes': 'स्टडी नोट्स', 'test_series': 'Test Series', 'workbook': 'Workbook'}
    };
    return localizedStrings[lang]?[key] ?? key;
  }

  @override
  void initState() {
    super.initState();
    _initializeData();
    
    // ✅ Keep loading the banner ad
    _loadBannerAd();
    
    // ❌ REMOVED: App Open Ad logic from here
  }

  // ✅ Method to load the Banner Ad
  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: AdManager.bannerAdUnitId,
      size: AdSize.largeBanner, 
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          setState(() {
            _isBannerAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          print('Banner ad failed to load: $error');
          ad.dispose(); 
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    // ✅ Clean up ad memory when screen is destroyed
    _bannerAd?.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    setState(() => _isInitialLoading = true);
    await Future.wait([_loadUserProfile(), _loadWalletData(isBackground: false)]);
    if (mounted) setState(() => _isInitialLoading = false);
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('app_language') == null) await prefs.setString('app_language', 'en');

    if (mounted) {
      setState(() {
        _userName = prefs.getString('user_name') ?? "Student";
        _userPhotoUrl = prefs.getString('user_photo') ?? "";
        _userEmail = prefs.getString('user_email');
        _selectedLanguage = prefs.getString('app_language') ?? 'en';
      });
    }
  }

  Future<void> _setLanguage(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', langCode);
    setState(() => _selectedLanguage = langCode);
    Navigator.pop(context); 
  }

  Future<void> _loadWalletData({bool isBackground = true}) async {
    if (!mounted) return;
    if (isBackground) setState(() { _loadingWallet = true; _errorMessage = null; });

    try {
      final data = await ApiService.getWalletData();
      if (mounted) setState(() { _walletData = data; _loadingWallet = false; });
    } catch (e) {
      if (mounted) setState(() { _loadingWallet = false; _errorMessage = "Failed to load wallet. Tap to retry."; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), 
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: ProfileAvatarButton(
          isLoading: _isInitialLoading,
          userEmail: _userEmail,
          photoUrl: _userPhotoUrl,
          onProfileUpdated: _loadUserProfile,
        ),
        title: GestureDetector(
  // ✅ This makes the whole area clickable, even the spaces between the text
  behavior: HitTestBehavior.opaque, 
  onTap: () {
    print("Opening User Profile"); 
    
    // 👇 THIS IS THE LINE THAT ACTUALLY CHANGES THE SCREEN 👇
    Navigator.push(
      context, 
      MaterialPageRoute(builder: (context) => const ProfileScreen()), 
    );
    // ⚠️ Note: Make sure to change `ProfileScreen()` to whatever the actual name 
    // of your profile screen class is (and import it at the top of your file)!
  },
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        _translate('welcome'), 
        style: const TextStyle(color: Colors.black45, fontSize: 12, fontWeight: FontWeight.w600)
      ),
      Text(
        _userName.split(" ").first, 
        style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: -0.5)
      ),
    ],
  ),
),
        actions: [
          if (!_isInitialLoading)
            LanguageSelector(
              selectedLanguage: _selectedLanguage,
              onTap: () {
                // ❌ REMOVED: Interstitial Ad
                showDialog(
                  context: context, 
                  builder: (_) => LanguageDialog(onLanguageSelected: _setLanguage)
                );
              }
            ),
          WalletDashboardPill(
            isInitialLoading: _isInitialLoading,
            loadingWallet: _loadingWallet,
            walletData: _walletData,
            onTap: () async {
              // ❌ REMOVED: Interstitial Ad
              await Navigator.push(context, MaterialPageRoute(builder: (c) => const WalletScreen()));
              _loadWalletData(isBackground: true);
            },
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _isInitialLoading 
            ? const HomeSkeleton() 
            : _buildRealBody(),
      ),
      // ✅ MAINTAINED: Bottom Navigation Bar to hold the Banner Ad
      bottomNavigationBar: _isBannerAdLoaded && _bannerAd != null
          ? SafeArea(
              child: Container(
                color: const Color(0xFFF8FAFC),
                height: _bannerAd!.size.height.toDouble(),
                width: _bannerAd!.size.width.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
            )
          : null,
    );
  }

  Widget _buildRealBody() {
    return RefreshIndicator(
      color: Colors.blueAccent,
      backgroundColor: Colors.white,
      onRefresh: () => _loadWalletData(isBackground: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeHeroBanner(
              series: widget.series,
              onTap: () {
                // ❌ REMOVED: Interstitial Ad
                Navigator.push(context, MaterialPageRoute(builder: (_) => ExamDetailsScreen(series: widget.series)));
              },
            ),
            const SizedBox(height: 32),
            
            if (_errorMessage != null)
              WalletErrorBanner(
                errorMessage: _errorMessage!,
                onRetry: () => _loadWalletData(isBackground: true),
              ),

            StudyMaterialGrid(
              series: widget.series,
              language: _selectedLanguage ?? 'en',
              translate: _translate,
              onBookletTap: () {
                // ❌ REMOVED: Interstitial Ad
                Navigator.push(context, MaterialPageRoute(builder: (_) => WorkbookScreen(series: widget.series)));
              },
            ),
          ],
        ),
      ),
    );
  }
}