import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../../models/challenge_model.dart';
import '../../config/constants.dart';

class ShakeChallengeWidget extends StatefulWidget {
  final ShakeChallenge challenge;
  final Function(int) onAnswer;

  const ShakeChallengeWidget({
    super.key,
    required this.challenge,
    required this.onAnswer,
  });

  @override
  State<ShakeChallengeWidget> createState() => _ShakeChallengeWidgetState();
}

class _ShakeChallengeWidgetState extends State<ShakeChallengeWidget> with SingleTickerProviderStateMixin {
  int _shakeCount = 0;
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  DateTime _lastShakeTime = DateTime.now();
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    
    _startListening();
  }

  void _startListening() {
    // Listen to the phone's accelerometer to detect movement
    _accelerometerSubscription = accelerometerEventStream().listen((AccelerometerEvent event) {
      double gX = event.x / 9.81;
      double gY = event.y / 9.81;
      double gZ = event.z / 9.81;

      // Calculate total g-force magnitude
      double gForce = sqrt(gX * gX + gY * gY + gZ * gZ);

      // Threshold for a hard "shake" (2.5g is a solid shake)
      if (gForce > 2.5) {
        final now = DateTime.now();
        
        // Debounce shakes to prevent 1 shake from being counted as 5 rapid shakes
        if (now.difference(_lastShakeTime).inMilliseconds > 300) {
          _lastShakeTime = now;
          HapticFeedback.heavyImpact(); // Give physical feedback on every valid shake
          
          setState(() {
            _shakeCount++;
            
            // If they reach the target, submit the answer automatically
            if (_shakeCount >= widget.challenge.targetShakes) {
              _accelerometerSubscription?.cancel();
              widget.onAnswer(_shakeCount);
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _accelerometerSubscription?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double progress = _shakeCount / widget.challenge.targetShakes;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // Compresses beautifully to fit the screen
        children: [
          // --- Sleek Category Badge ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppConstants.alarmColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppConstants.alarmColor.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.vibration_rounded, color: AppConstants.alarmColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  'PHONE SHAKE',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppConstants.alarmColor,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // --- Pulsing Icon ---
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: 1.0 + (_pulseController.value * 0.05),
                child: child,
              );
            },
            child: Icon(
              Icons.screen_rotation_rounded, // Shake icon
              size: 80,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          
          const SizedBox(height: 24),
          
          Text(
            'Shake your phone!',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // --- Live Shake Counter ---
          Text(
            '$_shakeCount / ${widget.challenge.targetShakes}',
            style: GoogleFonts.poppins(
              fontSize: 48,
              fontWeight: FontWeight.w700,
              color: AppConstants.alarmColor,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // --- Progress Bar ---
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: isDark 
                  ? Colors.white.withOpacity(0.1) 
                  : Colors.black.withOpacity(0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(AppConstants.alarmColor),
            ),
          ),
        ],
      ),
    );
  }
}