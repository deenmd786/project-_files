import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:google_fonts/google_fonts.dart';
import '../../models/challenge_model.dart';
import '../../config/constants.dart';

class TypingChallengeWidget extends StatefulWidget {
  final TypingChallenge challenge;
  final Function(String) onAnswer;
  
  const TypingChallengeWidget({
    super.key,
    required this.challenge,
    required this.onAnswer,
  });
  
  @override
  State<TypingChallengeWidget> createState() => _TypingChallengeWidgetState();
}

class _TypingChallengeWidgetState extends State<TypingChallengeWidget> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  late AnimationController _timerController;
  bool _showText = true;
  
  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _timerController.reverse(from: 1.0); 
    
    _timerController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && mounted) {
        setState(() => _showText = false);
      }
    });
  }
  
  @override
  void dispose() {
    _timerController.dispose();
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
      // 🔴 FIX: Reduced padding
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // 🔴 FIX: Allows card to shrink
        children: [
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
                const Icon(Icons.keyboard_outlined, color: AppConstants.alarmColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  'TYPING CHALLENGE',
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
          
          const SizedBox(height: 20), // 🔴 Reduced from 32
          
          Text(
            _showText ? 'Memorize & Type!' : 'Type from Memory!',
            style: GoogleFonts.poppins(
              fontSize: 22, // 🔴 Reduced from 24
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface, 
            ),
          ),
          
          const SizedBox(height: 16), // 🔴 Reduced from 24
          
          AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: _showText ? 1.0 : 0.0,
            child: _showText 
              ? Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16), // 🔴 Tighter inner padding
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white.withOpacity(0.1) : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        widget.challenge.text,
                        style: GoogleFonts.inter(
                          fontSize: 18, // 🔴 Reduced from 20
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface, 
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    AnimatedBuilder(
                      animation: _timerController,
                      builder: (context, child) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _timerController.value,
                            backgroundColor: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _timerController.value > 0.3 
                                  ? AppConstants.alarmColor 
                                  : AppConstants.warningColor, 
                            ),
                            minHeight: 6,
                          ),
                        );
                      },
                    ),
                  ],
                )
              : const SizedBox(height: 0),
          ),
          
          SizedBox(height: _showText ? 16 : 0),
          
          AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: _showText ? 0.3 : 1.0, 
            child: IgnorePointer(
              ignoring: _showText, 
              child: TextField(
                controller: _controller,
                style: GoogleFonts.inter(
                  fontSize: 16, // 🔴 Reduced from 18
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurface, 
                  height: 1.4,
                ),
                maxLines: 3,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submitAnswer(),
                decoration: InputDecoration(
                  hintText: 'Type the exact text here...',
                  hintStyle: GoogleFonts.inter(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                  ),
                  contentPadding: const EdgeInsets.all(16), // 🔴 Tighter input padding
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1), 
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppConstants.alarmColor, width: 2),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 20), // 🔴 Reduced from 24
          
          AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: _showText ? 0.3 : 1.0,
            child: IgnorePointer(
              ignoring: _showText,
              child: SizedBox(
                width: double.infinity,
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
                    'Submit Text',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}