import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';

class AudioService {
  static final AudioService instance = AudioService._internal();
  factory AudioService() => instance;
  AudioService._internal();
  
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  double _volume = 0.8;
  Timer? _gradualTimer;
  
  bool get isPlaying => _isPlaying;
  
  Future<void> initialize() async {
    _player.onPlayerComplete.listen((_) {
      _isPlaying = false;
    });
  }
  
  Future<void> playAlarm(String soundPath, double volume, bool gradual) async {
    try {
      _volume = volume;
      
      if (gradual) {
        await _playGradualAlarm(soundPath);
      } else {
        await _player.setVolume(volume);
        await _player.play(AssetSource('sounds/$soundPath'));
        _isPlaying = true;
      }
    } catch (e) {
      debugPrint('Error playing alarm: $e');
    }
  }
  
  Future<void> _playGradualAlarm(String soundPath) async {
    double currentVolume = 0.1;
    await _player.setVolume(currentVolume);
    await _player.play(AssetSource('sounds/$soundPath'));
    _isPlaying = true;
    
    _gradualTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      currentVolume += 0.15;
      if (currentVolume >= _volume) {
        currentVolume = _volume;
        timer.cancel();
      }
      _player.setVolume(currentVolume);
    });
  }
  
  Future<void> stopAlarm() async {
    _gradualTimer?.cancel();
    await _player.stop();
    _isPlaying = false;
  }
  
  Future<void> setVolume(double volume) async {
    _volume = volume;
    await _player.setVolume(volume);
  }
  
  Future<void> previewSound(String soundPath) async {
    try {
      await _player.setVolume(0.5);
      await _player.play(AssetSource('sounds/$soundPath'));
    } catch (e) {
      debugPrint('Error previewing sound: $e');
    }
  }
  
  void dispose() {
    _gradualTimer?.cancel();
    _player.dispose();
  }
}