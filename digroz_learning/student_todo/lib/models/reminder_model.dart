class Reminder {
  final String id;
  final String taskId;
  DateTime reminderDate;
  bool isEnabled;
  String notificationType; // 'once', 'daily', 'weekly', 'custom'
  int? customIntervalMinutes;
  DateTime createdAt;
  
  Reminder({
    required this.id,
    required this.taskId,
    required this.reminderDate,
    this.isEnabled = true,
    this.notificationType = 'once',
    this.customIntervalMinutes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskId': taskId,
      'reminderDate': reminderDate.toIso8601String(),
      'isEnabled': isEnabled ? 1 : 0,
      'notificationType': notificationType,
      'customIntervalMinutes': customIntervalMinutes,
      'createdAt': createdAt.toIso8601String(),
    };
  }
  
  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'],
      taskId: json['taskId'],
      reminderDate: DateTime.parse(json['reminderDate']),
      isEnabled: (json['isEnabled'] ?? 1) == 1,
      notificationType: json['notificationType'] ?? 'once',
      customIntervalMinutes: json['customIntervalMinutes'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}