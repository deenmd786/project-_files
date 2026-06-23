import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../config/constants.dart';

class PriorityBadge extends StatelessWidget {
  final String priority;
  final bool showLabel;
  
  const PriorityBadge({
    super.key,
    required this.priority,
    this.showLabel = false,
  });
  
  @override
  Widget build(BuildContext context) {
    // Falls back to a safe theme color if AppTheme.getPriorityColor fails
    final color = AppTheme.getPriorityColor(priority);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppConstants.smallRadius),
        border: Border.all(
          color: color.withOpacity(0.2), // Adds a crisp, premium edge
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color, 
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.4), blurRadius: 4) // Subtle glow
              ],
            ),
          ),
          if (showLabel) ...[
            const SizedBox(width: 6),
            Text(
              priority.toUpperCase(), // Uppercase tags look more professional
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}