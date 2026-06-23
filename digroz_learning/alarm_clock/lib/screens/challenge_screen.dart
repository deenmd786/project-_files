import 'dart:math';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/challenge_service.dart';
import '../services/vibration_service.dart';
import '../widgets/challenges/math_challenge.dart';
import '../widgets/challenges/memory_challenge.dart';
import '../widgets/challenges/puzzle_challenge.dart'; // 🔴 Used properly now!
import '../widgets/challenges/typing_challenge.dart';
import '../widgets/challenges/pattern_challenge.dart';
import '../widgets/challenges/shake_challenge.dart'; 
import '../config/theme.dart';
import '../config/constants.dart';

class ChallengeScreen extends StatefulWidget {
  final Map<String, dynamic>? args;
  
  const ChallengeScreen({super.key, this.args});
  
  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> with TickerProviderStateMixin {
  final ChallengeService _challengeService = ChallengeService.instance;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  late AnimationController _successController;
  late Animation<double> _successAnimation;
  
  int _correctAnswers = 0;
  int _wrongAnswers = 0;
  int _totalRequired = 3;
  bool _isCompleted = false;
  bool _isShaking = false;
  int _hintsRemaining = 1;
  Timer? _hintTimer;

  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  
  @override
  void initState() {
    super.initState();
    
    _totalRequired = widget.args?['requiredAnswers'] ?? 3;
    
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
    
    _successController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _successAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _successController, curve: Curves.elasticOut),
    );

