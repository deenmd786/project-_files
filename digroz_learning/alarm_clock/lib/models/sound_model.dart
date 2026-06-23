class SoundModel {
  final String name;
  final String path;
  final String category;
  final bool isCustom;
  final Duration? duration;
  
  SoundModel({
    required this.name,
    required this.path,
    required this.category,
    this.isCustom = false,
    this.duration,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
      'category': category,
      'isCustom': isCustom,
      'duration': duration?.inSeconds,
    };
  }
  
  factory SoundModel.fromJson(Map<String, dynamic> json) {
    return SoundModel(
      name: json['name'],
      path: json['path'],
      category: json['category'],
      isCustom: json['isCustom'] ?? false,
      duration: json['duration'] != null ? Duration(seconds: json['duration']) : null,
    );
  }
}