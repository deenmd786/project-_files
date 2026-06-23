import '../config/constants.dart';

class TextFormatter {
  // Prevent instantiation of utility class
  TextFormatter._();

  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
  
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return '${text[0].toUpperCase()}${text.substring(1)}';
  }
  
  static String titleCase(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
    }).join(' ');
  }
  
  static String sanitize(String text) {
    return text
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .trim();
  }
  
  static String generateSlug(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), '-')
        .trim();
  }
  
  static int wordCount(String text) {
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }
  
  static String readingTime(String text) {
    final words = wordCount(text);
    final minutes = (words / 200).ceil();
    if (minutes < 1) return 'Less than 1 min read';
    if (minutes == 1) return '1 min read';
    return '$minutes min read';
  }
  
  static String extractExcerpt(String text, {int maxWords = 30}) {
    final words = text.split(RegExp(r'\s+'));
    if (words.length <= maxWords) return text;
    return '${words.take(maxWords).join(' ')}...';
  }
  
  static String formatTaskCount(int count) {
    if (count == 0) return 'No tasks';
    if (count == 1) return '1 task';
    return '$count tasks';
  }
  
  static String formatPercentage(double value) {
    return '${(value * 100).round()}%';
  }
  
  static String formatPriority(String priority) {
    if (priority.isEmpty) return priority; 
    return priority[0].toUpperCase() + priority.substring(1).toLowerCase();
  }
  
  static String formatTags(List<String> tags) {
    if (tags.isEmpty) return '';
    return tags.join(', ');
  }
  
  static bool isValidTitle(String title) {
    return title.trim().isNotEmpty && title.length <= AppConstants.maxTitleLength;
  }
  
  static bool isValidDescription(String description) {
    return description.length <= AppConstants.maxDescriptionLength;
  }
}