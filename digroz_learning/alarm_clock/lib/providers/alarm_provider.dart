import 'dart:async';
import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';
import '../models/alarm_model.dart';
import '../services/alarm_service.dart';
import '../services/vibration_service.dart';
import '../config/constants.dart';
import '../config/routes.dart';

class AlarmProvider extends ChangeNotifier {
  final AlarmService _alarmService = AlarmService.instance;
  final VibrationService _vibrationService = VibrationService.instance;
  
  List<AlarmModel> _alarms = [];
  int? _activeAlarmId; 
  StreamSubscription<AlarmSettings>? _ringSubscription;
  bool _isLoading = false;
  
  List<AlarmModel> get alarms => _alarms;
  int? get activeAlarmId => _activeAlarmId;
  bool get isLoading => _isLoading;
  bool get hasActiveAlarm => _activeAlarmId != null;
  
  List<AlarmModel> get enabledAlarms => 
      _alarms.where((a) => a.isEnabled).toList();
  
  int get activeAlarmsCount => 
      _alarms.where((a) => a.isEnabled).length;
  
  AlarmProvider() {
    _loadAlarms();
    _listenToAlarms();
  }
  
  @override
  void dispose() {
    _ringSubscription?.cancel();
    super.dispose();
  }

  void _listenToAlarms() {
    _ringSubscription = Alarm.ringStream.stream.listen((alarmSettings) {
      _activeAlarmId = alarmSettings.id;
      
      final realId = alarmSettings.id >= 50000 ? alarmSettings.id - 50000 : alarmSettings.id;
      final alarm = getAlarmById(realId);
      
      if (alarm != null) {
        if (alarm.isVibrationEnabled) {
          _vibrationService.startVibrating();
        }
      }
      
      notifyListeners();

      AppRoutes.navigatorKey.currentState?.pushNamed(
        AppRoutes.alarmDismiss,
        arguments: realId,
      );
    });
  }
  
