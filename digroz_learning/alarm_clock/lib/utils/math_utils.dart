import 'dart:math';

class MathUtils {
  static int generateRandomInt(int min, int max) {
    final random = Random();
    return min + random.nextInt(max - min + 1);
  }
  
  static List<int> generateOptions(int correctAnswer, int count, int range) {
    final options = <int>{correctAnswer};
    final random = Random();
    
    while (options.length < count) {
      final offset = random.nextInt(range * 2) - range;
      final option = correctAnswer + offset;
      if (option > 0 && option != correctAnswer) {
        options.add(option);
      }
    }
    
    return options.toList()..shuffle();
  }
  
  static bool isPrime(int n) {
    if (n <= 1) return false;
    for (int i = 2; i <= sqrt(n); i++) {
      if (n % i == 0) return false;
    }
    return true;
  }
  
  static int factorial(int n) {
    if (n <= 1) return 1;
    return n * factorial(n - 1);
  }
}