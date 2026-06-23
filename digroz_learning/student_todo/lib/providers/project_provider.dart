import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/project_model.dart';
import '../services/database_service.dart';
import '../config/constants.dart';

class ProjectProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService.instance;
  final Uuid _uuid = const Uuid();
  
  List<Project> _projects = [];
  bool _isLoading = false;
  // Fix: Track the selected project state field
  Project? _selectedProject;
  
  List<Project> get projects => _projects.where((p) => !p.isArchived).toList();
  List<Project> get archivedProjects => _projects.where((p) => p.isArchived).toList();
  bool get isLoading => _isLoading;
  // Fix: Expose the currently selected project
  Project? get selectedProject => _selectedProject;
  
  ProjectProvider() {
    loadProjects();
  }

  // Fix: Add the missing selection method required by your screens
  void setSelectedProject(Project? project) {
    _selectedProject = project;
    notifyListeners();
  }
  
  Future<void> loadProjects() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _projects = await _databaseService.getAllProjects();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<Project> createProject({
    required String name,
    String description = '',
    Color? color,
    IconData? icon,
    DateTime? deadline,
  }) async {
    final project = Project(
      id: _uuid.v4(),
      name: name,
      description: description,
      color: color ?? AppConstants.primaryColor,
      icon: icon ?? Icons.folder_rounded,
      deadline: deadline,
    );
    
    await _databaseService.insertProject(project);
    _projects.add(project);
    notifyListeners();
    
    return project;
  }
  
  Future<void> updateProject(Project project) async {
    project.updatedAt = DateTime.now();
    await _databaseService.updateProject(project);
    final index = _projects.indexWhere((p) => p.id == project.id);
    if (index != -1) {
      _projects[index] = project;
      notifyListeners();
    }
  }
  
  Future<void> deleteProject(String id) async {
    await _databaseService.deleteProject(id);
    _projects.removeWhere((p) => p.id == id);
    // Fix: Reset selection if the currently selected project gets deleted
    if (_selectedProject?.id == id) {
      _selectedProject = null;
    }
    notifyListeners();
  }
  
  Future<void> toggleArchive(String id) async {
    final project = _projects.firstWhere((p) => p.id == id);
    project.isArchived = !project.isArchived;
    project.updatedAt = DateTime.now();
    await _databaseService.updateProject(project);
    // Fix: Deselect if the current project gets archived
    if (_selectedProject?.id == id && project.isArchived) {
      _selectedProject = null;
    }
    notifyListeners();
  }
  
  Future<void> updateTaskCounts(String projectId) async {
    final tasks = await _databaseService.getTasksByProject(projectId);
    final project = _projects.firstWhere((p) => p.id == projectId);
    project.taskCount = tasks.length;
    project.completedTaskCount = tasks.where((t) => t.isCompleted).length;
    await _databaseService.updateProject(project);
    notifyListeners();
  }
  
  Project? getProjectById(String id) {
    try {
      return _projects.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
  
  String getProjectName(String id) {
    return getProjectById(id)?.name ?? 'No Project';
  }
  
  Color getProjectColor(String id) {
    return getProjectById(id)?.color ?? AppConstants.primaryColor;
  }
}
