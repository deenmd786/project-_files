import 'package:flutter/material.dart';

class TaskTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final IconData icon;
  final bool isEnabled;
  final VoidCallback? onTap; // What happens when they click the button
  final Color iconColor; // <-- ADDED: Fixes your error and allows custom colors!

  const TaskTile({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.icon,
    this.isEnabled = true,
    required this.onTap,
    this.iconColor = Colors.amber, // Defaults to gold/amber if no color is provided
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24), // Sleek, modern curve
        border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1), // Subtle outline
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03), // Very soft, premium shadow
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // 1. Premium Icon Container
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isEnabled 
                  ? iconColor.withOpacity(0.12) 
                  : Colors.grey.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon, 
              color: isEnabled ? iconColor : Colors.grey,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),

          // 2. Text Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800, // Bolder for high readability
                    fontSize: 16,
                    letterSpacing: -0.3, // Tighter tracking looks more modern
                    color: isEnabled ? Colors.black87 : Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isEnabled ? Colors.grey[600] : Colors.grey[400],
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // 3. Action Button
          ElevatedButton(
            onPressed: isEnabled ? onTap : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green, 
              disabledBackgroundColor: Colors.grey[200],
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.grey[500],
              elevation: 0, // Flat buttons are the current industry standard
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20), // Pill-shaped button
              ),
            ),
            child: Text(
              buttonLabel,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}