import 'dart:async';
import 'dart:ui'; // <-- Required for Glassmorphism
import 'package:flutter/material.dart';
import '../models/series_model.dart';
import '../services/download_helper.dart'; 
import 'home_screen.dart';

class SeriesSetupScreen extends StatefulWidget {
  final SeriesModel series;

  const SeriesSetupScreen({Key? key, required this.series}) : super(key: key);

  @override
  State<SeriesSetupScreen> createState() => _SeriesSetupScreenState();
}

class _SeriesSetupScreenState extends State<SeriesSetupScreen> {
  final DownloadHelper _helper = DownloadHelper();
  
  String _statusText = "Establishing connection...";
  bool _hasError = false;
  String _errorDetail = "";
  
  // Rotating Tips Logic
  int _currentTipIndex = 0;
  Timer? _tipTimer;
  final List<String> _studyTips = [
    "Tip: Consistency is the key to passing NISM exams.",
    "Did you know? Reviewing wrong answers boosts your score by 30%.",
    "Relax! Take a deep breath before you start a mock test.",
    "Focus on concepts, not just memorizing answers.",
    "Almost there! We are setting up your success path.",
  ];

  @override
  void initState() {
    super.initState();
    _startTipRotation();
    _initSeries();
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    super.dispose();
  }

  void _startTipRotation() {
    _tipTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          _currentTipIndex = (_currentTipIndex + 1) % _studyTips.length;
        });
      }
    });
  }

  Future<void> _initSeries() async {
    if (mounted) {
      setState(() {
        _hasError = false;
        _statusText = "Syncing curriculum...";
      });
    }

    try {
      await _helper.fetchSeriesIndex(
        widget.series.id, 
        widget.series.baseUrl, 
        widget.series.indexFilename
      );

      _navigateToHome();

    } catch (e, stackTrace) { 
      debugPrint("🚨 Fetch Error: $e"); 
      debugPrint("🚨 StackTrace: $stackTrace"); 
      _handleError(e.toString());
    }
  }

  void _handleError(String error) {
    if (mounted) {
      setState(() {
        _hasError = true;
        _errorDetail = error;
      });
    }
  }

  void _navigateToHome() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, animation, secondaryAnimation) => HomeScreen(series: widget.series),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child); // Smooth fade into Home Screen
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // --- PREMIUM DEEP GRADIENT ---
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1E3A8A), // Deep Navy
              Color(0xFF2563EB), // Royal Blue
              Color(0xFF3B82F6), // Bright Blue
            ],
          ),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 30 * (1 - value)),
              child: Opacity(opacity: value, child: child),
            );
          },
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: _hasError ? _buildErrorView() : _buildLoadingView(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    return Column(
      key: const ValueKey('loading'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // --- GLOWING SPINNER ---
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.05),
                blurRadius: 30,
                spreadRadius: 10,
              )
            ]
          ),
          child: const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
          ),
        ),
        const SizedBox(height: 48),

        // --- TYPOGRAPHY ---
        const Text(
          "Preparing Workspace",
          style: TextStyle(
            color: Colors.white, 
            fontSize: 26, 
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _statusText,
          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16, fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 60),

        // --- GLASSMORPHISM TIPS BOX ---
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.amber.withOpacity(0.2), shape: BoxShape.circle),
                    child: const Icon(Icons.lightbulb_rounded, color: Colors.amber, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(begin: const Offset(0.0, 0.2), end: Offset.zero).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        _studyTips[_currentTipIndex],
                        key: ValueKey<int>(_currentTipIndex),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9), 
                          fontSize: 14, 
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorView() {
    return Column(
      key: const ValueKey('error'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // --- ERROR ICON ---
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.redAccent.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.redAccent.withOpacity(0.5), width: 2),
          ),
          child: const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 60),
        ),
        const SizedBox(height: 32),
        
        const Text(
          "Connection Failed",
          style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: -0.5),
        ),
        const SizedBox(height: 12),
        Text(
          "We couldn't reach the server to sync your curriculum. Please check your internet connection.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
        ),
        
        if (_errorDetail.isNotEmpty) ...[
           const SizedBox(height: 24),
           Container(
             width: double.infinity,
             padding: const EdgeInsets.all(12),
             decoration: BoxDecoration(
               color: Colors.black.withOpacity(0.2),
               borderRadius: BorderRadius.circular(12),
               border: Border.all(color: Colors.white.withOpacity(0.1)),
             ),
             child: Text(
               _errorDetail, 
               style: TextStyle(color: Colors.red.shade200, fontSize: 12, fontFamily: 'monospace'),
               textAlign: TextAlign.center,
             ),
           )
        ],
        
        const SizedBox(height: 48),
        
        // --- MODERN RETRY BUTTON ---
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: _initSeries,
            icon: const Icon(Icons.refresh_rounded, size: 22),
            label: const Text("Try Again", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF1E3A8A), // Deep Navy Text
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        )
      ],
    );
  }
}