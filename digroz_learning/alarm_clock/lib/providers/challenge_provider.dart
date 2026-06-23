import 'package:flutter/material.dart';
import 'dart:async';
import '../models/challenge_model.dart';

class ChallengeProvider extends ChangeNotifier {
  String _currentChallengeType = 'Math Problems';
  String _difficulty = 'Medium';
  int _requiredCorrectAnswers = 3;
  int _correctAnswers = 0;
  int _totalAttempts = 0;
  bool _isCompleted = false;
  
  String get currentChallengeType => _currentChallengeType;
  String get difficulty => _difficulty;
  int get requiredCorrectAnswers => _requiredCorrectAnswers;
  int get correctAnswers => _correctAnswers;
  int get totalAttempts => _totalAttempts;
  bool get isCompleted => _isCompleted;
  double get progress => _requiredCorrectAnswers > 0 
      ? _correctAnswers / _requiredCorrectAnswers 
      : 0;
  
  MathChallenge? _mathChallenge;
  MemoryChallenge? _memoryChallenge;
  PuzzleChallenge? _puzzleChallenge;
  TypingChallenge? _typingChallenge;
  PatternChallenge? _patternChallenge;
  ShakeChallenge? _shakeChallenge; // 🔴 ADDED SHAKE
  
  MathChallenge? get mathChallenge => _mathChallenge;
  MemoryChallenge? get memoryChallenge => _memoryChallenge;
  PuzzleChallenge? get puzzleChallenge => _puzzleChallenge;
  TypingChallenge? get typingChallenge => _typingChallenge;
  PatternChallenge? get patternChallenge => _patternChallenge;
  ShakeChallenge? get shakeChallenge => _shakeChallenge; // 🔴 ADDED SHAKE
  
  void initialize(String type, String difficulty) {
    _currentChallengeType = type;
    _difficulty = difficulty;
    _correctAnswers = 0;
    _totalAttempts = 0;
    _isCompleted = false;
    
    _generateChallenge();
    
    Future.microtask(() {
      notifyListeners();
    });
  }
  
  void _generateChallenge() {
    switch (_currentChallengeType) {
      case 'Math Problems':
        _mathChallenge = MathChallenge.generate(_difficulty);
        break;
      case 'Memory Game':
        _memoryChallenge = MemoryChallenge.generate(_difficulty);
        break;
      case 'Puzzle':
        _puzzleChallenge = PuzzleChallenge.generate();
        break;
      case 'Typing':
        _typingChallenge = TypingChallenge.generate(_difficulty);
        break;
      case 'Pattern Match':
        _patternChallenge = PatternChallenge.generate(_difficulty);
        break;
      case 'Phone Shake': // 🔴 ADDED SHAKE
        _shakeChallenge = ShakeChallenge.generate(_difficulty);
        break;
    }
  }
  
  bool checkAnswer(dynamic answer) {
    _totalAttempts++;
    bool isCorrect = false;
    
    switch (_currentChallengeType) {
      case 'Math Problems':
        isCorrect = answer == _mathChallenge?.correctAnswer;
        break;
      case 'Memory Game':
        isCorrect = _checkMemoryAnswer(answer as List<int>);
        break;
      case 'Puzzle':
        isCorrect = (answer as String).toLowerCase() == _puzzleChallenge?.answer.toLowerCase();
        break;
      case 'Typing':
        isCorrect = (answer as String).trim() == _typingChallenge?.text;
        break;
      case 'Pattern Match':
        isCorrect = answer == _patternChallenge?.correctAnswer;
        break;
      case 'Phone Shake': // 🔴 ADDED SHAKE
        isCorrect = answer >= (_shakeChallenge?.targetShakes ?? 10);
        break;
    }
    
    if (isCorrect) {
      _correctAnswers++;
      if (_correctAnswers >= _requiredCorrectAnswers) {
        _isCompleted = true;
      } else {
        _generateChallenge();
      }
    }
    
    notifyListeners();
    return isCorrect;
  }
  
  bool _checkMemoryAnswer(List<int> userSequence) {
    if (_memoryChallenge == null) return false;
    if (userSequence.length != _memoryChallenge!.sequence.length) return false;
    
    for (int i = 0; i < userSequence.length; i++) {
      if (userSequence[i] != _memoryChallenge!.sequence[i]) {
        return false;
      }
    }
    return true;
  }
  
  void skipChallenge() {
    _generateChallenge();
    notifyListeners();
  }
  
  String getHint() {
    switch (_currentChallengeType) {
      case 'Puzzle':
        return _puzzleChallenge?.hint ?? '';
      case 'Math Problems':
        final mc = _mathChallenge;
        if (mc == null) return '';
        final correctStr = mc.correctAnswer.toString();
        return 'The answer is a ${correctStr.length}-digit number';
      case 'Phone Shake':
        return 'Keep shaking vigorously!';
      default:
        return 'No hint available';
    }
  }
}