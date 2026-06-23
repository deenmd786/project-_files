import 'package:math_expressions/math_expressions.dart';

class CalculatorLogic {
  static String evaluate(String expression) {
    try {
      if (expression.isEmpty) return '0';
      
      // Replace symbols
      expression = expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('^', '^');
      
      // Parse and evaluate
      Parser parser = Parser();
      Expression exp = parser.parse(expression);
      ContextModel cm = ContextModel();
      
      double result = exp.evaluate(EvaluationType.REAL, cm);
      
      // Format result
      if (result.isNaN || result.isInfinite) {
        return 'Error';
      }
      
      if (result == result.roundToDouble()) {
        return result.toInt().toString();
      } else {
        return result.toStringAsFixed(8).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
      }
    } catch (e) {
      return 'Error';
    }
  }
  
  static String formatNumber(double number) {
    if (number == number.roundToDouble() && number.abs() < 1e15) {
      return number.toInt().toString();
    }
    
    if (number.abs() >= 1e15 || (number.abs() < 1e-10 && number != 0)) {
      return number.toStringAsExponential(8);
    }
    
    return number.toStringAsFixed(8).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }
  
  static bool isValidExpression(String expression) {
    try {
      Parser parser = Parser();
      parser.parse(expression);
      return true;
    } catch (e) {
      return false;
    }
  }
  
  static double? quickCalculate(String expression) {
    try {
      Parser parser = Parser();
      Expression exp = parser.parse(expression);
      ContextModel cm = ContextModel();
      return exp.evaluate(EvaluationType.REAL, cm);
    } catch (e) {
      return null;
    }
  }
  
  static String getFactorial(int n) {
    if (n < 0) return 'Error';
    if (n == 0 || n == 1) return '1';
    
    double result = 1;
    for (int i = 2; i <= n; i++) {
      result *= i;
    }
    
    return formatNumber(result);
  }
  
  static String getPermutation(int n, int r) {
    if (n < r || n < 0 || r < 0) return 'Error';
    
    double result = 1;
    for (int i = 0; i < r; i++) {
      result *= (n - i);
    }
    
    return formatNumber(result);
  }
  
  static String getCombination(int n, int r) {
    if (n < r || n < 0 || r < 0) return 'Error';
    
    double numerator = 1;
    double denominator = 1;
    
    for (int i = 0; i < r; i++) {
      numerator *= (n - i);
      denominator *= (i + 1);
    }
    
    return formatNumber(numerator / denominator);
  }
}