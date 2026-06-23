import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AppAnimations {
  static const Duration defaultDuration = Duration(milliseconds: 300);
  static const Curve defaultCurve = Curves.easeInOut;
  
  // Fade animations
  static Widget fadeIn(Widget child, {Duration? duration, Duration? delay}) {
    return child.animate()
        .fadeIn(duration: duration ?? defaultDuration, delay: delay)
        .moveY(begin: 20, end: 0, duration: duration ?? defaultDuration, delay: delay);
  }
  
  // Scale animations
  static Widget scaleIn(Widget child, {Duration? duration, Duration? delay}) {
    return child.animate()
        .scale(
          begin: const Offset(0.8, 0.8),
          end: const Offset(1.0, 1.0),
          duration: duration ?? defaultDuration,
          delay: delay,
          curve: Curves.elasticOut,
        );
  }
  
  // Slide animations
  static Widget slideFromRight(Widget child, {Duration? duration, Duration? delay}) {
    return child.animate()
        .slideX(
          begin: 0.3,
          end: 0,
          duration: duration ?? defaultDuration,
          delay: delay,
          curve: Curves.easeInOutCubic,
        );
  }
  
  static Widget slideFromBottom(Widget child, {Duration? duration, Duration? delay}) {
    return child.animate()
        .slideY(
          begin: 0.3,
          end: 0,
          duration: duration ?? defaultDuration,
          delay: delay,
          curve: Curves.easeInOutCubic,
        );
  }
  
  // Staggered list animations
  static Widget staggeredFadeIn(Widget child, int index, {Duration? delayPerItem}) {
    final delay = Duration(milliseconds: (delayPerItem?.inMilliseconds ?? 100) * index);
    return child.animate()
        .fadeIn(duration: 400.ms, delay: delay)
        .slideY(begin: 30, end: 0, duration: 400.ms, delay: delay);
  }
  
  // Shimmer loading effect
  static Widget shimmer(Widget child) {
    return child.animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 1500.ms);
  }
  
  // Pulse effect
  static Widget pulse(Widget child) {
    return child.animate(onPlay: (controller) => controller.repeat(reverse: true))
        .scale(
          begin: const Offset(1.0, 1.0),
          end: const Offset(1.05, 1.05),
          duration: 1000.ms,
          curve: Curves.easeInOut,
        );
  }
  
  // Page transitions
  static PageRouteBuilder pageTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.1, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            )),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}