    _initBannerAd();
  }

  void _initBannerAd() {
    final adUnitId = Platform.isAndroid 
        ? 'ca-app-pub-3940256099942544/6300978111' 
        : 'ca-app-pub-3940256099942544/2934735716';

    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => setState(() => _isAdLoaded = true),
        onAdFailedToLoad: (ad, error) {
          debugPrint('Challenge BannerAd failed to load: $error');
          ad.dispose();
        },
      ),
    )..load();
  }
  
  @override
  void dispose() {
    _shakeController.dispose();
    _successController.dispose();
    _hintTimer?.cancel();
    _bannerAd?.dispose();
    super.dispose();
  }
  
  void _handleCorrectAnswer() {
    final vibrationService = VibrationService.instance;
    vibrationService.successVibrate();
    
    setState(() {
      _correctAnswers++;
      
      if (_correctAnswers >= _totalRequired) {
        _isCompleted = true;
        _successController.forward();
        _onAllChallengesCompleted();
      }
    });
    
    if (!_isCompleted) {
      _showMinimalSnackBar(
        icon: Icons.check_circle_rounded,
        message: 'Correct! $_correctAnswers/$_totalRequired',
        color: AppConstants.successColor,
      );
    }
  }
  
  void _handleWrongAnswer() {
    final vibrationService = VibrationService.instance;
    vibrationService.errorVibrate();
    
    setState(() {
      _wrongAnswers++;
      _isShaking = true;
    });
    
    _shakeController.forward().then((_) {
      _shakeController.reverse().then((_) {
        if (mounted) {
          setState(() => _isShaking = false);
        }
      });
    });
    
    _showMinimalSnackBar(
      icon: Icons.close_rounded,
      message: 'Incorrect. Try again!',
      color: Colors.redAccent,
    );
  }

  void _showMinimalSnackBar({required IconData icon, required String message, required Color color}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              message,
              style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ],
        ),
        backgroundColor: color,
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 32, left: 40, right: 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
    );
  }
  
  void _showHint() {
    if (_hintsRemaining <= 0) return;
    
    setState(() => _hintsRemaining--);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppConstants.warningColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lightbulb_rounded, color: AppConstants.warningColor),
            ),
            const SizedBox(width: 12),
            Text('Hint', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(
          _getCurrentHint(),
          style: GoogleFonts.inter(fontSize: 16, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: AppConstants.alarmColor,
              textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
  
  String _getCurrentHint() {
    final challengeType = widget.args?['challengeType'] ?? 'Math Problems';
    if (challengeType == 'Phone Shake' || challengeType == 'Shake') {
      return 'Physically flick or shake your phone back and forth vigorously until the counter fills up!';
    }
    return 'Take a deep breath and think carefully. The answer is right in front of you if you focus!';
  }
  
  void _onAllChallengesCompleted() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _showSuccessDialog();
      }
    });
  }
  
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _successAnimation,
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppConstants.successColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppConstants.successColor,
                    size: 56,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Challenge Cleared! 🎉',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Great job pushing through.\nYou are awake and ready to go!',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStatPill('$_correctAnswers Correct', AppConstants.successColor, Icons.check_rounded),
                  const SizedBox(width: 12),
                  _buildStatPill('$_wrongAnswers Missed', Colors.redAccent, Icons.close_rounded),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); 
                  Navigator.pop(context); 
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.alarmColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  'Dismiss Alarm',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatPill(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.inter(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final challengeType = widget.args?['challengeType'] ?? 'Math Problems';
    final difficulty = widget.args?['difficulty'] ?? 'Medium';
    
    return PopScope(
      canPop: false,
      child: Scaffold(
        resizeToAvoidBottomInset: true, 
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: AppTheme.alarmGradient, 
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    // 🔴 FIX 2: Moved boxShadow INSIDE the BoxDecoration
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(40),
                        topRight: Radius.circular(40),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 30,
                          offset: const Offset(0, -10),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: CustomScrollView(
                        physics: const BouncingScrollPhysics(),
                        slivers: [
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: AnimatedBuilder(
                                      animation: _shakeAnimation,
                                      builder: (context, child) {
                                        return Transform.translate(
                                          offset: Offset(
                                            _isShaking ? sin(_shakeAnimation.value * 4 * 3.14159) * 12 : 0,
                                            0,
                                          ),
                                          child: child,
                                        );
                                      },
                                      child: Center(
                                        child: _getChallengeWidget(challengeType, difficulty),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  if (_isAdLoaded && _bannerAd != null) ...[
                                    Container(
                                      width: _bannerAd!.size.width.toDouble(),
                                      height: _bannerAd!.size.height.toDouble(),
                                      margin: const EdgeInsets.only(bottom: 16),
                                      child: AdWidget(ad: _bannerAd!),
                                    ),
                                  ],
                                  _buildBottomControls(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _getChallengeWidget(String challengeType, String difficulty) {
    switch (challengeType) {
      case 'Math Problems':
      case 'Quick Math':
        return MathChallengeWidget(
          challenge: _challengeService.generateMathChallenge(difficulty),
          onAnswer: (answer) => _handleCorrectAnswer(),
          onWrong: () => _handleWrongAnswer(),
        );
      case 'Memory Game':
        return MemoryChallengeWidget(
          challenge: _challengeService.generateMemoryChallenge(difficulty),
          onAnswer: (answer) => _handleCorrectAnswer(),
        );
      // 🔴 FIX 3: Properly separated Puzzle and Typing!
      case 'Puzzle':
        return PuzzleChallengeWidget(
          challenge: _challengeService.generatePuzzleChallenge(),
          onAnswer: (answer) => _handleCorrectAnswer(),
        );
      case 'Typing':
        return TypingChallengeWidget(
          challenge: _challengeService.generateTypingChallenge(difficulty),
          onAnswer: (answer) => _handleCorrectAnswer(),
        );
      case 'Pattern Match':
        return PatternChallengeWidget(
          challenge: _challengeService.generatePatternChallenge(difficulty),
          onAnswer: (answer) => _handleCorrectAnswer(),
          onWrong: () => _handleWrongAnswer(),
        );
      case 'Phone Shake':
      case 'Shake':
        return ShakeChallengeWidget(
          challenge: _challengeService.generateShakeChallenge(difficulty),
          onAnswer: (answer) => _handleCorrectAnswer(),
        );
      default:
        return MathChallengeWidget(
          challenge: _challengeService.generateMathChallenge(difficulty),
          onAnswer: (answer) => _handleCorrectAnswer(),
          onWrong: () => _handleWrongAnswer(),
        );
    }
  }
  
  Widget _buildBottomControls() {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final errorColor = Colors.redAccent;

    return Column(
      children: [
        if (_hintsRemaining > 0)
          SizedBox(
            height: 56,
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showHint,
              icon: Icon(Icons.lightbulb_outline_rounded, color: primaryColor),
              label: Text(
                'USE HINT ($_hintsRemaining)',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                  letterSpacing: 1,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: primaryColor.withOpacity(0.5), width: 2),
                backgroundColor: primaryColor.withOpacity(0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          )
        else
          const SizedBox(height: 56), 

        const SizedBox(height: 16),
        
        TextButton(
          onPressed: () {
            _onAllChallengesCompleted();
          },
          style: TextButton.styleFrom(
            foregroundColor: errorColor,
          ),
          child: Text(
            'Emergency Force Stop',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: errorColor.withOpacity(0.8),
              decoration: TextDecoration.underline,
              decorationColor: errorColor.withOpacity(0.8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        children: [
          Text(
            'CHALLENGE',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white.withOpacity(0.8),
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$_correctAnswers / $_totalRequired',
            style: GoogleFonts.poppins(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _correctAnswers / _totalRequired,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}