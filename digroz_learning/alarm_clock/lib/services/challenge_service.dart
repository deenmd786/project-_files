import 'dart:math';
import '../models/challenge_model.dart';
import 'package:flutter/material.dart';

class ChallengeService {
  static final ChallengeService instance = ChallengeService._internal();
  factory ChallengeService() => instance;
  ChallengeService._internal();
  
  final Random _random = Random();
  
  // Generate math challenge
  MathChallenge generateMathChallenge(String difficulty) {
    int num1, num2, answer;
    String operation;
    
    switch (difficulty) {
      case 'Easy':
        operation = ['+', '-'].elementAt(_random.nextInt(2));
        num1 = _random.nextInt(30) + 1;
        num2 = _random.nextInt(30) + 1;
        break;
      case 'Medium':
        operation = ['+', '-', '×'].elementAt(_random.nextInt(3));
        num1 = _random.nextInt(100) + 1;
        num2 = _random.nextInt(50) + 1;
        break;
      case 'Hard':
        operation = ['+', '-', '×', '÷'].elementAt(_random.nextInt(4));
        num1 = _random.nextInt(500) + 1;
        num2 = _random.nextInt(100) + 1;
        break;
      case 'Expert':
        operation = _random.nextBool() ? '×' : '÷';
        num1 = _random.nextInt(1000) + 1;
        num2 = _random.nextInt(100) + 1;
        break;
      default:
        operation = '+';
        num1 = 5;
        num2 = 3;
    }
    
    // Calculate answer and adjust for division
    if (operation == '÷') {
      answer = num2;
      num1 = num2 * (_random.nextInt(12) + 2);
    } else if (operation == '-') {
      if (num1 < num2) {
        int temp = num1;
        num1 = num2;
        num2 = temp;
      }
      answer = num1 - num2;
    } else if (operation == '×') {
      answer = num1 * num2;
    } else {
      answer = num1 + num2;
    }
    
    // Generate options
    List<int> options = _generateOptions(answer, difficulty);
    
    // Format question
    String symbol;
    switch (operation) {
      case '÷': symbol = '÷'; break;
      case '×': symbol = '×'; break;
      default: symbol = operation;
    }
    
    return MathChallenge(
      question: '$num1 $symbol $num2 = ?',
      correctAnswer: answer,
      options: options,
      operation: operation,
    );
  }
  
  // Generate memory challenge
  MemoryChallenge generateMemoryChallenge(String difficulty) {
    int length;
    switch (difficulty) {
      case 'Easy': length = 4; break;
      case 'Medium': length = 6; break;
      case 'Hard': length = 8; break;
      case 'Expert': length = 10; break;
      default: length = 4;
    }
    
    List<int> sequence = List.generate(length, (_) => _random.nextInt(9) + 1);
    
    return MemoryChallenge(sequence: sequence, length: length);
  }
  
  // Generate puzzle/riddle challenge
  PuzzleChallenge generatePuzzleChallenge() {
    final puzzles = [
      PuzzleChallenge(
        question: 'I speak without a mouth and hear without ears. I have no body, but I come alive with wind. What am I?',
        answer: 'echo',
        hint: 'You might hear me in a canyon or large empty room',
      ),
      PuzzleChallenge(
        question: 'The more you take, the more you leave behind. What am I?',
        answer: 'footsteps',
        hint: 'You make them when you walk',
      ),
      PuzzleChallenge(
        question: 'I have keys, but no locks. I have space, but no room. You can enter, but can\'t go inside. What am I?',
        answer: 'keyboard',
        hint: 'You use it with a computer every day',
      ),
      PuzzleChallenge(
        question: 'What has a head and a tail but no body?',
        answer: 'coin',
        hint: 'You flip it to make decisions',
      ),
      PuzzleChallenge(
        question: 'What gets wet while drying?',
        answer: 'towel',
        hint: 'You use it after a shower or bath',
      ),
      PuzzleChallenge(
        question: 'I have branches, but no fruit, trunk, or leaves. What am I?',
        answer: 'bank',
        hint: 'You keep your money there',
      ),
      PuzzleChallenge(
        question: 'What can travel around the world while staying in a corner?',
        answer: 'stamp',
        hint: 'You put it on an envelope',
      ),
      PuzzleChallenge(
        question: 'What has many teeth but cannot bite?',
        answer: 'comb',
        hint: 'You use it to style your hair',
      ),
      PuzzleChallenge(
        question: 'What is full of holes but still holds water?',
        answer: 'sponge',
        hint: 'You use it for cleaning',
      ),
      PuzzleChallenge(
        question: 'What goes up but never comes down?',
        answer: 'age',
        hint: 'Everyone has it and it increases every year',
      ),
    ];
    
    return puzzles[_random.nextInt(puzzles.length)];
  }
  
