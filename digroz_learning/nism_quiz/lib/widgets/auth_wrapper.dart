import 'dart:io'; 
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart'; 

import '../screens/login_screen.dart';
import '../screens/series_list_screen.dart';
import '../screens/home_screen.dart';
import '../data/series_data.dart';
import '../models/series_model.dart'; 
import '../services/auth_service.dart';
import '../services/wallet_service.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService _authService = AuthService();
  final WalletService _walletService = WalletService();
  
  SeriesModel? _downloadedSeries; 
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuthAndData();
  }

  Future<void> _checkAuthAndData() async {
    // 1. Check if token exists locally
    final bool hasToken = await _authService.isLoggedIn();
    
    if (hasToken) {
      try {
        // 2. Verify token by fetching wallet data (serves as a session check)
        await _walletService.getWalletData();
        
        setState(() {
          _isLoggedIn = true;
        });

        // 3. Check for downloaded content
        await _checkDownloadedSeries();
      } catch (e) {
        // Token invalid or network error
        debugPrint("Session check failed: $e");
        await _authService.signOut(); // Clear invalid token
        setState(() {
          _isLoggedIn = false;
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _isLoggedIn = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _checkDownloadedSeries() async {
    try {
      final directory = await getApplicationDocumentsDirectory();

      for (var series in allSeriesData) {
        final file = File('${directory.path}/${series.id}/index.json');
        if (await file.exists()) {
          setState(() {
            _downloadedSeries = series;
          });
          break; // Found one, stop looking
        }
      }
    } catch (e) {
      debugPrint("Error checking downloaded series: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      // ==========================================
      // PREMIUM SPLASH SCREEN
      // ==========================================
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
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 30 * (1 - value)),
                child: Opacity(opacity: value, child: child),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // --- GLOWING LOGO ---
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1), 
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.15),
                        blurRadius: 30,
                        spreadRadius: 5,
                      )
                    ]
                  ),
                  child: Image.asset(
                    'assets/images/logo_icon.png',
                    width: 80,
                    height: 80,
                    fit: BoxFit.contain, 
                  ),
                ),
                const SizedBox(height: 32),
                
                // --- APP TITLE ---
                const Text(
                  "NISM All Series",
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                
                // --- PREMIUM PILL BADGE ---
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
                  ),
                  child: const Text(
                    "by Digroz Learning",
                    style: TextStyle(
                      fontSize: 13, 
                      color: Colors.white, 
                      fontWeight: FontWeight.w700, 
                      letterSpacing: 1.0
                    ),
                  ),
                ),
                
                const SizedBox(height: 60),
                
                // --- MODERN LOADING SPINNER ---
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    color: Colors.white, 
                    strokeWidth: 3,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!_isLoggedIn) {
      return const LoginScreen();
    }

    if (_downloadedSeries != null) {
      // If we found downloaded content, go straight to Home
      return HomeScreen(series: _downloadedSeries!);
    }

    // Otherwise show the list of available series
    return const SeriesListScreen();
  }
}