class AnswerOption {
  final String text;
  final bool isCorrect;

  AnswerOption({
    required this.text, 
    required this.isCorrect
  });
}

class Question {
  final int questionNumber;
  final String questionText;
  final List<AnswerOption> options;
  final String hint;
  final String explanation; // New field for the global explanation

  Question({
    required this.questionNumber,
    required this.questionText,
    required this.options,
    required this.hint,
    required this.explanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    // 1. Get the list of plain strings
    List<dynamic> rawOptions = json['options'];
    String correctAnswerText = json['answer']; // The text to match

    // 2. Convert them into AnswerOption objects
    List<AnswerOption> convertedOptions = rawOptions.map((optString) {
      return AnswerOption(
        text: optString.toString(),
        // Check if this option matches the answer string
        isCorrect: optString.toString() == correctAnswerText, 
      );
    }).toList();

    return Question(
      questionNumber: json['id'] ?? 0,
      questionText: json['question'] ?? '',
      options: convertedOptions,
      hint: json['hint'] ?? '',
      explanation: json['explanation'] ?? '', // Store the explanation here
    );
  }
}