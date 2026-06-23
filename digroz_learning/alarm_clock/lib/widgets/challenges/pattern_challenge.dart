import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:google_fonts/google_fonts.dart';
import '../../models/challenge_model.dart';
import '../../config/constants.dart';

class PatternChallengeWidget extends StatefulWidget {
  final PatternChallenge challenge;
  final Function(int) onAnswer;
  final VoidCallback? onWrong;
  
  const PatternChallengeWidget({
    super.key,
    required this.challenge,
    required this.onAnswer,
    this.onWrong,
  });
  
  @override
  State<PatternChallengeWidget> createState() => _PatternChallengeWidgetState();
}

class _PatternChallengeWidgetState extends State<PatternChallengeWidget> with SingleTickerProviderStateMixin {
  int? _selectedAnswer;
  bool _isChecking = false;
  late AnimationController _pulseController;
  
  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }
  
  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }
  
  void _checkAnswer(int answer) {
    if (_isChecking) return;
    
    HapticFeedback.lightImpact();
    
    final int safeAnswer = int.parse(answer.toString());
    final int safeCorrectAnswer = int.parse(widget.challenge.correctAnswer.toString());

    setState(() {
      _selectedAnswer = safeAnswer;
      _isChecking = true;
    });
    
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      
      if (safeAnswer == safeCorrectAnswer) {
        widget.onAnswer(safeAnswer);
      } else {
        widget.onWrong?.call();
      }
      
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
      // 🔴 FIX: Reduced outer padding
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // 🔴 FIX: Forces column to shrink to content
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
                const Icon(Icons.pattern_outlined, color: AppConstants.alarmColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  'PATTERN CHALLENGE',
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
            'Find the missing number',
            style: GoogleFonts.inter(
              fontSize: 14, // 🔴 Slightly smaller
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          
          const SizedBox(height: 16), // 🔴 Reduced from 24
          
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.challenge.sequence.length,
                (index) {
                  final isMissing = index == widget.challenge.missingIndex;
                  
                  return AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: isMissing ? 1.0 + (_pulseController.value * 0.05) : 1.0,
                        child: child,
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 52, // 🔴 Reduced from 64
                      height: 52,
                      decoration: BoxDecoration(
                        color: isMissing
                            ? AppConstants.alarmColor.withOpacity(0.1)
                            : (isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.04)),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isMissing
                              ? AppConstants.alarmColor.withOpacity(0.8)
                              : (isDark ? Colors.white.withOpacity(0.1) : Colors.transparent),
                          width: isMissing ? 2 : 1,
                        ),
                        boxShadow: isMissing ? [
                          BoxShadow(
                            color: AppConstants.alarmColor.withOpacity(0.2),
                            blurRadius: 8,
                            spreadRadius: 1,
                          )
                        ] : [],
                      ),
                      child: Center(
                        child: Text(
                          isMissing ? '?' : widget.challenge.sequence[index].toString(),
                          style: GoogleFonts.poppins(
                            fontSize: 22, // 🔴 Reduced from 26
                            fontWeight: FontWeight.w700,
                            color: isMissing ? AppConstants.alarmColor : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          
          const SizedBox(height: 28), // 🔴 Reduced from 56
          
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            mainAxisSpacing: 12, // 🔴 Tighter grid spacing
            crossAxisSpacing: 12,
            childAspectRatio: 2.2, // 🔴 Sleeker buttons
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
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        )
                      ] : [],
                    ),
                    child: Center(
                      child: Text(
                        option.toString(),
                        style: GoogleFonts.poppins(
                          fontSize: 26, // 🔴 Reduced from 32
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