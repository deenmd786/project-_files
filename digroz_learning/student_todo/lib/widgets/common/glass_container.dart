import 'dart:ui';
import 'package:flutter/material.dart';
import '../../config/constants.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double blur;
  final double opacity;
  final Color? backgroundColor;
  
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24.0,
    this.padding = const EdgeInsets.all(AppConstants.defaultPadding),
    this.margin = EdgeInsets.zero,
    this.blur = 15.0,
    this.opacity = 0.15, // Glass looks best with low opacity
    this.backgroundColor,
  });
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // DYNAMIC: Adapts the glass tint to light/dark mode if no color is provided
    final baseColor = backgroundColor ?? (isDark ? Colors.white : Colors.black);

    return Padding(
      padding: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: baseColor.withOpacity(opacity),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                // UX UPGRADE: Creates a highlight edge to simulate 3D glass thickness
                color: isDark ? Colors.white.withOpacity(0.15) : Colors.white.withOpacity(0.5),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 24,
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