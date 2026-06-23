import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../utils/ad_manager.dart';
import '../widgets/calculator/display_widget.dart';
import '../widgets/calculator/keypad_widget.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late bool _isScientificMode;
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    final settingsBox = Hive.box('settings');
    _isScientificMode = settingsBox.get('scientific_mode', defaultValue: false);
    
    _loadBannerAd();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: AdManager.bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          setState(() => _isAdLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('Ad failed to load: $error');
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            
            // Flexible space for the display allows it to take up remaining room
            const Expanded(
              flex: 3,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: DisplayWidget(), 
              ),
            ),
            
            // Keypad area
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: KeypadWidget(isScientificMode: _isScientificMode),
              ),
            ),

            // Ad Manager Integration at the bottom
            if (_isAdLoaded && _bannerAd != null)
              Container(
                color: Theme.of(context).colorScheme.surface,
                width: _bannerAd!.size.width.toDouble(),
                height: _bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Scientific Toggle on the left
          FilterChip(
            label: Text(
              'Scientific',
              style: GoogleFonts.inter(fontWeight: FontWeight.w500),
            ),
            selected: _isScientificMode,
            onSelected: (bool value) {
              setState(() => _isScientificMode = value);
              Hive.box('settings').put('scientific_mode', value);
            },
            backgroundColor: Colors.transparent,
            selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
            checkmarkColor: Theme.of(context).colorScheme.primary,
          ),
          
          // Tools on the right
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.history_rounded),
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                // FIX: Navigate to the History Screen route
                onPressed: () => Navigator.pushNamed(context, '/history'),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                // FIX: Navigate to the Settings Screen route
                onPressed: () => Navigator.pushNamed(context, '/settings'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}