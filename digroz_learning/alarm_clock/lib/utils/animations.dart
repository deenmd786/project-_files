import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/constants.dart';

class AppAnimations {
  static Widget fadeIn(Widget child) {
    return child.animate().fadeIn(duration: AppConstants.normalAnim);
  }
  
  static Widget slideUp(Widget child) {
    return child.animate().slideY(begin: 0.3, duration: AppConstants.normalAnim);
  }
  
  static Widget scaleIn(Widget child) {
    return child.animate().scale(
      begin: const Offset(0.8, 0.8),
      duration: AppConstants.normalAnim,
      curve: Curves.elasticOut,
    );
  }
  
  static Widget pulse(Widget child) {
    return child.animate(onPlay: (controller) => controller.repeat(reverse: true))
        .scale(
          begin: const Offset(1.0, 1.0),
          end: const Offset(1.05, 1.05),
          duration: 1000.ms,
        );
  }
}