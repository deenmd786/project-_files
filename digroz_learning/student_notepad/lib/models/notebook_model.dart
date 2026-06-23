import 'package:flutter/material.dart';

class Notebook {
  final String id;
  String name;
  String description;
  Color color;
  IconData icon;
  DateTime createdAt;
  int noteCount;
  bool isDefault;
  
  Notebook({
    required this.id,
    required this.name,
    this.description = '',
    this.color = Colors.blue,
    this.icon = Icons.book_rounded,
    DateTime? createdAt,
    this.noteCount = 0,
    this.isDefault = false,
  }) : createdAt = createdAt ?? DateTime.now();
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'color': color.value.toRadixString(16),
      'icon': icon.codePoint.toString(),
      'createdAt': createdAt.toIso8601String(),
      'noteCount': noteCount,
      'isDefault': isDefault ? 1 : 0,
    };
  }
  
  factory Notebook.fromJson(Map<String, dynamic> json) {
    return Notebook(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      color: Color(int.parse(json['color'] ?? 'FF2196F3', radix: 16)),
      icon: IconData(
        int.parse(json['icon'] ?? '0xe2c7'),
        fontFamily: 'MaterialIcons',
      ),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      noteCount: json['noteCount'] ?? 0,
      isDefault: (json['isDefault'] ?? 0) == 1,
    );
  }
  
  Notebook copyWith({
    String? name,
    String? description,
    Color? color,
    IconData? icon,
    int? noteCount,
  }) {
    return Notebook(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      createdAt: createdAt,
      noteCount: noteCount ?? this.noteCount,
      isDefault: isDefault,
    );
  }
}