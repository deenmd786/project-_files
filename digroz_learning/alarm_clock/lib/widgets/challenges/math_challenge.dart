import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Added for Haptic Feedback
import 'package:google_fonts/google_fonts.dart';
import '../../models/challenge_model.dart';
import '../../config/constants.dart';

class MathChallengeWidget extends StatefulWidget {
  final MathChallenge challenge;
  final Function(int) onAnswer;
  final VoidCallback? onWrong;
  
  const MathChallengeWidget({
    super.key,
    required this.challenge,
    required this.onAnswer,
    this.onWrong,
  });
  
  @override
  State<MathChallengeWidget> createState() => _MathChallengeWidgetState();
}

class _MathChallengeWidgetState extends State<MathChallengeWidget> with SingleTickerProviderStateMixin {
  int? _selectedAnswer;
  bool _isChecking = false;
  late AnimationController _pulseController;
  
  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }
  
  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }
  
  void _checkAnswer(int answer) {
    if (_isChecking) return;
    
    // Tactile feedback the moment they press the button
    HapticFeedback.lightImpact();
    
    // 🔴 BUG FIX: Safely parse both values to integers to prevent String vs Int mismatches!
    final int safeAnswer = int.parse(answer.toString());
    final int safeCorrectAnswer = int.parse(widget.challenge.correctAnswer.toString());

    setState(() {
      _selectedAnswer = safeAnswer;
      _isChecking = true;
    });
    
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      
      // Compare the safely parsed integers
      if (safeAnswer == safeCorrectAnswer) {
        widget.onAnswer(safeAnswer);
      } else {
        widget.onWrong?.call();
      }
      
      // Reset state for the next question
      setState(() {
        _isChecking = false;
        _selectedAnswer = null;
      });
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      // 🔴 FIX: Reduced vertical padding
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // 🔴 FIX: Takes only needed space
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
                const Icon(Icons.calculate_outlined, color: AppConstants.alarmColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  'MATH CHALLENGE',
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
          
          const SizedBox(height: 24), // 🔴 Reduced from 48
          
          // --- Pulsing Question Text ---
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: 1.0 + (_pulseController.value * 0.03), 
                child: child,
              );
            },
            child: Text(
              widget.challenge.question,
              style: GoogleFonts.poppins(
                fontSize: 48, // 🔴 Slightly smaller font
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface, 
                letterSpacing: 2,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          
          const SizedBox(height: 32), // 🔴 Reduced from 56
          
          // --- Answer Grid ---
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            mainAxisSpacing: 12, // 🔴 Tighter spacing
            crossAxisSpacing: 12,
            childAspectRatio: 2.2, // 🔴 Buttons are slightly sleeker
            physics: const NeverScrollableScrollPhysics(),
            children: widget.challenge.options.map((optionRaw) {
              final int option = int.parse(optionRaw.toString());
              final int correctAns = int.parse(widget.challenge.correctAnswer.toString());
              
              final isSelected = _selectedAnswer == option;
              final isCorrect = option == correctAns;
              
              Color bgColor = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04);
              Color borderColor = Colors.transparent;
              Color textColor = Theme.of(context).colorScheme.onSurface;
              double opacity = 1.0;
              
              if (_isChecking) {
                if (isSelected) {
                  bgColor = isCorrect ? AppConstants.successColor : Colors.redAccent;
                  textColor = Colors.white;
                  borderColor = isCorrect ? AppConstants.successColor : Colors.redAccent;
                } else {
                  opacity = 0.4;
                }
              }
              
              return AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: opacity,
                child: GestureDetector(
                  onTap: () => _checkAnswer(option),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: borderColor,
                        width: isSelected ? 2 : 0,
                      ),
                      boxShadow: isSelected && _isChecking ? [
                        BoxShadow(
                          color: borderColor.withOpacity(0.4),
                          blurRadius: 16,
                          spreadRadius: 2,
                          offset: const Offset(0, 4),
                        )
                      ] : [],
                    ),
                    child: Center(
                      child: Text(
                        option.toString(),
                        style: GoogleFonts.poppins(
                          fontSize: 28, // 🔴 Slightly smaller text
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}