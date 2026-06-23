import '../models/task_model.dart';
import '../config/constants.dart';

class AIService {
  static List<String> suggestCategories(String taskTitle) {
    final lowerTitle = taskTitle.toLowerCase();
    final suggestions = <String>[];
    
    final categoryKeywords = {
      'Study': ['study', 'exam', 'homework', 'assignment', 'lecture', 'class', 'course', 'learn'],
      'Work': ['work', 'meeting', 'project', 'deadline', 'report', 'presentation', 'client'],
      'Personal': ['personal', 'self', 'hobby', 'journal', 'diary'],
      'Health': ['health', 'exercise', 'gym', 'workout', 'doctor', 'medicine', 'diet'],
      'Shopping': ['buy', 'shop', 'purchase', 'order', 'grocery', 'mall'],
      'Finance': ['money', 'bill', 'payment', 'bank', 'budget', 'expense'],
      'Travel': ['travel', 'trip', 'vacation', 'flight', 'hotel', 'visit'],
    };
    
    categoryKeywords.forEach((category, keywords) {
      if (keywords.any((kw) => lowerTitle.contains(kw))) {
        suggestions.add(category);
      }
    });
    
    return suggestions;
  }
  
  static String suggestPriority(String title, String description) {
    final combined = '${title.toLowerCase()} ${description.toLowerCase()}';
    
    final highPriorityKeywords = ['urgent', 'asap', 'immediately', 'critical', 'emergency', 'deadline today'];
    final mediumPriorityKeywords = ['important', 'soon', 'this week', 'need to'];
    
    if (highPriorityKeywords.any((kw) => combined.contains(kw))) {
      return 'High';
    } else if (mediumPriorityKeywords.any((kw) => combined.contains(kw))) {
      return 'Medium';
    }
    
    return 'Low';
  }
  
  static List<String> suggestTags(String title, String description) {
    final combined = '${title.toLowerCase()} ${description.toLowerCase()}';
    final tags = <String>[];
    
    final tagKeywords = {
      'urgent': ['urgent', 'asap', 'immediately'],
      'important': ['important', 'critical', 'essential'],
      'quick': ['quick', 'fast', 'simple'],
      'research': ['research', 'investigate', 'explore'],
      'review': ['review', 'check', 'verify'],
      'create': ['create', 'make', 'build', 'develop'],
      'fix': ['fix', 'repair', 'resolve'],
      'meeting': ['meeting', 'call', 'discuss'],
    };
    
    tagKeywords.forEach((tag, keywords) {
      if (keywords.any((kw) => combined.contains(kw))) {
        tags.add(tag);
      }
    });
    
    return tags.take(AppConstants.maxSubtasksPerTask).toList();
  }
  
  static DateTime? suggestDueDate(String title, String description) {
    final combined = '${title.toLowerCase()} ${description.toLowerCase()}';
    final now = DateTime.now();
    
    if (combined.contains('today') || combined.contains('asap')) {
      return now.add(const Duration(hours: 23));
    }
    if (combined.contains('tomorrow')) {
      return now.add(const Duration(days: 1));
    }
    if (combined.contains('this week')) {
      final daysUntilEndOfWeek = 7 - now.weekday;
      return now.add(Duration(days: daysUntilEndOfWeek));
    }
    if (combined.contains('next week')) {
      final daysUntilNextWeek = 14 - now.weekday;
      return now.add(Duration(days: daysUntilNextWeek));
    }
    if (combined.contains('this month')) {
      return DateTime(now.year, now.month + 1, 0);
    }
    
    return null;
  }
  
  static Map<String, int> analyzeProductivity(List<Task> tasks) {
    final analysis = <String, int>{
      'total_tasks': tasks.length,
      'completed_tasks': tasks.where((t) => t.isCompleted).length,
      'pending_tasks': tasks.where((t) => !t.isCompleted).length,
      'overdue_tasks': tasks.where((t) => t.isOverdue).length,
      'high_priority': tasks.where((t) => t.priority == 'High').length,
      'medium_priority': tasks.where((t) => t.priority == 'Medium').length,
      'low_priority': tasks.where((t) => t.priority == 'Low').length,
    };
    
    return analysis;
  }
  
  static String generateMotivationalMessage(List<Task> tasks) {
    final completed = tasks.where((t) => t.isCompleted).length;
    final total = tasks.length;
    
    if (total == 0) {
      return 'Ready to be productive? Add your first task!';
    }
    
    final percentage = total > 0 ? (completed / total * 100).round() : 0;
    
    if (percentage == 100) {
      return '🎉 Amazing! All tasks completed!';
    } else if (percentage >= 75) {
      return '💪 Almost there! Keep up the great work!';
    } else if (percentage >= 50) {
      return '👍 Halfway done! You\'re making progress!';
    } else if (percentage >= 25) {
      return '📝 Good start! Keep pushing forward!';
    } else {
      return '🚀 Let\'s get started on those tasks!';
    }
  }
  
  static String estimateTaskDuration(String title, String description) {
    final combined = '${title.toLowerCase()} ${description.toLowerCase()}';
    
    if (combined.contains('quick') || combined.contains('simple')) {
      return '15-30 minutes';
    }
    if (combined.contains('medium') || combined.contains('moderate')) {
      return '1-2 hours';
    }
    if (combined.contains('complex') || combined.contains('large')) {
      return '3-4 hours';
    }
    if (combined.contains('project') || combined.contains('major')) {
      return '1-3 days';
    }
    
    return '30 minutes - 1 hour';
  }
}