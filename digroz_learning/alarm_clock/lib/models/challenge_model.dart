import 'dart:math';

class MathChallenge {
  final String question;
  final int correctAnswer;
  final List<int> options;
  final String operation;
  
  MathChallenge({
    required this.question,
    required this.correctAnswer,
    required this.options,
    required this.operation,
  });
  
  static MathChallenge generate(String difficulty) {
    final random = Random();
    int num1, num2, answer;
    String operation;
    
    switch (difficulty) {
      case 'Easy':
        operation = ['+', '-'].elementAt(random.nextInt(2));
        num1 = random.nextInt(50) + 1;
        num2 = random.nextInt(50) + 1;
        break;
      case 'Medium':
        operation = ['+', '-', '×'].elementAt(random.nextInt(3));
        num1 = random.nextInt(100) + 1;
        num2 = random.nextInt(100) + 1;
        break;
      case 'Hard':
        operation = ['+', '-', '×', '÷'].elementAt(random.nextInt(4));
        num1 = random.nextInt(500) + 1;
        num2 = random.nextInt(100) + 1;
        break;
      case 'Expert':
        operation = 'Mixed';
        num1 = random.nextInt(1000) + 1;
        num2 = random.nextInt(500) + 1;
        break;
      default:
        operation = '+';
        num1 = random.nextInt(10) + 1;
        num2 = random.nextInt(10) + 1;
    }
    
    switch (operation) {
      case '+':
        answer = num1 + num2;
        break;
      case '-':
        if (num1 < num2) {
          final temp = num1;
          num1 = num2;
          num2 = temp;
        }
        answer = num1 - num2;
        break;
      case '×':
        answer = num1 * num2;
        break;
      case '÷':
        answer = num2;
        num1 = num2 * (random.nextInt(10) + 1);
        break;
      default:
        answer = num1 + num2;
    }
    
    final options = <int>{answer};
    while (options.length < 4) {
      final offset = random.nextInt(20) - 10;
      final wrongAnswer = answer + offset;
      if (wrongAnswer > 0 && wrongAnswer != answer) {
        options.add(wrongAnswer);
      }
    }
    
    final shuffledOptions = options.toList()..shuffle();
    final symbol = operation == '÷' ? '÷' : operation == '×' ? '×' : operation;
    
    return MathChallenge(
      question: '$num1 $symbol $num2 = ?',
      correctAnswer: answer,
      options: shuffledOptions,
      operation: operation,
    );
  }
}

class ShakeChallenge {
  final int targetShakes;
  ShakeChallenge({required this.targetShakes});

  factory ShakeChallenge.generate(String difficulty) {
    int target = 15; // Default Medium
    if (difficulty == 'Easy') target = 10;
    if (difficulty == 'Hard') target = 25;
    if (difficulty == 'Expert') target = 40;
    return ShakeChallenge(targetShakes: target);
  }
}

class MemoryChallenge {
  final List<int> sequence;
  final int length;
  
  MemoryChallenge({required this.sequence, required this.length});
  
  static MemoryChallenge generate(String difficulty) {
    int length;
    switch (difficulty) {
      case 'Easy': length = 4; break;
      case 'Medium': length = 6; break;
      case 'Hard': length = 8; break;
      case 'Expert': length = 10; break;
      default: length = 4;
    }
    
    final random = Random();
    final sequence = List.generate(length, (_) => random.nextInt(9) + 1);
    
    return MemoryChallenge(sequence: sequence, length: length);
  }
}

class PuzzleChallenge {
  final String question;
  final String answer;
  final String hint;
  
  PuzzleChallenge({
    required this.question,
    required this.answer,
    required this.hint,
  });
  
  static PuzzleChallenge generate() {
    final puzzles = [
      {
        'question': 'I speak without a mouth and hear without ears. I have no body, but I come alive with wind. What am I?',
        'answer': 'echo',
        'hint': 'You might hear me in a canyon',
      },
      {
        'question': 'The more you take, the more you leave behind. What am I?',
        'answer': 'footsteps',
        'hint': 'You make them when you walk',
      },
      {
        'question': 'I have keys, but no locks. I have space, but no room. You can enter, but can\'t go inside. What am I?',
        'answer': 'keyboard',
        'hint': 'You use it with a computer',
      },
      {
        'question': 'What has a head and a tail but no body?',
        'answer': 'coin',
        'hint': 'You flip it to make decisions',
      },
      {
        'question': 'What gets wet while drying?',
        'answer': 'towel',
        'hint': 'You use it after a shower',
      },
      {
        'question': 'I have branches, but no fruit, trunk, or leaves. What am I?',
        'answer': 'bank',
        'hint': 'You keep money there',
      },
    ];
    
    final random = Random();
    return PuzzleChallenge(
      question: puzzles[random.nextInt(puzzles.length)]['question']!,
      answer: puzzles[random.nextInt(puzzles.length)]['answer']!,
      hint: puzzles[random.nextInt(puzzles.length)]['hint']!,
    );
  }
}

class TypingChallenge {
  final String text;
  final int wordCount;
  
  TypingChallenge({required this.text, required this.wordCount});
  
  static TypingChallenge generate(String difficulty) {
    final texts = {
      'Easy': 'The quick brown fox jumps over the lazy dog',
      'Medium': 'Success is not final, failure is not fatal: it is the courage to continue that counts',
      'Hard': 'The only way to do great work is to love what you do. Stay hungry, stay foolish',
      'Expert': 'In the middle of difficulty lies opportunity. The best way to predict the future is to create it',
    };
    
    final text = texts[difficulty] ?? texts['Easy']!;
    return TypingChallenge(text: text, wordCount: text.split(' ').length);
  }
}

class PatternChallenge {
  final List<int> sequence;
  final int missingIndex;
  final int correctAnswer;
  final List<int> options;
  
  PatternChallenge({
    required this.sequence,
    required this.missingIndex,
    required this.correctAnswer,
    required this.options,
  });
  
  static PatternChallenge generate(String difficulty) {
    final random = Random();
    int length, maxNum;
    
    switch (difficulty) {
      case 'Easy': length = 5; maxNum = 20; break;
      case 'Medium': length = 7; maxNum = 50; break;
      case 'Hard': length = 9; maxNum = 100; break;
      case 'Expert': length = 11; maxNum = 200; break;
      default: length = 5; maxNum = 20;
    }
    
    // Generate arithmetic sequence
    final start = random.nextInt(maxNum ~/ 2) + 1;
    final diff = random.nextInt(5) + 2;
    
    final sequence = List.generate(length, (i) => start + (diff * i));
    final missingIndex = random.nextInt(length - 2) + 1;
    final correctAnswer = sequence[missingIndex];
    
    final options = <int>{correctAnswer};
    while (options.length < 4) {
      final offset = random.nextInt(diff * 3) - diff;
      final wrongAnswer = correctAnswer + offset;
      if (wrongAnswer > 0 && wrongAnswer != correctAnswer) {
        options.add(wrongAnswer);
      }
    }
    
    return PatternChallenge(
      sequence: sequence,
      missingIndex: missingIndex,
      correctAnswer: correctAnswer,
      options: options.toList()..shuffle(),
    );
  }
}