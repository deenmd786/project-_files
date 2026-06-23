import 'package:flutter/services.dart';

class HapticService {
  static bool _isEnabled = true;
  
  static void setEnabled(bool enabled) {
    _isEnabled = enabled;
  }
  
  static void lightImpact() {
    if (_isEnabled) {
      HapticFeedback.lightImpact();
    }
  }
  
  static void mediumImpact() {
    if (_isEnabled) {
      HapticFeedback.mediumImpact();
    }
  }
  
  static void heavyImpact() {
    if (_isEnabled) {
      HapticFeedback.heavyImpact();
    }
  }
  
  static void selectionClick() {
    if (_isEnabled) {
      HapticFeedback.selectionClick();
    }
  }
  
  static void vibrate() {
    if (_isEnabled) {
      HapticFeedback.vibrate();
    }
  }
  
  static void success() {
    if (_isEnabled) {
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 100), () {
        HapticFeedback.lightImpact();
      });
    }
  }
  
  static void error() {
    if (_isEnabled) {
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 50), () {
        HapticFeedback.heavyImpact();
      });
    }
  }
}