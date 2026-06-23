import 'package:flutter/material.dart';

class Tag {
  final String id;
  String name;
  Color color;
  int noteCount;
  
  Tag({
    required this.id,
    required this.name,
    this.color = Colors.blue,
    this.noteCount = 0,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color.value.toRadixString(16),
      'noteCount': noteCount,
    };
  }
  
  factory Tag.fromJson(Map<String, dynamic> json) {
    return Tag(
      id: json['id'],
      name: json['name'],
      color: Color(int.parse(json['color'] ?? 'FF2196F3', radix: 16)),
      noteCount: json['noteCount'] ?? 0,
    );
  }
}