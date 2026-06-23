

class AIService {
  // AI-powered features for students
  
  static String generateSummary(String content) {
    // Simple summary generation
    if (content.isEmpty) return '';
    
    final sentences = content
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();
    
    if (sentences.length <= 3) return content;
    
    // Return first and last sentences as summary
    return '${sentences.first.trim()} ... ${sentences.last.trim()}';
  }
  
  static List<String> extractKeyPoints(String content) {
    final keyPoints = <String>[];
    
    if (content.isEmpty) return keyPoints;
    
    // Extract bullet points
    final bulletRegex = RegExp(r'^[•\-\*]\s*(.+)$', multiLine: true);
    final bulletMatches = bulletRegex.allMatches(content);
    keyPoints.addAll(bulletMatches.map((m) => m.group(1)!));
    
    // If no bullet points, extract first few sentences
    if (keyPoints.isEmpty) {
      final sentences = content
          .split(RegExp(r'(?<=[.!?])\s+'))
          .where((s) => s.trim().isNotEmpty)
          .take(5);
      keyPoints.addAll(sentences);
    }
    
    return keyPoints;
  }
  
  static List<String> suggestTags(String title, String content) {
    final suggestions = <String>[];
    final lowerTitle = title.toLowerCase();
    final lowerContent = content.toLowerCase();
    
    // Academic subject keywords
    final subjectKeywords = {
      'math': ['math', 'mathematics', 'algebra', 'calculus', 'geometry'],
      'science': ['science', 'physics', 'chemistry', 'biology'],
      'history': ['history', 'ancient', 'civilization', 'war', 'revolution'],
      'literature': ['literature', 'book', 'novel', 'poem', 'author'],
      'computer science': ['programming', 'code', 'algorithm', 'software', 'computer'],
      'study': ['study', 'exam', 'test', 'quiz', 'homework', 'assignment'],
      'project': ['project', 'presentation', 'report', 'research'],
      'personal': ['personal', 'journal', 'diary', 'goal', 'plan'],
    };
    
    subjectKeywords.forEach((tag, keywords) {
      if (keywords.any((kw) => lowerTitle.contains(kw) || lowerContent.contains(kw))) {
        suggestions.add(tag);
      }
    });
    
    // Add common tags
    if (lowerContent.contains('important') || lowerContent.contains('urgent')) {
      suggestions.add('important');
    }
    if (lowerContent.contains('to-do') || lowerContent.contains('todo')) {
      suggestions.add('to-do');
    }
    if (lowerContent.contains('idea')) {
      suggestions.add('ideas');
    }
    
    return suggestions.take(5).toList();
  }
  
  static String suggestTitle(String content) {
    if (content.isEmpty) return 'Untitled';
    
    // Extract first sentence
    final firstSentence = content
        .split(RegExp(r'(?<=[.!?])\s+'))
        .first
        .trim();
    
    if (firstSentence.length > 50) {
      return '${firstSentence.substring(0, 47)}...';
    }
    
    return firstSentence;
  }
  
  static Map<String, int> analyzeContent(String content) {
    final analysis = <String, int>{
      'wordCount': 0,
      'sentenceCount': 0,
      'paragraphCount': 1,
      'charCount': content.length,
    };
    
    if (content.isEmpty) return analysis;
    
    // Word count
    analysis['wordCount'] = content
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    
    // Sentence count
    analysis['sentenceCount'] = content
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().isNotEmpty)
        .length;
    
    // Paragraph count
    analysis['paragraphCount'] = content
        .split(RegExp(r'\n\s*\n'))
        .where((p) => p.trim().isNotEmpty)
        .length;
    
    return analysis;
  }
  
  static String estimateReadingTime(String content) {
    final wordCount = content
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    
    // Average reading speed: 200 words per minute
    final minutes = (wordCount / 200).ceil();
    
    if (minutes < 1) return 'Less than 1 min read';
    if (minutes == 1) return '1 min read';
    return '$minutes min read';
  }
  
  static List<String> generateStudyQuestions(String content) {
    final questions = <String>[];
    
    if (content.isEmpty) return questions;
    
    // Extract key sentences that might form questions
    final sentences = content
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();
    
    // Generate questions from key sentences
    for (var i = 0; i < sentences.length && questions.length < 5; i++) {
      final sentence = sentences[i].trim();
      if (sentence.length > 30 && sentence.length < 200) {
        // Convert statements to questions
        final words = sentence.split(' ');
        if (words.length > 4) {
          final questionWords = List<String>.from(words);
          
          // Replace first word with question form
          if (questionWords.first.toLowerCase() == 'the') {
            questionWords.removeAt(0);
          }
          
          // Create a question
          if (questionWords.any((w) => w.toLowerCase() == 'is' || w.toLowerCase() == 'are')) {
            questions.add('$sentence?');
          } else {
            questions.add('What is ${words.take(5).join(' ')}...?');
          }
        }
      }
    }
    
    return questions;
  }
}