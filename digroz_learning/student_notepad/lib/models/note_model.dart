import 'package:flutter/material.dart';

class Note {
  String id;
  String title;
  String content;
  String notebookId;
  List<String> tags;
  Color color;
  DateTime createdAt;
  DateTime updatedAt;
  bool isPinned;
  bool isArchived;
  bool isFavorite;
  List<String> attachments;
  
  Note({
    required this.id,
    this.title = '',
    this.content = '',
    this.notebookId = '',
    this.tags = const [],
    this.color = Colors.white,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isPinned = false,
    this.isArchived = false,
    this.isFavorite = false,
    this.attachments = const [],
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'notebookId': notebookId,
      'tags': tags.join(','),
      'color': color.value.toRadixString(16),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned ? 1 : 0,
      'isArchived': isArchived ? 1 : 0,
      'isFavorite': isFavorite ? 1 : 0,
      'attachments': attachments.join(','),
    };
  }
  
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      notebookId: json['notebookId'] ?? '',
      tags: (json['tags'] as String?)?.split(',').where((t) => t.isNotEmpty).toList() ?? [],
      color: Color(int.parse(json['color'] ?? 'FFFFFFFF', radix: 16)),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      isPinned: (json['isPinned'] ?? 0) == 1,
      isArchived: (json['isArchived'] ?? 0) == 1,
      isFavorite: (json['isFavorite'] ?? 0) == 1,
      attachments: (json['attachments'] as String?)?.split(',').where((a) => a.isNotEmpty).toList() ?? [],
    );
  }
  
  Note copyWith({
    String? title,
    String? content,
    String? notebookId,
    List<String>? tags,
    Color? color,
    DateTime? updatedAt,
    bool? isPinned,
    bool? isArchived,
    bool? isFavorite,
    List<String>? attachments,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      notebookId: notebookId ?? this.notebookId,
      tags: tags ?? this.tags,
      color: color ?? this.color,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      isFavorite: isFavorite ?? this.isFavorite,
      attachments: attachments ?? this.attachments,
    );
  }
  
  String get preview {
    if (content.isEmpty) return 'No content';
    return content.length > 100 ? '${content.substring(0, 100)}...' : content;
  }
  
  String get relativeTime {
    final now = DateTime.now();
    final difference = now.difference(updatedAt);
    
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    if (difference.inDays < 30) return '${(difference.inDays / 7).floor()}w ago';
    if (difference.inDays < 365) return '${(difference.inDays / 30).floor()}mo ago';
    return '${(difference.inDays / 365).floor()}y ago';
  }
}