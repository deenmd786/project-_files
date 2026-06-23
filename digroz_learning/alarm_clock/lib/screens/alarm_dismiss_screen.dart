import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
// 🟢 IMPORT GOOGLE ADS
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../providers/alarm_provider.dart';
import '../providers/challenge_provider.dart';
import '../models/alarm_model.dart';
import '../services/vibration_service.dart';
import '../config/theme.dart';
import '../config/constants.dart';

// 🟢 IMPORT YOUR AD MANAGER UTILITY
import '../utils/ad_manager.dart';

// --- Challenge Imports ---
import '../widgets/challenges/math_challenge.dart';
import '../widgets/challenges/memory_challenge.dart';
import '../widgets/challenges/puzzle_challenge.dart';
import '../widgets/challenges/typing_challenge.dart';
import '../widgets/challenges/pattern_challenge.dart';
import '../widgets/challenges/shake_challenge.dart'; 

// --- Extracted UI Widgets ---
import '../widgets/alarm_dismiss/live_clock.dart';
import '../widgets/alarm_dismiss/alarm_header.dart';
import '../widgets/alarm_dismiss/dismiss_actions.dart';

class AlarmDismissScreen extends StatefulWidget {
  final int alarmId; 
  
  const AlarmDismissScreen({super.key, required this.alarmId});
  
  @override
  State<AlarmDismissScreen> createState() => _AlarmDismissScreenState();
}

class _AlarmDismissScreenState extends State<AlarmDismissScreen> with SingleTickerProviderStateMixin {
  late AlarmModel _alarm;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // 🟢 AD VARIABLES
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  
  @override
  void initState() {
    super.initState();
    final provider = context.read<AlarmProvider>();
    
    _alarm = provider.getAlarmById(widget.alarmId)!; 
    
    context.read<ChallengeProvider>().initialize(
      _alarm.challengeType,
      _alarm.challengeDifficulty,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // 🟢 INITIALIZE AD
    _initBannerAd();
  }

  void _initBannerAd() {
    _bannerAd = AdManager.loadBannerAd(
      onAdLoaded: () {
        if (mounted) {
          setState(() => _isAdLoaded = true);
        }
      },
      onAdFailed: (error) {
        if (mounted) {
          setState(() => _isAdLoaded = false);
        }
      },
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _bannerAd?.dispose(); // 🟢 CLEAN UP AD MEMORY
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, 
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: AppTheme.alarmGradient,
        ),
        child: SafeArea(
          child: Consumer<ChallengeProvider>(
            builder: (context, challengeProvider, child) {
              return Column(
                children: [
                  const LiveClockWidget(), // Handles its own internal timer
                  
                  AlarmHeaderWidget(
                    alarmLabel: _alarm.label,
                    pulseAnimation: _pulseAnimation,
                    progress: challengeProvider.progress,
                    currentScore: (challengeProvider.progress * challengeProvider.requiredCorrectAnswers).toInt(),
                    requiredScore: challengeProvider.requiredCorrectAnswers,
                  ),
                  
                  Expanded(
                    child: _buildChallengeCard(challengeProvider),
                  ),
                  
                  DismissActionsWidget(
                    isSnoozeEnabled: _alarm.isSnoozeEnabled,
                    snoozeCount: _alarm.snoozeCount,
                    snoozeMinutes: _alarm.snoozeMinutes,
                    onSnooze: _snoozeAlarm,
                    onForceStop: _dismissAlarm,
                  ),

                  // 🟢 SHOW BANNER AD AT THE BOTTOM
                  if (_isAdLoaded && _bannerAd != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: _bannerAd!.size.width.toDouble(),
                      height: _bannerAd!.size.height.toDouble(),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: AdWidget(ad: _bannerAd!),
                    ),
                  ] else ...[
                    // Add just a little padding if the ad hasn't loaded yet
                    const SizedBox(height: 16),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildChallengeCard(ChallengeProvider challengeProvider) {
    final bool isLoaded = _isChallengeReady(challengeProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), 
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: !isLoaded 
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blueAccent),
                ),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight, 
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: _buildChallenge(challengeProvider),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  bool _isChallengeReady(ChallengeProvider cp) {
    switch (_alarm.challengeType) {
      case 'Math Problems':
        return cp.mathChallenge != null;
      case 'Memory Game':
        return cp.memoryChallenge != null;
      case 'Puzzle':
        return cp.puzzleChallenge != null;
      case 'Typing':
        return cp.typingChallenge != null;
      case 'Pattern Match':
        return cp.patternChallenge != null;
      case 'Phone Shake': 
        return cp.shakeChallenge != null;
      default:
        return cp.mathChallenge != null;
    }
  }

  Widget _buildChallenge(ChallengeProvider challengeProvider) {
    switch (_alarm.challengeType) {
      case 'Math Problems':
        return MathChallengeWidget(
          challenge: challengeProvider.mathChallenge!,
          onAnswer: _handleAnswer,
        );
      case 'Memory Game':
        return MemoryChallengeWidget(
          challenge: challengeProvider.memoryChallenge!,
          onAnswer: _handleAnswer,
        );
      case 'Puzzle':
        return PuzzleChallengeWidget(
          challenge: challengeProvider.puzzleChallenge!,
          onAnswer: _handleAnswer,
        );
      case 'Typing':
        return TypingChallengeWidget(
          challenge: challengeProvider.typingChallenge!,
          onAnswer: _handleAnswer,
        );
      case 'Pattern Match':
        return PatternChallengeWidget(
          challenge: challengeProvider.patternChallenge!,
          onAnswer: _handleAnswer,
        );
      case 'Phone Shake': 
        return ShakeChallengeWidget(
          challenge: challengeProvider.shakeChallenge!,
          onAnswer: _handleAnswer,
        );
      default:
        return MathChallengeWidget(
          challenge: challengeProvider.mathChallenge!,
          onAnswer: _handleAnswer,
        );
    }
  }
  
  void _handleAnswer(dynamic answer) {
    final challengeProvider = context.read<ChallengeProvider>();
    final isCorrect = challengeProvider.checkAnswer(answer);
    final vibrationService = VibrationService.instance;
    
    if (isCorrect) {
      vibrationService.successVibrate();
      if (challengeProvider.isCompleted) {
        _dismissAlarm();
      }
    } else {
      vibrationService.errorVibrate();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                'Incorrect. Try again!',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.only(bottom: 120, left: 32, right: 32),
          duration: const Duration(milliseconds: 1500),
        ),
      );
    }
  }
  
  void _snoozeAlarm() {
    context.read<AlarmProvider>().snoozeAlarm(widget.alarmId);
    Navigator.pop(context);
  }
  
  void _dismissAlarm() {
    context.read<AlarmProvider>().dismissAlarm(widget.alarmId);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppConstants.successColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: AppConstants.successColor, size: 64),
              ),
              const SizedBox(height: 24),
              Text(
                _getGreeting(), 
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Alarm dismissed successfully.',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
    
    // Capture the navigator before the async delay to prevent context bugs
    final navigator = Navigator.of(context);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        navigator.pop(); // Close Success Dialog
        navigator.pop(); // Pop Screen back to Home
      }
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning!';
    } else if (hour < 17) {
      return 'Good Afternoon!';
    } else if (hour < 21) {
      return 'Good Evening!';
    } else {
      return 'Good Night!';
    }
  }
}