import 'package:flutter/material.dart';

class AnimatedGradient extends StatefulWidget {
  final Widget child;
  final List<Color> colors;
  final Duration duration;
  final bool animate;
  
  const AnimatedGradient({
    super.key,
    required this.child,
    this.colors = const [
      Color(0xFFFF416C),
      Color(0xFFFF4B2B),
      Color(0xFFFF6B6B),
    ],
    // Increased default duration. 10+ seconds creates a premium "ambient" feel.
    this.duration = const Duration(seconds: 12), 
    this.animate = true,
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
    );
    
    if (widget.animate) {
      _controller.repeat();
    }
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  void didUpdateWidget(AnimatedGradient oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate != oldWidget.animate) {
      if (widget.animate) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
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
              // Animating the alignment creates a much smoother "breathing" effect 
              // than rotating the gradient in a circle.
              begin: AlignmentTween(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).evaluate(AlwaysStoppedAnimation(_controller.value)),
              end: AlignmentTween(
                begin: Alignment.bottomRight,
                end: Alignment.topLeft,
              ).evaluate(AlwaysStoppedAnimation(_controller.value)),
              transform: GradientRotation(_controller.value * 2 * 3.14159),
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}