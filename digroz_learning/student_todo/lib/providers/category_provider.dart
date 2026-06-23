import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/category_model.dart';
import '../services/database_service.dart';
import '../config/constants.dart';

class CategoryProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService.instance;
  final Uuid _uuid = const Uuid();
  
  List<Category> _categories = [];
  bool _isLoading = false;
  Category? _selectedCategory;
  
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  Category? get selectedCategory => _selectedCategory;
  
  CategoryProvider() {
    loadCategories();
  }
  
  void setSelectedCategory(Category? category) {
    _selectedCategory = category;
    notifyListeners();
  }
  
  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _categories = await _databaseService.getAllCategories();
      
      if (_categories.isEmpty) {
        await _createDefaultCategories();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> _createDefaultCategories() async {
    final defaults = [
      Category(
        id: _uuid.v4(),
        name: 'Study',
        color: AppConstants.categoryColors[0],
        icon: AppConstants.categoryIcons[0],
      ),
      Category(
        id: _uuid.v4(),
        name: 'Work',
        color: AppConstants.categoryColors[1],
        icon: AppConstants.categoryIcons[1],
      ),
      Category(
        id: _uuid.v4(),
        name: 'Personal',
        color: AppConstants.categoryColors[2],
        icon: AppConstants.categoryIcons[2],
      ),
      Category(
        id: _uuid.v4(),
        name: 'Health',
        color: AppConstants.categoryColors[3],
        icon: AppConstants.categoryIcons[3],
      ),
      Category(
        id: _uuid.v4(),
        name: 'Shopping',
        color: AppConstants.categoryColors[4],
        icon: AppConstants.categoryIcons[4],
      ),
    ];
    
    for (var category in defaults) {
      await _databaseService.insertCategory(category);
      _categories.add(category);
    }
  }
  
  Future<Category> createCategory({
    required String name,
    Color? color,
    IconData? icon,
  }) async {
    final category = Category(
      id: _uuid.v4(),
      name: name,
      color: color ?? AppConstants.categoryColors[_categories.length % AppConstants.categoryColors.length],
      icon: icon ?? AppConstants.categoryIcons[_categories.length % AppConstants.categoryIcons.length],
    );
    
    await _databaseService.insertCategory(category);
    _categories.add(category);
    notifyListeners();
    
    return category;
  }
  
  Future<void> updateCategory(Category category) async {
    await _databaseService.updateCategory(category);
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
      notifyListeners();
    }
  }
  
  Future<void> deleteCategory(String id) async {
    await _databaseService.deleteCategory(id);
    _categories.removeWhere((c) => c.id == id);
    if (_selectedCategory?.id == id) {
      _selectedCategory = null;
    }
    notifyListeners();
  }
  
  Future<void> updateTaskCount(String categoryId) async {
    final tasks = await _databaseService.getTasksByCategory(categoryId);
    final category = _categories.firstWhere((c) => c.id == categoryId);
    category.taskCount = tasks.length;
    await _databaseService.updateCategory(category);
    notifyListeners();
  }
  
  Category? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
  
  String getCategoryName(String id) {
    return getCategoryById(id)?.name ?? 'Uncategorized';
  }
  
  Color getCategoryColor(String id) {
    return getCategoryById(id)?.color ?? AppConstants.primaryColor;
  }
  
  IconData getCategoryIcon(String id) {
    return getCategoryById(id)?.icon ?? Icons.folder_rounded;
  }
}