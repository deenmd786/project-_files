class UserPreferences {
  bool autoSave;
  String defaultNotebook;
  String sortOrder;
  String viewMode;
  bool showPreview;
  int fontSize;
  bool enableSync;
  
  UserPreferences({
    this.autoSave = true,
    this.defaultNotebook = '',
    this.sortOrder = 'updated',
    this.viewMode = 'grid',
    this.showPreview = true,
    this.fontSize = 16,
    this.enableSync = false,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'autoSave': autoSave,
      'defaultNotebook': defaultNotebook,
      'sortOrder': sortOrder,
      'viewMode': viewMode,
      'showPreview': showPreview,
      'fontSize': fontSize,
      'enableSync': enableSync,
    };
  }
  
  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      autoSave: json['autoSave'] ?? true,
      defaultNotebook: json['defaultNotebook'] ?? '',
      sortOrder: json['sortOrder'] ?? 'updated',
      viewMode: json['viewMode'] ?? 'grid',
      showPreview: json['showPreview'] ?? true,
      fontSize: json['fontSize'] ?? 16,
      enableSync: json['enableSync'] ?? false,
    );
  }
}