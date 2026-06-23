import 'dart:ui';
import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double blur;
  final double opacity;
  final Color? backgroundColor;
  final Gradient? gradient;
  
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24.0,
    this.padding = const EdgeInsets.all(20),
    this.margin = EdgeInsets.zero,
    this.blur = 16.0, // Reduced slightly for a cleaner frosted look
    this.opacity = 0.2, // Lower opacity looks better with real blur
    this.backgroundColor,
    this.gradient,
  });
  
  @override
  Widget build(BuildContext context) {
    final baseColor = backgroundColor ?? Theme.of(context).colorScheme.surface;

    return Padding(
      padding: margin,
      // 1. ClipRRect ensures the blur doesn't bleed outside the rounded corners
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        // 2. BackdropFilter applies the actual physical blur to the background!
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: gradient ??
                  LinearGradient(
                    colors: [
                      baseColor.withOpacity(opacity + 0.1),
                      baseColor.withOpacity(opacity - 0.1 > 0 ? opacity - 0.1 : 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
              // Crisp, thin white border creates the "glass edge" highlight
              border: Border.all(
                color: Colors.white.withOpacity(0.25),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}