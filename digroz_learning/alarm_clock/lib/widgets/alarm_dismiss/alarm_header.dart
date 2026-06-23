import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AlarmHeaderWidget extends StatelessWidget {
  final String alarmLabel;
  final Animation<double> pulseAnimation;
  final double progress;
  final int currentScore;
  final int requiredScore;

  const AlarmHeaderWidget({
    super.key,
    required this.alarmLabel,
    required this.pulseAnimation,
    required this.progress,
    required this.currentScore,
    required this.requiredScore,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Column(
        children: [
          ScaleTransition(
            scale: pulseAnimation,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 32),
                const SizedBox(width: 12),
                Text(
                  alarmLabel.isNotEmpty ? alarmLabel.toUpperCase() : 'WAKE UP!',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Challenge Progress',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  Text(
                    '$currentScore / $requiredScore',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}