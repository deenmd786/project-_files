import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/constants.dart';

class DismissActionsWidget extends StatelessWidget {
  final bool isSnoozeEnabled;
  final int snoozeCount;
  final int snoozeMinutes;
  final VoidCallback onSnooze;
  final VoidCallback onForceStop;

  const DismissActionsWidget({
    super.key,
    required this.isSnoozeEnabled,
    required this.snoozeCount,
    required this.snoozeMinutes,
    required this.onSnooze,
    required this.onForceStop,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (isSnoozeEnabled && snoozeCount < AppConstants.maxSnoozeCount)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: SizedBox(
              width: double.infinity,
              height: 64,
              child: OutlinedButton(
                onPressed: onSnooze,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.white.withOpacity(0.5), width: 2),
                  backgroundColor: Colors.white.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.snooze_rounded, color: Colors.white, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      'SNOOZE ($snoozeMinutes MIN)',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          const SizedBox(height: 80),

        Padding(
          padding: const EdgeInsets.only(bottom: 24.0, top: 8.0),
          child: TextButton(
            onPressed: onForceStop,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white.withOpacity(0.6),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(
              'Emergency Force Stop',
              style: GoogleFonts.inter(
                fontSize: 14,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }
}