  Future<void> _loadAlarms() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _alarms = await _alarmService.getAllAlarms();
      _sortAlarms();
      _checkColdBootRinging();
    } catch (e) {
      debugPrint('Error loading alarms: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _checkColdBootRinging() async {
    await Future.delayed(const Duration(milliseconds: 800));
    
    for (final alarm in _alarms) {
      final bool isMainRinging = await Alarm.isRinging(alarm.id);
      final bool isSnoozeRinging = await Alarm.isRinging(alarm.id + 50000);

      if (isMainRinging || isSnoozeRinging) {
        _activeAlarmId = alarm.id;
        
        if (alarm.isVibrationEnabled) {
          _vibrationService.startVibrating();
        }
        
        AppRoutes.navigatorKey.currentState?.pushNamed(
          AppRoutes.alarmDismiss,
          arguments: alarm.id,
        );
        return; 
      }
    }
  }
  
  void _sortAlarms() {
    _alarms.sort((a, b) {
      if (a.hour != b.hour) return a.hour.compareTo(b.hour);
      return a.minute.compareTo(b.minute);
    });
  }
  
  Future<AlarmModel> createAlarm({
    required int hour,
    required int minute,
    List<int> repeatDays = const [1, 2, 3, 4, 5, 6, 7], 
    String soundPath = 'default_alarm.mp3',
    String soundName = 'Standard Default',
    double volume = 0.8,
    bool isVibrationEnabled = true,
    bool isSnoozeEnabled = true,
    int snoozeMinutes = 5,
    String challengeType = 'Math Problems',
    String challengeDifficulty = 'Medium',
    bool isGradualVolume = false,
    String label = '',
  }) async {
    
    final int newId = DateTime.now().millisecondsSinceEpoch % 10000;

    final alarm = AlarmModel(
      id: newId, 
      hour: hour,
      minute: minute,
      repeatDays: repeatDays,
      soundPath: soundPath,
      soundName: soundName,
      volume: volume,
      isVibrationEnabled: isVibrationEnabled,
      isSnoozeEnabled: isSnoozeEnabled,
      snoozeMinutes: snoozeMinutes,
      challengeType: challengeType,
      challengeDifficulty: challengeDifficulty,
      isGradualVolume: isGradualVolume,
      label: label,
      snoozeCount: 0,
      isEnabled: true, 
    );
    
    await _alarmService.saveAlarm(alarm);
    _alarms.add(alarm);
    _sortAlarms();
    
    await _scheduleNativeAlarm(alarm);
    
    notifyListeners();
    return alarm;
  }

  Future<void> addAlarm(AlarmModel alarm) async {
    if (!_alarms.any((a) => a.id == alarm.id)) {
      await _alarmService.saveAlarm(alarm);
      _alarms.add(alarm);
      _sortAlarms();
      
      if (alarm.isEnabled) {
        await _scheduleNativeAlarm(alarm);
      }
      notifyListeners();
    }
  }
  
  Future<void> updateAlarm(AlarmModel alarm) async {
    await _alarmService.saveAlarm(alarm);
    final index = _alarms.indexWhere((a) => a.id == alarm.id);
    if (index != -1) {
      _alarms[index] = alarm;
      _sortAlarms();
      
      if (alarm.isEnabled) {
        await _scheduleNativeAlarm(alarm);
      } else {
        await Alarm.stop(alarm.id);
        await Alarm.stop(alarm.id + 50000); 
      }
      notifyListeners();
    }
  }
  
  Future<void> deleteAlarm(int id) async {
    if (_activeAlarmId == id || _activeAlarmId == id + 50000) {
      _stopAlarmEffects();
      _activeAlarmId = null;
    }
    
    await Alarm.stop(id); 
    await Alarm.stop(id + 50000); 
    await _alarmService.deleteAlarm(id);
    _alarms.removeWhere((a) => a.id == id);
    notifyListeners();
  }
  
  Future<void> toggleAlarm(int id) async {
    final alarm = _alarms.firstWhere((a) => a.id == id);
    alarm.isEnabled = !alarm.isEnabled;
    
    if (alarm.isEnabled) {
      alarm.snoozeCount = 0;
      await _scheduleNativeAlarm(alarm);
    } else {
      await Alarm.stop(alarm.id);
      await Alarm.stop(alarm.id + 50000); 
    }
    
    await _alarmService.saveAlarm(alarm);
    notifyListeners();
  }
  
  Future<void> _scheduleNativeAlarm(AlarmModel alarm) async {
    final alarmTime = alarm.nextAlarmTime;
    
    final bool isCustomSound = alarm.soundPath.contains('/');
    final String audioPath = isCustomSound ? alarm.soundPath : 'assets/sounds/${alarm.soundPath}';
    
    // 🔴 The alarm package handles the notification internally here!
    final alarmSettings = AlarmSettings(
      id: alarm.id,
      dateTime: alarmTime,
      assetAudioPath: audioPath, 
      loopAudio: true,
      vibrate: alarm.isVibrationEnabled,
      volume: alarm.volume,
      fadeDuration: alarm.isGradualVolume ? 30.0 : 0.0,
      notificationSettings: NotificationSettings(
        title: 'Alarm: ${alarm.label.isNotEmpty ? alarm.label : "Wake Up!"}',
        body: 'Tap to complete your challenge and dismiss the alarm.',
      ),
    );
    
    await Alarm.set(alarmSettings: alarmSettings);
  }

  void snoozeAlarm(int id) async {
    final realId = id >= 50000 ? id - 50000 : id;
    final alarm = _alarms.firstWhere((a) => a.id == realId);
    
    if (!alarm.isSnoozeEnabled || alarm.snoozeCount >= AppConstants.maxSnoozeCount) return;
    
    alarm.snoozeCount++;
    final snoozeTime = DateTime.now().add(Duration(minutes: alarm.snoozeMinutes));
    
    final snoozeId = alarm.id + 50000; 
    
    final bool isCustomSound = alarm.soundPath.contains('/');
    final String audioPath = isCustomSound ? alarm.soundPath : 'assets/sounds/${alarm.soundPath}';
    
    final snoozeSettings = AlarmSettings(
      id: snoozeId, 
      dateTime: snoozeTime,
      assetAudioPath: audioPath,
      loopAudio: true,
      vibrate: alarm.isVibrationEnabled,
      volume: alarm.volume,
      notificationSettings: NotificationSettings(
        title: 'Snooze: ${alarm.label}',
        body: 'Tap to wake up.',
      ),
    );
    
    await Alarm.stop(alarm.id); 
    await Alarm.set(alarmSettings: snoozeSettings); 
    
    _stopAlarmEffects();
    _activeAlarmId = null;
    notifyListeners();
  }
  
  void dismissAlarm(int id) async {
    final realId = id >= 50000 ? id - 50000 : id;
    final alarm = _alarms.firstWhere((a) => a.id == realId, orElse: () => _alarms.first);
    
    alarm.snoozeCount = 0;
    alarm.lastTriggered = DateTime.now();
    
    await Alarm.stop(realId); 
    await Alarm.stop(realId + 50000); 
    _stopAlarmEffects();
    
    _activeAlarmId = null;
    
    if (alarm.repeatDays.isNotEmpty) {
       await _scheduleNativeAlarm(alarm);
    } else {
       alarm.isEnabled = false; 
    }
    
    await _alarmService.saveAlarm(alarm);
    notifyListeners();
  }
  
  void _stopAlarmEffects() {
    _vibrationService.stopVibrating();
  }
  
  AlarmModel? getAlarmById(int id) {
    try {
      final realId = id >= 50000 ? id - 50000 : id;
      return _alarms.firstWhere((a) => a.id == realId);
    } catch (e) {
      return null;
    }
  }
  
  AlarmModel? get activeAlarm {
    if (_activeAlarmId == null) return null;
    return getAlarmById(_activeAlarmId!);
  }

  Future<void> refreshAlarms() async {
    await _loadAlarms();
  }
}