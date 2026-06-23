import 'calculator_model.dart';

class HistoryModel {
  List<Calculation> calculations;
  
  HistoryModel({
    List<Calculation>? calculations,
  }) : calculations = calculations ?? [];
  
  void addCalculation(Calculation calculation) {
    calculations.insert(0, calculation);
    if (calculations.length > 50) {
      calculations.removeLast();
    }
  }
  
  void removeCalculation(String id) {
    calculations.removeWhere((calc) => calc.id == id);
  }
  
  void clearAll() {
    calculations.clear();
  }
  
  void toggleFavorite(String id) {
    final index = calculations.indexWhere((calc) => calc.id == id);
    if (index != -1) {
      calculations[index] = calculations[index].copyWith(
        isFavorite: !calculations[index].isFavorite,
      );
    }
  }
  
  List<Calculation> get favorites =>
      calculations.where((calc) => calc.isFavorite).toList();
  
  List<Calculation> searchCalculations(String query) {
    return calculations
        .where((calc) =>
            calc.expression.toLowerCase().contains(query.toLowerCase()) ||
            calc.result.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
  
  List<Calculation> getByDateRange(DateTime start, DateTime end) {
    return calculations
        .where((calc) =>
            calc.timestamp.isAfter(start) && calc.timestamp.isBefore(end))
        .toList();
  }
}