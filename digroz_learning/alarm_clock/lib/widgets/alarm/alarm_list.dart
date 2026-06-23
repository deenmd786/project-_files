import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/alarm_model.dart';
import 'alarm_card.dart'; 
// 🔴 REMOVED: inline_banner_ad import

class AlarmListWidget extends StatelessWidget {
  final List<AlarmModel> alarms;
  
  // We removed the ScrollController from here, it's handled in HomeScreen now
  const AlarmListWidget({super.key, required this.alarms});
  
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      // Add these two lines so the list works inside a SingleChildScrollView
      shrinkWrap: true, 
      physics: const NeverScrollableScrollPhysics(), 
      
      clipBehavior: Clip.none,
      padding: const EdgeInsets.only(top: 0, bottom: 120),
      itemCount: alarms.length,
      itemBuilder: (context, index) {
        
        // 🔴 REMOVED AD LOGIC AND COLUMN: Just return the animated card directly!
        return AlarmCardWidget(alarm: alarms[index])
            .animate()
            .fadeIn(duration: const Duration(milliseconds: 400), curve: Curves.easeOut)
            .slideY(
              begin: 0.15, 
              duration: const Duration(milliseconds: 400), 
              curve: Curves.easeOutQuart, 
              delay: (50 * index).ms,
            );
      },
    );
  }
}