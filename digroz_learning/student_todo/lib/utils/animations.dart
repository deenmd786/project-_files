import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/constants.dart';

class AppAnimations {
  // Prevent instantiation
  AppAnimations._();

  static const Duration defaultDuration = AppConstants.normalAnim;
  static const Curve defaultCurve = Curves.easeInOut;
  
  // Fade animations
  static Widget fadeIn(Widget child, {Duration? duration, Duration? delay}) {
    return child.animate()
        .fadeIn(duration: duration ?? defaultDuration, delay: delay)
        .moveY(begin: 20, end: 0, duration: duration ?? defaultDuration, delay: delay); // moveY uses pixels, this is safe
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
          begin: 0.3, // 30% width
          end: 0,
          duration: duration ?? defaultDuration,
          delay: delay,
          curve: Curves.easeInOutCubic,
        );
  }
  
  static Widget slideFromBottom(Widget child, {Duration? duration, Duration? delay}) {
    return child.animate()
        .slideY(
          begin: 0.3, // 30% height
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
        .fadeIn(duration: AppConstants.normalAnim, delay: delay)
        .slideY(begin: 0.3, end: 0, duration: AppConstants.normalAnim, delay: delay); // CRITICAL FIX: Changed from 30 to 0.3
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
              begin: const Offset(0.1, 0.0), // 10% offset
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            )),
            child: child,
          ),
        );
      },
      transitionDuration: AppConstants.normalAnim,
    );
  }
  
  // Hero animation
  static Widget hero(Widget child, String tag) {
    return Hero(
      tag: tag,
      child: child,
      flightShuttleBuilder: (flightContext, animation, flightDirection, fromHeroContext, toHeroContext) {
        return FadeTransition(
          opacity: animation,
          child: toHeroContext.widget,
        );
      },
    );
  }
  
  // Bounce animation
  static Widget bounce(Widget child) {
    return child.animate(onPlay: (controller) => controller.repeat(reverse: true))
        .scale(
          begin: const Offset(1.0, 1.0),
          end: const Offset(1.1, 1.1),
          duration: 500.ms,
          curve: Curves.elasticOut,
        );
  }
  
  // Checkbox animation
  static Widget checkboxAnimation(Widget child) {
    return child.animate()
        .scale(
          begin: const Offset(0.0, 0.0),
          end: const Offset(1.0, 1.0),
          duration: 300.ms,
          curve: Curves.elasticOut,
        );
  }
  
  // Delete animation
  static Widget deleteAnimation(Widget child) {
    return child.animate()
        .fadeOut(duration: 300.ms)
        .slideX(end: 1.0, duration: 300.ms); // Slides 100% off screen
  }
}