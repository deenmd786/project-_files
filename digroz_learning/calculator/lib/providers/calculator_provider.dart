import 'package:flutter/foundation.dart';
import 'package:math_expressions/math_expressions.dart';
import '../services/database_service.dart';
import 'package:hive_flutter/hive_flutter.dart';

class CalculatorProvider extends ChangeNotifier {
  String _expression = '';
  String _result = '0';
  String _additionalInfo = '';
  bool _showAdditionalInfo = false;
  List<String> _history = [];
  final DatabaseService _databaseService = DatabaseService();
  
  String get expression => _expression;
  String get result => _result;
  String get additionalInfo => _additionalInfo;
  bool get showAdditionalInfo => _showAdditionalInfo;
  List<String> get history => _history;
  
  CalculatorProvider() {
    _loadHistory();
  }
  
  Future<void> _loadHistory() async {
    _history = await _databaseService.getHistory();
    notifyListeners();
  }

  // --- NEW: The Background Auto-Calculate Engine ---
  void _autoCalculate() {
    // 1. Check if the user has auto_calc enabled in settings
    final bool autoCalc = Hive.box('settings').get('auto_calc', defaultValue: true);
    if (!autoCalc) return;

    // 2. If they cleared everything, reset result to 0
    if (_expression.isEmpty) {
      _result = '0';
      return;
    }

    // 3. Try to calculate silently
    try {
      String cleanedExpression = _expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('^', '^');
      
      Parser parser = Parser();
      Expression exp = parser.parse(cleanedExpression);
      ContextModel cm = ContextModel();
      
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      
      if (eval == eval.roundToDouble()) {
        _result = eval.toInt().toString();
      } else {
        String tempResult = eval.toStringAsFixed(8);
        tempResult = tempResult.replaceAll(RegExp(r'0+$'), '');
        if (tempResult.endsWith('.')) {
          tempResult = tempResult.substring(0, tempResult.length - 1);
        }
        _result = tempResult;
      }
    } catch (e) {
      // IMPORTANT: Fail silently! 
      // If the user types "5 + ", it will throw an error because it's incomplete.
      // We just catch it and do nothing, keeping the old result until they finish typing.
    }
  }
  // ------------------------------------------------
  
  void appendToExpression(String value) {
    if (value == 'π') {
      _expression += '3.14159265359';
    } else if (value == 'e') {
      _expression += '2.71828182846';
    } else {
      _expression += value;
    }
    
    _autoCalculate(); // Run silent calc
    notifyListeners();
  }
  
  void deleteLast() {
    if (_expression.isNotEmpty) {
      final functions = ['sin(', 'cos(', 'tan(', 'log(', 'ln(', 'sqrt('];
      bool removedFunction = false;
      
      for (var func in functions) {
        if (_expression.endsWith(func)) {
          _expression = _expression.substring(0, _expression.length - func.length);
          removedFunction = true;
          break;
        }
      }
      
      if (!removedFunction) {
        _expression = _expression.substring(0, _expression.length - 1);
      }
      
      _autoCalculate(); // Run silent calc
      notifyListeners();
    }
  }
  
  void clear() {
    _expression = '';
    _result = '0';
    _showAdditionalInfo = false;
    notifyListeners();
  }
  
  void toggleSign() {
    if (_expression.isNotEmpty) {
      if (_expression.startsWith('-')) {
        _expression = _expression.substring(1);
      } else {
        _expression = '-$_expression';
      }
      
      _autoCalculate(); // Run silent calc
      notifyListeners();
    }
  }
  
  void calculate() {
    try {
      if (_expression.isEmpty) return;
      
      String cleanedExpression = _expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('^', '^');
      
      Parser parser = Parser();
      Expression exp = parser.parse(cleanedExpression);
      ContextModel cm = ContextModel();
      
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      
      if (eval == eval.roundToDouble()) {
        _result = eval.toInt().toString();
      } else {
        _result = eval.toStringAsFixed(8);
        _result = _result.replaceAll(RegExp(r'0+$'), '');
        if (_result.endsWith('.')) {
          _result = _result.substring(0, _result.length - 1);
        }
      }
      
      _showAdditionalInfo = false;
      if (_expression.contains('π') || _expression.contains('3.14159265359')) {
        _showAdditionalInfo = true;
        _additionalInfo = 'Using π ≈ 3.14159265359';
      } else if (_expression.contains('e') || _expression.contains('2.71828182846')) {
        _showAdditionalInfo = true;
        _additionalInfo = 'Using e ≈ 2.71828182846';
      }
      
      _saveToHistory('$_expression = $_result');
      notifyListeners();
      
    } catch (e) {
      _result = 'Error';
      _showAdditionalInfo = false;
      notifyListeners();
    }
  }
  
  void _saveToHistory(String calculation) {
    _history.insert(0, calculation);
    if (_history.length > 50) {
      _history.removeLast();
    }
    _databaseService.saveHistory(_history);
    notifyListeners();
  }
  
  void clearHistory() {
    _history.clear();
    _databaseService.clearHistory();
    notifyListeners();
  }
  
  void useHistoryItem(String calculation) {
    String expressionPart = calculation.split(' = ')[0];
    _expression = expressionPart;
    calculate();
    notifyListeners();
  }
}