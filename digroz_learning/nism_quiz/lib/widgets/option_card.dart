import 'package:flutter/material.dart';

class OptionCard extends StatelessWidget {
  final String text;
  final bool isSelected;
  final bool isCorrect;
  final bool isAnswered; 
  final VoidCallback onTap;

  const OptionCard({
    Key? key,
    required this.text,
    required this.isSelected,
    required this.isCorrect,
    required this.isAnswered,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 1. Determine Colors based on state using modern, low-contrast pastel tones
    Color bgColor = Colors.white;
    Color borderColor = Colors.grey.shade200;
    IconData? icon;
    Color iconColor = Colors.transparent;
    Color textColor = Colors.black87;

    if (isAnswered) {
      if (isCorrect) {
        // Correct Answer: Soft Green
        bgColor = Colors.green.withOpacity(0.05);
        borderColor = Colors.green.withOpacity(0.3);
        icon = Icons.check_circle_rounded;
        iconColor = Colors.green.shade600;
        textColor = Colors.green.shade800;
      } else if (isSelected && !isCorrect) {
        // User Selected Wrong: Soft Red
        bgColor = Colors.red.withOpacity(0.04);
        borderColor = Colors.red.withOpacity(0.25);
        icon = Icons.cancel_rounded;
        iconColor = Colors.red.shade400;
        textColor = Colors.red.shade700;
      } else {
        // Unselected wrong answers just fade out slightly
        textColor = Colors.grey.shade500;
      }
    } else {
      // Not Answered Yet: Highlight Selection Soft Blue/Grey
      if (isSelected) {
        bgColor = Colors.blueGrey.shade50.withOpacity(0.5);
        borderColor = Colors.blueGrey.shade300;
      }
    }

    // 2. Build the UI with AnimatedContainer for smooth, premium interactions
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250), // Smooth color transition
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: isSelected && !isAnswered
              ? [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4))]
              : [],
        ),
        child: Row(
          children: [
            // Option Text
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  color: textColor,
                  height: 1.4,
                  fontWeight: isSelected || (isAnswered && isCorrect) ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            
            // Icon (Checkmark or X)
            if (isAnswered && icon != null)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Icon(icon, color: iconColor, size: 22),
              ),
          ],
        ),
      ),
    );
  }
}