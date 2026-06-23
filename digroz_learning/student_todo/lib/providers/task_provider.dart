import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../config/constants.dart';

class TaskProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService.instance;
  final NotificationService _notificationService = NotificationService.instance;
  final Uuid _uuid = const Uuid();
  
  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  String _searchQuery = '';
  String _selectedCategory = '';
  String _selectedProject = '';
  String _sortBy = AppConstants.sortOptions.first;
  bool _showCompleted = false;
  bool _isLoading = false;
  
  List<Task> get tasks => _filteredTasks;
  List<Task> get allTasks => _tasks;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  
  TaskProvider() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadTasks();
    });
  }
  
  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _tasks = await _databaseService.getAllTasks();
      _applyFilters();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  List<Task> get todayTasks => _filteredTasks.where((t) => t.isDueToday && !t.isCompleted).toList();
  
  List<Task> get upcomingTasks {
    final now = DateTime.now();
    final startOfTomorrow = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    
    return _filteredTasks.where((t) {
      if (t.dueDate == null || t.isCompleted) return false;
      return t.dueDate!.isAfter(startOfTomorrow) || t.dueDate!.isAtSameMomentAs(startOfTomorrow);
    }).toList();
  }
  
  List<Task> get overdueTasks => _filteredTasks.where((t) => t.isOverdue && !t.isCompleted).toList();
  
  List<Task> get completedTasks => _tasks.where((t) => t.isCompleted).toList();
  
  List<Task> get pinnedTasks => _filteredTasks.where((t) => t.isPinned && !t.isCompleted).toList();
  
  // ADDED: The scheduling logic
  Future<void> _scheduleTaskNotification(Task task) async {
    // 1. If no due date, or it's completed, cancel any existing alarms and exit.
    if (task.dueDate == null || task.isCompleted) {
      await _notificationService.cancelNotification(task.id.hashCode);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final notificationsEnabled = prefs.getBool(AppConstants.notificationsKey) ?? true;
    final reminderBeforeDue = prefs.getBool('reminder_before_due') ?? true;
    final reminderMinutes = prefs.getInt('reminder_minutes') ?? 30;

    if (!notificationsEnabled) return;

    DateTime scheduledTime = task.dueDate!;
    if (reminderBeforeDue) {
      scheduledTime = scheduledTime.subtract(Duration(minutes: reminderMinutes));
    }

    // 2. Only schedule if the time is in the future
    if (scheduledTime.isAfter(DateTime.now())) {
      await _notificationService.scheduleNotification(
        id: task.id.hashCode, // Unique ID per task
        title: 'Task Reminder: ${task.title}',
        body: task.description.isNotEmpty ? task.description : 'Your task is due soon!',
        scheduledDate: scheduledTime,
      );
    }
  }

  // ADDED: Used to insert an existing/restored task directly (e.g., Undo Delete)
  Future<void> addTask(Task task) async {
    // 1. Re-insert the exact task into the database
    await _databaseService.insertTask(task);
    
    // 2. Add back to local list
    _tasks.add(task);
    
    // 3. Reschedule its notification if necessary
    await _scheduleTaskNotification(task);
    
    // 4. Update the UI
    _applyFilters();
    notifyListeners();
  }

  Future<Task> createTask({
    String title = '',
    String description = '',
    String priority = 'Medium',
    DateTime? dueDate,
    String categoryId = '',
    String projectId = '',
  }) async {
    final task = Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      priority: priority,
      dueDate: dueDate,
      categoryId: categoryId,
      projectId: projectId,
      order: _tasks.length,
    );
    
    await _databaseService.insertTask(task);
    _tasks.add(task);
    
    // Schedule notification for new task
    await _scheduleTaskNotification(task);
    
    _applyFilters();
    notifyListeners();
    
    return task;
  }
  
  Future<void> updateTask(Task task) async {
    task.updatedAt = DateTime.now();
    await _databaseService.updateTask(task);
    
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      
      // Update notification schedule
      await _scheduleTaskNotification(task);
      
      _applyFilters();
      notifyListeners();
    }
  }
  
  Future<void> deleteTask(String id) async {
    await _databaseService.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    
    // Cancel the notification alarm when deleted
    await _notificationService.cancelNotification(id.hashCode);
    
    _applyFilters();
    notifyListeners();
  }
  
  Future<void> toggleComplete(String id) async {
    final task = _tasks.firstWhere((t) => t.id == id);
    task.isCompleted = !task.isCompleted;
    task.completedAt = task.isCompleted ? DateTime.now() : null;
    task.updatedAt = DateTime.now();
    await _databaseService.updateTask(task);
    
    if (task.isCompleted) {
      await _notificationService.cancelNotification(task.id.hashCode);
    } else {
      // Reschedule if marked as uncompleted
      await _scheduleTaskNotification(task);
    }
    
    _applyFilters();
    notifyListeners();
  }
  
  Future<void> togglePin(String id) async {
    final task = _tasks.firstWhere((t) => t.id == id);
    task.isPinned = !task.isPinned;
    task.updatedAt = DateTime.now();
    await _databaseService.updateTask(task);
    _applyFilters();
    notifyListeners();
  }
  
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }
  
  void setSelectedCategory(String categoryId) {
    _selectedCategory = categoryId;
    _applyFilters();
    notifyListeners();
  }
  
  void setSelectedProject(String projectId) {
    _selectedProject = projectId;
    _applyFilters();
    notifyListeners();
  }
  
  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    _applyFilters();
    notifyListeners();
  }
  
  void toggleShowCompleted() {
    _showCompleted = !_showCompleted;
    _applyFilters();
    notifyListeners();
  }
  
  void _applyFilters() {
    List<Task> result = List.from(_tasks);
    
    if (!_showCompleted) {
      result = result.where((t) => !t.isCompleted).toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      result = result.where((task) {
        return task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            task.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            task.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()));
      }).toList();
    }
    
    if (_selectedCategory.isNotEmpty) {
      result = result.where((t) => t.categoryId == _selectedCategory).toList();
    }
    
    if (_selectedProject.isNotEmpty) {
      result = result.where((t) => t.projectId == _selectedProject).toList();
    }
    
    _filteredTasks = result;
    _sortTasks();
  }
  
  void _sortTasks() {
    _filteredTasks.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      
      switch (_sortBy) {
        case 'Due Date':
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        case 'Priority':
          return _priorityValue(b.priority).compareTo(_priorityValue(a.priority));
        case 'Created Date':
          return b.createdAt.compareTo(a.createdAt);
        case 'Alphabetical':
          return a.title.compareTo(b.title);
        case 'Manual':
          return a.order.compareTo(b.order);
        default:
          return b.createdAt.compareTo(a.createdAt);
      }
    });
  }
  
  int _priorityValue(String priority) {
    switch (priority.toLowerCase()) {
      case 'high': return 3;
      case 'medium': return 2;
      case 'low': return 1;
      default: return 0;
    }
  }
  
  int get totalTasks => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;
}