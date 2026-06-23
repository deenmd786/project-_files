import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Services & Screens
import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'series_list_screen.dart';

// Widgets
import '../widgets/login_logo_header.dart';
import '../widgets/login_features_card.dart';
import '../widgets/login_terms_disclaimer.dart';
import '../widgets/google_sign_in_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
    
  LoginState _loginState = LoginState.idle;
  bool _acceptedTerms = false; 

  void _showSnackBar(String message, bool isError) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.info_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: const TextStyle(fontWeight: FontWeight.w500))),
          ],
        ),
        backgroundColor: isError ? Colors.redAccent : Colors.orangeAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        elevation: 6,
      ),
    );
  }

  Future<void> _handleGoogleSignIn() async {
    if (_loginState != LoginState.idle) return;

    if (!_acceptedTerms) {
      _showSnackBar("Please accept the Terms & Conditions to continue.", false);
      return;
    }

    setState(() => _loginState = LoginState.processing);

    try {
      final String? jwtToken = await _authService.signInWithGoogle();

      if (jwtToken != null) {
        final userData = await ApiService.getUserData();
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_name', userData['name'] ?? 'Student');
          await prefs.setString('user_email', userData['email'] ?? '');
          await prefs.setString('user_photo', userData['photoUrl'] ?? '');
        } catch (e) {
          debugPrint("⚠️ Failed to save local data: $e");
        }
        
        if (mounted) {
          setState(() => _loginState = LoginState.success);
          await Future.delayed(const Duration(milliseconds: 800));
          
          if (mounted) {
            Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => const SeriesListScreen(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
              ),
            );
          }
        }
      } else {
        if (mounted) setState(() => _loginState = LoginState.idle);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loginState = LoginState.idle);
        _showSnackBar("Login Failed: ${e.toString()}", true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), 
      body: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Transform.translate(
            offset: Offset(0, 40 * (1 - value)),
            child: Opacity(opacity: value, child: child),
          );
        },
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const LoginLogoHeader(),
                      const SizedBox(height: 36),
                      
                      const LoginFeaturesCard(),
                      const SizedBox(height: 32),
                      
                      LoginTermsDisclaimer(
                        onAcceptedChanged: (val) => _acceptedTerms = val,
                      ),
                      const SizedBox(height: 32),
                      
                      GoogleSignInButton(
                        loginState: _loginState,
                        onPressed: _handleGoogleSignIn,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}