class Calculation {
  final String id;
  final String expression;
  final String result;
  final DateTime timestamp;
  final bool isFavorite;
  final List<String> tags;
  
  Calculation({
    required this.id,
    required this.expression,
    required this.result,
    required this.timestamp,
    this.isFavorite = false,
    this.tags = const [],
  });
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'expression': expression,
      'result': result,
      'timestamp': timestamp.toIso8601String(),
      'isFavorite': isFavorite,
      'tags': tags,
    };
  }
  
  factory Calculation.fromJson(Map<String, dynamic> json) {
    return Calculation(
      id: json['id'],
      expression: json['expression'],
      result: json['result'],
      timestamp: DateTime.parse(json['timestamp']),
      isFavorite: json['isFavorite'] ?? false,
      tags: List<String>.from(json['tags'] ?? []),
    );
  }
  
  Calculation copyWith({
    String? id,
    String? expression,
    String? result,
    DateTime? timestamp,
    bool? isFavorite,
    List<String>? tags,
  }) {
    return Calculation(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      result: result ?? this.result,
      timestamp: timestamp ?? this.timestamp,
      isFavorite: isFavorite ?? this.isFavorite,
      tags: tags ?? this.tags,
    );
  }
  
  @override
  String toString() => '$expression = $result';
}