import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../providers/alarm_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/alarm/alarm_list.dart';
import '../widgets/clock/digital_clock.dart';
import '../widgets/clock/analog_clock.dart';
import '../widgets/common/empty_state.dart';
import '../config/theme.dart';
import '../config/constants.dart';
import '../config/routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- AD VARIABLES ---
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _initBannerAd();
  }

  // 🔴 INITIALIZE THE AD
  void _initBannerAd() {
    // These are Google's safe Test IDs. Replace with your actual App ID before launching!
    final adUnitId = Platform.isAndroid 
        ? 'ca-app-pub-3940256099942544/6300978111' 
        : 'ca-app-pub-3940256099942544/2934735716';

    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() => _isAdLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('BannerAd failed to load: $error');
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose(); // 🔴 Clean up memory!
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.background,
              Theme.of(context).colorScheme.primary.withOpacity(0.08),
            ],
            stops: const [0.3, 1.0],
          ),
        ),
        // 🔴 CHANGED TO STACK FOR THE DRAGGABLE SHEET
        child: SafeArea(
          bottom: false, // Allows sheet to go to the very bottom
          child: Stack(
            children: [
              // --- BACKGROUND: Header, Clock & Ad ---
              Column(
                children: [
                  _buildHeader(),
                  _buildClockSection(),
                  
                  // 🔴 SHOW AD RIGHT BELOW THE CLOCK
                  if (_isAdLoaded && _bannerAd != null) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: _bannerAd!.size.width.toDouble(),
                      height: _bannerAd!.size.height.toDouble(),
                      child: AdWidget(ad: _bannerAd!),
                    ),
                  ],
                ],
              ),
              
              // --- FOREGROUND: Draggable Alarms Sheet ---
              DraggableScrollableSheet(
                initialChildSize: 0.45, // Starts taking up 45% of the screen
                minChildSize: 0.35,     // Won't shrink smaller than 35%
                maxChildSize: 0.95,     // Expands almost to the very top!
                builder: (BuildContext context, ScrollController scrollController) {
                  return _buildAlarmsSection(scrollController);
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createNewAlarm(),
        elevation: 4,
        highlightElevation: 8,
        icon: const Icon(Icons.add_rounded, size: 24),
        label: Text(
          'New Alarm',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: AppConstants.alarmColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
  
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              final isDark = themeProvider.themeMode == ThemeMode.dark;
              return _buildIconContainer(
                icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                onTap: () => themeProvider.toggleTheme(),
              );
            },
          ),
          Text(
            AppConstants.appName,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          _buildIconContainer(
            icon: Icons.settings_rounded,
            onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
        ],
      ),
    );
  }

  Widget _buildIconContainer({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 22,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
  
  Widget _buildClockSection() {
    return Consumer<AlarmProvider>(
      builder: (context, provider, child) {
        final hasActiveAlarm = provider.hasActiveAlarm;
        
        return Column(
          children: [
            if (hasActiveAlarm) ...[
              const SizedBox(height: 16),
              _buildActiveAlarmBanner(provider),
              const SizedBox(height: 24),
            ] else ...[
              const SizedBox(height: 32),
            ],
            const AnalogClockWidget(),
            const SizedBox(height: 24),
            const DigitalClockWidget(),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                ),
              ),
              child: Text(
                DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now()),
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildActiveAlarmBanner(AlarmProvider provider) {
    final alarm = provider.activeAlarm;
    if (alarm == null) return const SizedBox();
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.alarmGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppConstants.alarmColor.withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ALARM ACTIVE',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  alarm.label.isNotEmpty ? alarm.label : 'Wake Up!',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.alarmDismiss,
                arguments: alarm.id,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppConstants.alarmColor,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              'DISMISS',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
 Widget _buildAlarmsSection(ScrollController scrollController) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Consumer<AlarmProvider>(
        builder: (context, provider, child) {
          
          // 🔴 FIX 1: The ScrollController now wraps the ENTIRE column!
          return SingleChildScrollView(
            controller: scrollController,
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag Handle
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    margin: const EdgeInsets.only(top: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                // Header ("Your Alarms")
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 16, 32, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        'Your Alarms',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        '${provider.alarms.length} Total',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // 🔴 FIX 2: Removed 'Expanded' so it takes up natural space
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: provider.isLoading 
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : provider.alarms.isEmpty
                          // Empty state doesn't need its own scroller anymore
                          ? EmptyState(
                              icon: Icons.alarm_off_rounded,
                              title: 'No Alarms Set',
                              subtitle: 'Tap the button below to create your first alarm',
                              onAction: _createNewAlarm,
                              actionLabel: 'Create Alarm',
                            )
                          // We no longer pass the scroll controller to the list
                          : AlarmListWidget(alarms: provider.alarms),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  void _createNewAlarm() {
    Navigator.pushNamed(context, AppRoutes.alarmEditor);
  }
}