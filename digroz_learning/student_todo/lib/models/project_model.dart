import 'package:flutter/material.dart';
import '../config/constants.dart';

class Project {
  final String id;
  String name;
  String description;
  Color color;
  IconData icon;
  DateTime? deadline;
  int taskCount;
  int completedTaskCount;
  bool isArchived;
  DateTime createdAt;
  DateTime updatedAt;
  
  Project({
    required this.id,
    required this.name,
    this.description = '',
    Color? color,
    IconData? icon,
    this.deadline,
    this.taskCount = 0,
    this.completedTaskCount = 0,
    this.isArchived = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : color = color ?? AppConstants.primaryColor,
        icon = icon ?? Icons.folder_rounded,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();
  
  double get completionPercentage {
    if (taskCount == 0) return 0.0;
    return completedTaskCount / taskCount;
  }
  
  bool get isOverdue {
    if (deadline == null) return false;
    return DateTime.now().isAfter(deadline!) && completionPercentage < 1.0;
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'color': color.toARGB32().toRadixString(16),
      'icon': icon.codePoint.toString(),
      'deadline': deadline?.toIso8601String(),
      'taskCount': taskCount,
      'completedTaskCount': completedTaskCount,
      'isArchived': isArchived ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
  
    factory Project.fromJson(Map<String, dynamic> json) {
    // 1. Safely extract and parse the icon string into an integer
    final iconCodeStr = json['icon'] ?? 'e2c7';
    final iconCode = int.tryParse(iconCodeStr) ?? 
                     int.tryParse(iconCodeStr.replaceFirst('0x', ''), radix: 16) ?? 
                     0xe2c7;

    return Project(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      color: Color(int.parse(json['color'] ?? 'FF6C63FF', radix: 16)),
      icon: IconData(
        // ignore: non_const_argument_for_const_parameter
        iconCode,
        fontFamily: 'MaterialIcons',
      ),
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
      taskCount: json['taskCount'] ?? 0,
      completedTaskCount: json['completedTaskCount'] ?? 0,
      isArchived: (json['isArchived'] ?? 0) == 1,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  
  Project copyWith({
    String? name,
    String? description,
    Color? color,
    IconData? icon,
    DateTime? deadline,
    int? taskCount,
    int? completedTaskCount,
    bool? isArchived,
  }) {
    return Project(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      deadline: deadline ?? this.deadline,
      taskCount: taskCount ?? this.taskCount,
      completedTaskCount: completedTaskCount ?? this.completedTaskCount,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}