import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:google_fonts/google_fonts.dart';
import '../../models/challenge_model.dart';
import '../../config/constants.dart';

class PuzzleChallengeWidget extends StatefulWidget {
  final PuzzleChallenge challenge;
  final Function(String) onAnswer;
  
  const PuzzleChallengeWidget({
    super.key,
    required this.challenge,
    required this.onAnswer,
  });
  
  @override
  State<PuzzleChallengeWidget> createState() => _PuzzleChallengeWidgetState();
}

class _PuzzleChallengeWidgetState extends State<PuzzleChallengeWidget> {
  final TextEditingController _controller = TextEditingController();
  bool _showHint = false;
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitAnswer() {
    if (_controller.text.trim().isNotEmpty) {
      HapticFeedback.lightImpact();
      widget.onAnswer(_controller.text.trim());
      _controller.clear();
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      // 🔴 FIX: Reduced outer padding to save screen space
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // 🔴 FIX: Forces the column to shrink and fit the card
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
                const Icon(Icons.extension_outlined, color: AppConstants.alarmColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  'PUZZLE CHALLENGE',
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
          
          const SizedBox(height: 20), // 🔴 Reduced from 40
          
          // --- Puzzle Question ---
          Text(
            widget.challenge.question,
            style: GoogleFonts.poppins(
              fontSize: 20, // 🔴 Slightly smaller font
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface, 
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 20), // 🔴 Reduced from 40
          
          // --- Input Field ---
          TextField(
            controller: _controller,
            style: GoogleFonts.poppins(
              fontSize: 18, // 🔴 Slightly smaller text
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: 1.5,
            ),
            textAlign: TextAlign.center,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submitAnswer(),
            decoration: InputDecoration(
              hintText: 'Type your answer...',
              hintStyle: GoogleFonts.inter(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                fontSize: 15,
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20), // 🔴 Tighter padding
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                  color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1), 
                  width: 2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: AppConstants.alarmColor, width: 2), 
              ),
              filled: true,
              fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
            ),
          ),
          
          const SizedBox(height: 16), // 🔴 Reduced from 24
          
          // --- Smooth Hint Reveal ---
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            child: _showHint
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppConstants.warningColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppConstants.warningColor.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.lightbulb_rounded, color: AppConstants.warningColor, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'HINT',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppConstants.warningColor,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.challenge.hint,
                          style: GoogleFonts.inter(
                            fontSize: 14, // 🔴 Slightly smaller hint
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.9),
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
          
          const SizedBox(height: 24), // 🔴 Reduced from 32
          
          // --- Actions ---
          Row(
            children: [
              if (!_showHint)
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      setState(() => _showHint = true);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(
                        color: isDark ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.1), 
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Icon(
                      Icons.lightbulb_outline_rounded, 
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ),
              if (!_showHint) const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: ElevatedButton(
                  onPressed: _submitAnswer,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppConstants.alarmColor, 
                    foregroundColor: Colors.white, 
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Submit Answer',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}