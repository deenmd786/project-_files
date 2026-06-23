import 'package:flutter/material.dart';
import 'dart:math' as math;

class AnimatedGradient extends StatefulWidget {
  final Widget child;
  final List<Color> colors;
  final Duration duration;
  
  const AnimatedGradient({
    super.key,
    required this.child,
    this.colors = const [
      Color(0xFF6C63FF),
      Color(0xFF00BCD4),
      Color(0xFFFF6B6B),
    ],
    this.duration = const Duration(seconds: 3),
  });
  
  @override
  State<AnimatedGradient> createState() => _AnimatedGradientState();
}

class _AnimatedGradientState extends State<AnimatedGradient> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              transform: GradientRotation(_controller.value * 2 * math.pi),
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}