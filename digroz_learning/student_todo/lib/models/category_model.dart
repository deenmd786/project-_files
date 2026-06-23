import 'package:flutter/material.dart';
import '../config/constants.dart';

class Category {
  final String id;
  String name;
  Color color;
  IconData icon;
  int taskCount;
  DateTime createdAt;
  
  Category({
    required this.id,
    required this.name,
    Color? color,
    IconData? icon,
    this.taskCount = 0,
    DateTime? createdAt,
  })  : color = color ?? AppConstants.categoryColors.first,
        icon = icon ?? AppConstants.categoryIcons.first,
        createdAt = createdAt ?? DateTime.now();
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color.toARGB32().toRadixString(16),
      'icon': icon.codePoint.toString(),
      'taskCount': taskCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }
  
      factory Category.fromJson(Map<String, dynamic> json) {
    final iconCodeStr = json['icon'] ?? 'e80c';
    final iconCode = int.tryParse(iconCodeStr) ?? 
                     int.tryParse(iconCodeStr.replaceFirst('0x', ''), radix: 16) ?? 
                     0xe80c;

    return Category(
      id: json['id'],
      name: json['name'],
      color: Color(int.parse(json['color'] ?? 'FF6C63FF', radix: 16)),
      icon: IconData(
        // ignore: non_const_argument_for_const_parameter
        iconCode,
        fontFamily: 'MaterialIcons',
      ),
      taskCount: json['taskCount'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }


  
  Category copyWith({
    String? name,
    Color? color,
    IconData? icon,
    int? taskCount,
  }) {
    return Category(
      id: id,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      taskCount: taskCount ?? this.taskCount,
      createdAt: createdAt,
    );
  }
}