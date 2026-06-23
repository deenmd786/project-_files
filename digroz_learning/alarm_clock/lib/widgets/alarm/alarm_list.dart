import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/alarm_model.dart';
import 'alarm_card.dart'; 
import '../common/inline_banner_ad.dart'; 

class AlarmListWidget extends StatelessWidget {
  final List<AlarmModel> alarms;
  
  // 🔴 We removed the ScrollController from here, it's handled in HomeScreen now
  const AlarmListWidget({super.key, required this.alarms});
  
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      // 🔴 FIX 3: Add these two lines so the list works inside a SingleChildScrollView
      shrinkWrap: true, 
      physics: const NeverScrollableScrollPhysics(), 
      
      clipBehavior: Clip.none,
      padding: const EdgeInsets.only(top: 0, bottom: 120),
      itemCount: alarms.length,
      itemBuilder: (context, index) {
        
        final showAd = (index + 1) % 2 == 0;

        return Column(
          children: [
            AlarmCardWidget(alarm: alarms[index])
                .animate()
                .fadeIn(duration: const Duration(milliseconds: 400), curve: Curves.easeOut)
                .slideY(
                  begin: 0.15, 
                  duration: const Duration(milliseconds: 400), 
                  curve: Curves.easeOutQuart, 
                  delay: (50 * index).ms,
                ),
                
            if (showAd)
              const InlineBannerAd()
                  .animate()
                  .fadeIn(delay: 300.ms), 
          ],
        );
      },
    );
  }
}