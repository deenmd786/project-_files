  import 'dart:convert'; // Required for JSON encoding/decoding
  import 'package:flutter/material.dart';
  import '../config/constants.dart';

  class Task {
    final String id;
    String title;
    String description;
    bool isCompleted;
    String priority; // 'Low', 'Medium', 'High'
    DateTime? dueDate;
    DateTime? reminderDate;
    String categoryId;
    String projectId;
    List<Subtask> subtasks;
    List<String> tags;
    bool isPinned;
    bool isRepeating;
    String repeatType;
    DateTime createdAt;
    DateTime updatedAt;
    DateTime? completedAt;
    int order;

    Task({
      required this.id,
      this.title = '',
      this.description = '',
      this.isCompleted = false,
      this.priority = 'Low',
      this.repeatType = 'Never',
      this.dueDate,
      this.reminderDate,
      this.categoryId = '',
      this.projectId = '',
      this.subtasks = const [],
      this.tags = const [],
      this.isPinned = false,
      this.isRepeating = false,
      DateTime? createdAt,
      DateTime? updatedAt,
      this.completedAt,
      this.order = 0,
    })  : createdAt = createdAt ?? DateTime.now(),
          updatedAt = updatedAt ?? DateTime.now();

    Map<String, dynamic> toJson() {
      return {
        'id': id,
        'title': title,
        'description': description,
        'isCompleted': isCompleted ? 1 : 0,
        'priority': priority,
        'dueDate': dueDate?.toIso8601String(),
        'reminderDate': reminderDate?.toIso8601String(),
        'categoryId': categoryId,
        'projectId': projectId,
        // Encode lists to JSON Strings so SQLite doesn't crash
        'subtasks': jsonEncode(subtasks.map((s) => s.toJson()).toList()),
        'tags': tags.join(','),
        'isPinned': isPinned ? 1 : 0,
        'isRepeating': isRepeating ? 1 : 0,
        'repeatType': repeatType,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'order': order,
      };
    }

    // --- ADDED HELPER TO PREVENT BYTE-ARRAY CRASHES ---
    static String _parseDbString(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      // If SQLite returned a BLOB (byte array), safely decode it to a String
      if (value is List<int>) return utf8.decode(value); 
      return value.toString();
    }

    factory Task.fromJson(Map<String, dynamic> json) {
      // 1. Safely extract strings using our helper
      String subtasksJson = _parseDbString(json['subtasks']);
      String tagsJson = _parseDbString(json['tags']);

      return Task(
        id: json['id'],
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        isCompleted: (json['isCompleted'] ?? 0) == 1,
        priority: json['priority'] ?? AppConstants.priorities.first,
        dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
        reminderDate: json['reminderDate'] != null
            ? DateTime.parse(json['reminderDate'])
            : null,
        categoryId: json['categoryId'] ?? '',
        projectId: json['projectId'] ?? '',
        
        // 2. Safely decode the strings back into lists
        subtasks: subtasksJson.isNotEmpty
            ? (jsonDecode(subtasksJson) as List)
                .map((s) => Subtask.fromJson(s as Map<String, dynamic>))
                .toList()
            : [],
        tags: tagsJson.isNotEmpty
            ? tagsJson.split(',').where((t) => t.isNotEmpty).toList()
            : [],
            
        isPinned: (json['isPinned'] ?? 0) == 1,
        isRepeating: (json['isRepeating'] ?? 0) == 1,
        repeatType: json['repeatType'] ?? AppConstants.repeatOptions.first,
        createdAt:
            DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
        updatedAt:
            DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'])
            : null,
        order: json['order'] ?? 0,
      );
    }

    Task copyWith({
      String? title,
      String? description,
      bool? isCompleted,
      String? priority,
      DateTime? dueDate,
      DateTime? reminderDate,
      String? categoryId,
      String? projectId,
      List<Subtask>? subtasks,
      List<String>? tags,
      bool? isPinned,
      bool? isRepeating,
      String? repeatType,
      DateTime? completedAt,
      int? order,
    }) {
      return Task(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        isCompleted: isCompleted ?? this.isCompleted,
        priority: priority ?? this.priority,
        dueDate: dueDate ?? this.dueDate,
        reminderDate: reminderDate ?? this.reminderDate,
        categoryId: categoryId ?? this.categoryId,
        projectId: projectId ?? this.projectId,
        subtasks: subtasks ?? this.subtasks,
        tags: tags ?? this.tags,
        isPinned: isPinned ?? this.isPinned,
        isRepeating: isRepeating ?? this.isRepeating,
        repeatType: repeatType ?? this.repeatType,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        completedAt: completedAt ?? this.completedAt,
        order: order ?? this.order,
      );
    }

    double get completionPercentage {
      if (subtasks.isEmpty) return isCompleted ? 1.0 : 0.0;
      final completed = subtasks.where((s) => s.isCompleted).length;
      return completed / subtasks.length;
    }

    bool get isOverdue {
      if (dueDate == null || isCompleted) return false;
      return DateTime.now().isAfter(dueDate!);
    }

    bool get isDueToday {
      if (dueDate == null) return false;
      final now = DateTime.now();
      return dueDate!.year == now.year &&
          dueDate!.month == now.month &&
          dueDate!.day == now.day;
    }

    bool get isDueTomorrow {
      if (dueDate == null) return false;
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      return dueDate!.year == tomorrow.year &&
          dueDate!.month == tomorrow.month &&
          dueDate!.day == tomorrow.day;
    }

    Color get priorityColor {
      switch (priority.toLowerCase()) {
        case 'high':
          return AppConstants.highPriority;
        case 'medium':
          return AppConstants.mediumPriority;
        case 'low':
          return AppConstants.lowPriority;
        default:
          return AppConstants.lowPriority;
      }
    }
  }

  class Subtask {
    final String id;
    String title;
    bool isCompleted;
    DateTime createdAt;

    Subtask({
      required this.id,
      this.title = '',
      this.isCompleted = false,
      DateTime? createdAt,
    }) : createdAt = createdAt ?? DateTime.now();

    Map<String, dynamic> toJson() {
      return {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
      };
    }

    factory Subtask.fromJson(Map<String, dynamic> json) {
      return Subtask(
        id: json['id'],
        title: json['title'] ?? '',
        isCompleted: json['isCompleted'] ?? false,
        createdAt:
            DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      );
    }
  }