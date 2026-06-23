import 'dart:async';
import 'package:flutter/services.dart';

class VibrationService {
  static final VibrationService instance = VibrationService._internal();
  factory VibrationService() => instance;
  VibrationService._internal();
  
  Timer? _vibrationTimer;
  bool _isVibrating = false;
  
  bool get isVibrating => _isVibrating;
  
  Future<void> startVibrating() async {
    if (_isVibrating) return;
    
    _isVibrating = true;
    
    // Pattern: vibrate 1s, pause 0.5s, repeat
    _vibrationTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 100), () {
        HapticFeedback.heavyImpact();
      });
    });
  }
  
  Future<void> stopVibrating() async {
    _vibrationTimer?.cancel();
    _vibrationTimer = null;
    _isVibrating = false;
  }
  
  void quickVibrate() {
    HapticFeedback.mediumImpact();
  }
  
  void successVibrate() {
    HapticFeedback.lightImpact();
  }
  
  void errorVibrate() {
    HapticFeedback.heavyImpact();
  }
}