  // Generate typing challenge
  TypingChallenge generateTypingChallenge(String difficulty) {
    final texts = {
      'Easy': [
        'The quick brown fox jumps over the lazy dog',
        'A journey of a thousand miles begins with a single step',
        'Practice makes perfect',
        'Time waits for no one',
      ],
      'Medium': [
        'Success is not final, failure is not fatal: it is the courage to continue that counts',
        'The only way to do great work is to love what you do',
        'In the middle of difficulty lies opportunity',
        'Believe you can and you are halfway there',
      ],
      'Hard': [
        'The future belongs to those who believe in the beauty of their dreams',
        'It does not matter how slowly you go as long as you do not stop',
        'The best way to predict the future is to create it',
        'Life is what happens when you are busy making other plans',
      ],
      'Expert': [
        'In three words I can sum up everything I have learned about life: it goes on',
        'To be yourself in a world that is constantly trying to make you something else is the greatest accomplishment',
        'The greatest glory in living lies not in never falling, but in rising every time we fall',
        'Darkness cannot drive out darkness; only light can do that. Hate cannot drive out hate; only love can do that',
      ],
    };
    
    final textList = texts[difficulty] ?? texts['Easy']!;
    final selectedText = textList[_random.nextInt(textList.length)];
    
    return TypingChallenge(
      text: selectedText,
      wordCount: selectedText.split(' ').length,
    );
  }
  
  // Generate pattern challenge
  PatternChallenge generatePatternChallenge(String difficulty) {
    int length, maxNum, stepRange;
    
    switch (difficulty) {
      case 'Easy': 
        length = 5; 
        maxNum = 30; 
        stepRange = 4;
        break;
      case 'Medium': 
        length = 7; 
        maxNum = 100; 
        stepRange = 8;
        break;
      case 'Hard': 
        length = 9; 
        maxNum = 200; 
        stepRange = 15;
        break;
      case 'Expert': 
        length = 11; 
        maxNum = 500; 
        stepRange = 25;
        break;
      default: 
        length = 5; 
        maxNum = 30; 
        stepRange = 4;
    }
    
    // Generate arithmetic sequence
    int start = _random.nextInt(maxNum ~/ 3) + 1;
    int step = _random.nextInt(stepRange) + 2;
    
    List<int> sequence = List.generate(length, (i) => start + (step * i));
    
    // Choose random missing index (not first or last)
    int missingIndex = _random.nextInt(length - 2) + 1;
    int correctAnswer = sequence[missingIndex];
    
    // Generate wrong options
    List<int> options = [correctAnswer];
    while (options.length < 4) {
      int offset = _random.nextInt(step * 2) - step;
      if (offset == 0) offset = 1;
      int wrongAnswer = correctAnswer + offset;
      if (wrongAnswer > 0 && !options.contains(wrongAnswer)) {
        options.add(wrongAnswer);
      }
    }
    options.shuffle();
    
    return PatternChallenge(
      sequence: sequence,
      missingIndex: missingIndex,
      correctAnswer: correctAnswer,
      options: options,
    );
  }

  // 🔴 ADDED: Generate Phone Shake Challenge
  ShakeChallenge generateShakeChallenge(String difficulty) {
    return ShakeChallenge.generate(difficulty);
  }
  
  // Helper to generate multiple choice options
  List<int> _generateOptions(int correctAnswer, String difficulty) {
    Set<int> options = {correctAnswer};
    int range;
    
    switch (difficulty) {
      case 'Easy': range = 10; break;
      case 'Medium': range = 25; break;
      case 'Hard': range = 50; break;
      case 'Expert': range = 100; break;
      default: range = 10;
    }
    
    while (options.length < 4) {
      int offset = _random.nextInt(range * 2) - range;
      if (offset == 0) offset = 1;
      int wrongAnswer = correctAnswer + offset;
      if (wrongAnswer > 0 && !options.contains(wrongAnswer)) {
        options.add(wrongAnswer);
      }
    }
    
    List<int> shuffledOptions = options.toList()..shuffle();
    return shuffledOptions;
  }
  
  // Get challenge description for UI
  String getChallengeDescription(String challengeType) {
    switch (challengeType) {
      case 'Math Problems':
        return 'Solve math equations to dismiss the alarm';
      case 'Memory Game':
        return 'Remember and repeat number sequences';
      case 'Puzzle':
        return 'Solve riddles and brain teasers';
      case 'Typing':
        return 'Type sentences correctly to wake up';
      case 'Pattern Match':
        return 'Find the missing number in patterns';
      case 'Quick Math':
        return 'Rapid-fire math questions under time pressure';
      case 'Phone Shake': // 🔴 Added UI description
        return 'Vigorously shake your phone to wake up';
      default:
        return 'Complete the challenge to dismiss the alarm';
    }
  }
  
  // Get difficulty description
  String getDifficultyDescription(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return 'Simple problems, quick to solve';
      case 'Medium':
        return 'Moderate difficulty, requires focus';
      case 'Hard':
        return 'Challenging problems, needs brain power';
      case 'Expert':
        return 'Very difficult, for heavy sleepers';
      default:
        return '';
    }
  }
  
  // Get icon for challenge type
  IconData getChallengeIcon(String challengeType) {
    switch (challengeType) {
      case 'Math Problems':
        return Icons.calculate_rounded;
      case 'Memory Game':
        return Icons.memory_rounded;
      case 'Puzzle':
        return Icons.extension_rounded;
      case 'Typing':
        return Icons.keyboard_rounded;
      case 'Pattern Match':
        return Icons.pattern_rounded;
      case 'Quick Math':
        return Icons.speed_rounded;
      case 'Phone Shake': // 🔴 Added UI icon
        return Icons.vibration_rounded;
      default:
        return Icons.help_rounded;
    }
  }
}