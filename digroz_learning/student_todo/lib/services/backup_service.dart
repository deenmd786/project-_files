import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' hide Category;
import '../models/task_model.dart';
import '../models/category_model.dart';
import '../models/project_model.dart';
import 'database_service.dart';
import '../config/constants.dart';

class BackupService {
  final DatabaseService _databaseService = DatabaseService.instance;
  
  Future<Map<String, dynamic>> createBackup() async {
    try {
      final tasks = await _databaseService.getAllTasks();
      final categories = await _databaseService.getAllCategories();
      final projects = await _databaseService.getAllProjects();
      
      final backup = {
        'version': AppConstants.appVersion,
        'app_name': AppConstants.appName,
        'timestamp': DateTime.now().toIso8601String(),
        'total_tasks': tasks.length,
        'total_categories': categories.length,
        'total_projects': projects.length,
        'tasks': tasks.map((t) => t.toJson()).toList(),
        'categories': categories.map((c) => c.toJson()).toList(),
        'projects': projects.map((p) => p.toJson()).toList(),
      };
      
      debugPrint('Backup created: ${tasks.length} tasks, ${categories.length} categories, ${projects.length} projects');
      return backup;
    } catch (e) {
      debugPrint('Error creating backup: $e');
      rethrow;
    }
  }
  
  Future<File> exportBackupToFile() async {
    try {
      final backup = await createBackup();
      final jsonString = const JsonEncoder.withIndent('  ').convert(backup);
      
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups');
      
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'todo_backup_$timestamp.json';
      final file = File('${backupDir.path}/$fileName');
      
      await file.writeAsString(jsonString);
      debugPrint('Backup exported to: ${file.path}');
      
      return file;
    } catch (e) {
      debugPrint('Error exporting backup: $e');
      rethrow;
    }
  }
  
  Future<void> shareBackup() async {
    try {
      final file = await exportBackupToFile();
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: '${AppConstants.appName} Backup',
        text: 'Here is my ${AppConstants.appName} backup file.',
      );
    } catch (e) {
      debugPrint('Error sharing backup: $e');
      rethrow;
    }
  }
  
  Future<Map<String, dynamic>> restoreFromBackup(Map<String, dynamic> backup) async {
    try {
      if (!backup.containsKey('version') || 
          !backup.containsKey('tasks') || 
          !backup.containsKey('categories')) {
        throw Exception('Invalid backup format');
      }
      
      // Clear existing data
      final existingTasks = await _databaseService.getAllTasks();
      for (var task in existingTasks) {
        await _databaseService.deleteTask(task.id);
      }
      
      final existingCategories = await _databaseService.getAllCategories();
      for (var category in existingCategories) {
        await _databaseService.deleteCategory(category.id);
      }
      
      final existingProjects = await _databaseService.getAllProjects();
      for (var project in existingProjects) {
        await _databaseService.deleteProject(project.id);
      }
      
      int restoredTasks = 0;
      int restoredCategories = 0;
      int restoredProjects = 0;
      
      // Restore categories
      final categories = (backup['categories'] as List)
          .map((c) => Category.fromJson(c as Map<String, dynamic>))
          .toList();
      for (var category in categories) {
        await _databaseService.insertCategory(category);
        restoredCategories++;
      }
      
      // Restore projects
      if (backup.containsKey('projects')) {
        final projects = (backup['projects'] as List)
            .map((p) => Project.fromJson(p as Map<String, dynamic>))
            .toList();
        for (var project in projects) {
          await _databaseService.insertProject(project);
          restoredProjects++;
        }
      }
      
      // Restore tasks
      final tasks = (backup['tasks'] as List)
          .map((t) => Task.fromJson(t as Map<String, dynamic>))
          .toList();
      for (var task in tasks) {
        await _databaseService.insertTask(task);
        restoredTasks++;
      }
      
      return {
        'success': true,
        'restored_tasks': restoredTasks,
        'restored_categories': restoredCategories,
        'restored_projects': restoredProjects,
      };
    } catch (e) {
      debugPrint('Error restoring backup: $e');
      rethrow;
    }
  }
  
      Future<Map<String, dynamic>?> pickAndRestoreBackup() async {
    try {
      // Breaking Change Fix: Call the static method directly on the class
      final result = await FilePicker.pickFiles(        
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      
      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final jsonString = await file.readAsString();
        final backup = jsonDecode(jsonString) as Map<String, dynamic>;
        return await restoreFromBackup(backup);
      }
    } catch (e) {
      debugPrint('Error picking backup: $e');
    }
    return null;
  }


  
  Future<void> autoBackup() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups');
      
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      final file = File('${backupDir.path}/auto_backup.json');
      final backup = await createBackup();
      final jsonString = const JsonEncoder.withIndent('  ').convert(backup);
      await file.writeAsString(jsonString);
    } catch (e) {
      debugPrint('Error auto backing up: $e');
    }
  }
}