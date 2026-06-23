import "../config/constants.dart";
import 'package:hive/hive.dart';

part 'alarm_model.g.dart';

@HiveType(typeId: 32)
class AlarmModel {
  @HiveField(0)
  final int id; 
  
  @HiveField(1)
  int hour;
  
  @HiveField(2)
  int minute;
  
  @HiveField(3)
  bool isEnabled;
  
  @HiveField(4)
  List<int> repeatDays; // 1=Mon, 7=Sun
  
  @HiveField(5)
  String soundPath;
  
  @HiveField(6)
  String soundName;
  
  @HiveField(7)
  double volume;
  
  @HiveField(8)
  bool isVibrationEnabled;
  
  @HiveField(9)
  bool isSnoozeEnabled;
  
  @HiveField(10)
  int snoozeMinutes;
  
  @HiveField(11)
  int snoozeCount;
  
  @HiveField(12)
  String challengeType;
  
  @HiveField(13)
  String challengeDifficulty;
  
  @HiveField(14)
  bool isGradualVolume;
  
  @HiveField(15)
  String label;
  
  @HiveField(16)
  DateTime createdAt;
  
  @HiveField(17)
  DateTime? lastTriggered;
  
  AlarmModel({
    required this.id, 
    required this.hour,
    required this.minute,
    this.isEnabled = true,
    this.repeatDays = const [],
    this.soundPath = 'default_alarm.mp3',
    this.soundName = 'Standard Default', // 🔴 MATCHES YOUR NEW LIST
    this.volume = 0.8,
    this.isVibrationEnabled = true,
    this.isSnoozeEnabled = true,
    this.snoozeMinutes = 5,
    this.snoozeCount = 0,
    this.challengeType = 'Math Problems',
    this.challengeDifficulty = 'Medium',
    this.isGradualVolume = false,
    this.label = '',
    DateTime? createdAt,
    this.lastTriggered,
  }) : createdAt = createdAt ?? DateTime.now();
  
  String get timeString {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
  
  String get period => hour < 12 ? 'AM' : 'PM';
  
  int get hour12 => hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
  
  String get timeString12 {
    final h = hour12.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m $period';
  }
  
  String get repeatDaysString {
    if (repeatDays.isEmpty) return 'Once';
    if (repeatDays.length == 7) return 'Every day';
    if (repeatDays.length == 5 && 
        repeatDays.contains(1) && 
        repeatDays.contains(2) && 
        repeatDays.contains(3) && 
        repeatDays.contains(4) && 
        repeatDays.contains(5)) {
      return 'Weekdays';
    }
    if (repeatDays.length == 2 && 
        repeatDays.contains(6) && 
        repeatDays.contains(7)) {
      return 'Weekends';
    }
    return repeatDays.map((d) => AppConstants.weekDays[d]).join(', ');
  }
  
  DateTime get nextAlarmTime {
    final now = DateTime.now();
    var nextDate = DateTime(now.year, now.month, now.day, hour, minute);
    
    if (nextDate.isBefore(now)) {
      nextDate = nextDate.add(const Duration(days: 1));
    }
    
    if (repeatDays.isEmpty) {
      return nextDate;
    }
    
    // Find next matching day
    for (int i = 0; i < 7; i++) {
      final checkDate = now.add(Duration(days: i));
      final dayOfWeek = checkDate.weekday;
      if (repeatDays.contains(dayOfWeek)) {
        final candidate = DateTime(
          checkDate.year,
          checkDate.month,
          checkDate.day,
          hour,
          minute,
        );
        if (candidate.isAfter(now)) {
          return candidate;
        }
      }
    }
    
    return nextDate;
  }
  
  // 🔴 POLISHED: Cleaner formatting for the UI SnackBar
  String get timeUntilAlarm {
    final next = nextAlarmTime;
    final diff = next.difference(DateTime.now());
    
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final minutes = diff.inMinutes % 60;
    
    if (days > 0) {
      return '${days}d ${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m';
    } else {
      return 'less than a minute';
    }
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hour': hour,
      'minute': minute,
      'isEnabled': isEnabled ? 1 : 0,
      'repeatDays': repeatDays.join(','),
      'soundPath': soundPath,
      'soundName': soundName,
      'volume': volume,
      'isVibrationEnabled': isVibrationEnabled ? 1 : 0,
      'isSnoozeEnabled': isSnoozeEnabled ? 1 : 0,
      'snoozeMinutes': snoozeMinutes,
      'snoozeCount': snoozeCount,
      'challengeType': challengeType,
      'challengeDifficulty': challengeDifficulty,
      'isGradualVolume': isGradualVolume ? 1 : 0,
      'label': label,
      'createdAt': createdAt.toIso8601String(),
      'lastTriggered': lastTriggered?.toIso8601String(),
    };
  }
  
  factory AlarmModel.fromJson(Map<String, dynamic> json) {
    return AlarmModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? DateTime.now().millisecondsSinceEpoch % 100000,
      hour: json['hour'] ?? 7,
      minute: json['minute'] ?? 0,
      isEnabled: (json['isEnabled'] ?? 1) == 1,
      repeatDays: (json['repeatDays'] as String?)?.split(',').where((d) => d.isNotEmpty).map(int.parse).toList() ?? [],
      soundPath: json['soundPath'] ?? 'default_alarm.mp3',
      soundName: json['soundName'] ?? 'Standard Default', // 🔴 MATCHES YOUR NEW LIST
      volume: (json['volume'] ?? 0.8).toDouble(),
      isVibrationEnabled: (json['isVibrationEnabled'] ?? 1) == 1,
      isSnoozeEnabled: (json['isSnoozeEnabled'] ?? 1) == 1,
      snoozeMinutes: json['snoozeMinutes'] ?? 5,
      snoozeCount: json['snoozeCount'] ?? 0,
      challengeType: json['challengeType'] ?? 'Math Problems',
      challengeDifficulty: json['challengeDifficulty'] ?? 'Medium',
      isGradualVolume: (json['isGradualVolume'] ?? 0) == 1,
      label: json['label'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      lastTriggered: json['lastTriggered'] != null ? DateTime.parse(json['lastTriggered']) : null,
    );
  }
  
  AlarmModel copyWith({
    int? id, 
    int? hour,
    int? minute,
    bool? isEnabled,
    List<int>? repeatDays,
    String? soundPath,
    String? soundName,
    double? volume,
    bool? isVibrationEnabled,
    bool? isSnoozeEnabled,
    int? snoozeMinutes,
    int? snoozeCount,
    String? challengeType,
    String? challengeDifficulty,
    bool? isGradualVolume,
    String? label,
  }) {
    return AlarmModel(
      id: id ?? this.id, 
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isEnabled: isEnabled ?? this.isEnabled,
      repeatDays: repeatDays ?? this.repeatDays,
      soundPath: soundPath ?? this.soundPath,
      soundName: soundName ?? this.soundName,
      volume: volume ?? this.volume,
      isVibrationEnabled: isVibrationEnabled ?? this.isVibrationEnabled,
      isSnoozeEnabled: isSnoozeEnabled ?? this.isSnoozeEnabled,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      snoozeCount: snoozeCount ?? this.snoozeCount,
      challengeType: challengeType ?? this.challengeType,
      challengeDifficulty: challengeDifficulty ?? this.challengeDifficulty,
      isGradualVolume: isGradualVolume ?? this.isGradualVolume,
      label: label ?? this.label,
      createdAt: createdAt,
      lastTriggered: lastTriggered,
    );
  }
}