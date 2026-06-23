import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../config/theme.dart';

class AnalogClockWidget extends StatefulWidget {
  final double size;
  
  const AnalogClockWidget({super.key, this.size = 200});
  
  @override
  State<AnalogClockWidget> createState() => _AnalogClockWidgetState();
}

class _AnalogClockWidgetState extends State<AnalogClockWidget> {
  late Timer _timer;
  DateTime _now = DateTime.now();
  
  @override
  void initState() {
    super.initState();
    // Run at 60fps (~16ms) to create a perfectly smooth, sweeping second hand
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }
  
  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppTheme.primaryGradient,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 30,
            spreadRadius: 5,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.2),
            blurRadius: 2,
            spreadRadius: 1,
            offset: const Offset(-1, -1),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _ClockPainter(_now, Theme.of(context).colorScheme),
        size: Size(widget.size, widget.size),
      ),
    );
  }
}

class _ClockPainter extends CustomPainter {
  final DateTime time;
  final ColorScheme colorScheme;
  
  _ClockPainter(this.time, this.colorScheme);
  
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    
    // --- Draw Rolex-style Date Window (at 3 o'clock) ---
    final dateBgRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(center.dx + radius * 0.5, center.dy), width: 28, height: 18),
      const Radius.circular(4),
    );
    canvas.drawRRect(dateBgRect, Paint()..color = Colors.white.withOpacity(0.15));
    canvas.drawRRect(dateBgRect, Paint()..color = Colors.white.withOpacity(0.3)..style = PaintingStyle.stroke..strokeWidth = 1);
    
    final textPainter = TextPainter(
      text: TextSpan(
        text: time.day.toString().padLeft(2, '0'),
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'Courier'),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(center.dx + radius * 0.5 - (textPainter.width / 2), center.dy - (textPainter.height / 2)));

    // --- Draw Outer Ring Markers ---
    final markerPaint = Paint()..color = Colors.white.withOpacity(0.8)..strokeWidth = 2..strokeCap = StrokeCap.round;
    final minorMarkerPaint = Paint()..color = Colors.white.withOpacity(0.3)..strokeWidth = 1..strokeCap = StrokeCap.round;
    
    for (int i = 0; i < 60; i++) {
      // Skip the 3 o'clock marker so it doesn't overlap our new date window!
      if (i == 15) continue; 
      
      final angle = (i * 6 - 90) * (pi / 180);
      final isMajor = i % 5 == 0;
      
      final markerLength = isMajor ? 12.0 : 6.0;
      final x1 = center.dx + (radius - 5) * cos(angle);
      final y1 = center.dy + (radius - 5) * sin(angle);
      final x2 = center.dx + (radius - 5 - markerLength) * cos(angle);
      final y2 = center.dy + (radius - 5 - markerLength) * sin(angle);
      
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), isMajor ? markerPaint : minorMarkerPaint);
    }
    
    // Smooth time calculations
    final secondsWithMs = time.second + (time.millisecond / 1000);
    final minutesWithSecs = time.minute + (time.second / 60);
    final hoursWithMins = (time.hour % 12) + (time.minute / 60);

    void drawShadow(Offset p1, Offset p2, double width) {
      canvas.drawLine(
        Offset(p1.dx, p1.dy + 4), 
        Offset(p2.dx, p2.dy + 4), 
        Paint()
          ..color = Colors.black.withOpacity(0.15)
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    
    // --- Draw Hands ---
    final hourAngle = (hoursWithMins * 30 - 90) * (pi / 180);
    final hourP2 = Offset(center.dx + (radius * 0.45) * cos(hourAngle), center.dy + (radius * 0.45) * sin(hourAngle));
    drawShadow(center, hourP2, 6);
    canvas.drawLine(center, hourP2, Paint()..color = Colors.white..strokeWidth = 6..strokeCap = StrokeCap.round);
    
    final minuteAngle = (minutesWithSecs * 6 - 90) * (pi / 180);
    final minuteP2 = Offset(center.dx + (radius * 0.65) * cos(minuteAngle), center.dy + (radius * 0.65) * sin(minuteAngle));
    drawShadow(center, minuteP2, 4);
    canvas.drawLine(center, minuteP2, Paint()..color = Colors.white..strokeWidth = 4..strokeCap = StrokeCap.round);
    
    final secondAngle = (secondsWithMs * 6 - 90) * (pi / 180);
    final secP1 = Offset(center.dx - (radius * 0.15) * cos(secondAngle), center.dy - (radius * 0.15) * sin(secondAngle));
    final secP2 = Offset(center.dx + (radius * 0.8) * cos(secondAngle), center.dy + (radius * 0.8) * sin(secondAngle));
    drawShadow(secP1, secP2, 2);
    canvas.drawLine(secP1, secP2, Paint()..color = Colors.redAccent.shade100..strokeWidth = 2..strokeCap = StrokeCap.round);
    
    // --- Center Dots ---
    canvas.drawCircle(center, 6, Paint()..color = Colors.white);
    canvas.drawCircle(center, 2, Paint()..color = Colors.redAccent.shade100);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true; 
}