import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import '../models/note_model.dart';
import '../models/notebook_model.dart';
import 'database_service.dart';

class BackupService {
  final DatabaseService _databaseService = DatabaseService.instance;

  // Create a complete backup of all notes and notebooks
  Future<Map<String, dynamic>> createBackup() async {
    try {
      final notes = await _databaseService.getAllNotes();
      final notebooks = await _databaseService.getAllNotebooks();

      final backup = {
        'version': '1.0.0',
        'app_name': 'StudentNotepad Pro',
        'timestamp': DateTime.now().toIso8601String(),
        'total_notes': notes.length,
        'total_notebooks': notebooks.length,
        'notes': notes.map((n) => n.toJson()).toList(),
        'notebooks': notebooks.map((nb) => nb.toJson()).toList(),
      };

      debugPrint(
          'Backup created: ${notes.length} notes, ${notebooks.length} notebooks');
      return backup;
    } catch (e) {
      debugPrint('Error creating backup: $e');
      rethrow;
    }
  }

  // Export backup to a JSON file
  Future<File> exportBackupToFile() async {
    try {
      final backup = await createBackup();
      final jsonString = const JsonEncoder.withIndent('  ').convert(backup);

      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups');

      // Create backups directory if it doesn't exist
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'student_notepad_backup_$timestamp.json';
      final file = File('${backupDir.path}/$fileName');

      await file.writeAsString(jsonString);
      debugPrint('Backup exported to: ${file.path}');

      return file;
    } catch (e) {
      debugPrint('Error exporting backup: $e');
      rethrow;
    }
  }

  // Share backup via platform share dialog
  Future<void> shareBackup() async {
    try {
      final file = await exportBackupToFile();

      // Share the backup file using standard modern share_plus syntax
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'StudentNotepad Pro Backup',
        text:
            'Here is my StudentNotepad backup file. Import this to restore all notes and notebooks.',
      );

      debugPrint('Backup shared successfully');
    } catch (e) {
      debugPrint('Error sharing backup: $e');
      rethrow;
    }
  }

  // Restore from backup data (Overwrites database cleanly)
  Future<Map<String, dynamic>> restoreFromBackup(
      Map<String, dynamic> backup) async {
    try {
      // Validate backup format
      if (!backup.containsKey('version') ||
          !backup.containsKey('notes') ||
          !backup.containsKey('notebooks')) {
        throw Exception('Invalid backup format');
      }

      debugPrint('Restoring backup version: ${backup['version']}');
      debugPrint(
          'Restoring ${backup['total_notes']} notes and ${backup['total_notebooks']} notebooks');

      // Get existing data for comparison
      final existingNotes = await _databaseService.getAllNotes();
      final existingNotebooks = await _databaseService.getAllNotebooks();

      int restoredNotes = 0;
      int restoredNotebooks = 0;
      int skippedNotes = 0;

      // Clear existing data cleanly before replacing
      for (var note in existingNotes) {
        await _databaseService.deleteNote(note.id);
      }

      for (var notebook in existingNotebooks) {
        await _databaseService.deleteNotebook(notebook.id);
      }

      // Restore notebooks first (due to foreign key dependencies if any)
      final notebooks = (backup['notebooks'] as List)
          .map((nb) => Notebook.fromJson(nb as Map<String, dynamic>))
          .toList();

      for (var notebook in notebooks) {
        await _databaseService.insertNotebook(notebook);
        restoredNotebooks++;
      }

      // Restore notes
      final notes = (backup['notes'] as List)
          .map((n) => Note.fromJson(n as Map<String, dynamic>))
          .toList();

      for (var note in notes) {
        await _databaseService.insertNote(note);
        restoredNotes++;
      }

      final result = {
        'success': true,
        'restored_notes': restoredNotes,
        'restored_notebooks': restoredNotebooks,
        'skipped_notes': skippedNotes,
        'timestamp': DateTime.now().toIso8601String(),
      };

      debugPrint(
          'Restore completed: $restoredNotes notes, $restoredNotebooks notebooks');
      return result;
    } catch (e) {
      debugPrint('Error restoring backup: $e');
      rethrow;
    }
  }

  // Restore from a backup file
  Future<Map<String, dynamic>> restoreFromFile(File file) async {
    try {
      if (!await file.exists()) {
        throw Exception('Backup file not found');
      }

      final jsonString = await file.readAsString();
      final backup = jsonDecode(jsonString) as Map<String, dynamic>;

      return await restoreFromBackup(backup);
    } catch (e) {
      debugPrint('Error restoring from file: $e');
      rethrow;
    }
  }

  // Pick a backup file using file picker (Refactored safely for v11+)
  Future<Map<String, dynamic>?> pickAndRestoreBackup() async {
  try {
    // FIX: Changed 'FilePicker.pickFiles' to 'FilePicker.platform.pickFiles'
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    // Safely check if result is valid and a real local file path exists
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      return await restoreFromFile(file);
    }

    debugPrint('User canceled file selection or path was null.');
    return null;
  } catch (e) {
    debugPrint('Error picking backup file: $e');
    rethrow;
  }
}


  // Auto backup (save to local storage automatically)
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
      debugPrint('Auto backup completed');
    } catch (e) {
      debugPrint('Error auto backing up: $e');
    }
  }

  // Load the last auto backup
  Future<Map<String, dynamic>?> loadAutoBackup() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/backups/auto_backup.json');

      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final backup = jsonDecode(jsonString) as Map<String, dynamic>;

        debugPrint('Auto backup loaded from: ${file.path}');
        debugPrint(
            'Backup contains: ${backup['total_notes']} notes, ${backup['total_notebooks']} notebooks');

        return backup;
      } else {
        debugPrint('No auto backup found');
      }
    } catch (e) {
      debugPrint('Error loading auto backup: $e');
    }
    return null;
  }

  // Get list of available backups
  Future<List<Map<String, dynamic>>> getAvailableBackups() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups');

      if (!await backupDir.exists()) {
        return [];
      }

      final files = await backupDir.list().toList();
      final backups = <Map<String, dynamic>>[];

      for (var entity in files) {
        if (entity is File && entity.path.endsWith('.json')) {
          final stat = await entity.stat();
          backups.add({
            'path': entity.path,
            'name': entity.uri.pathSegments.last,
            'size': stat.size,
            'modified': stat.modified.toIso8601String(),
          });
        }
      }

      // Sort by modified date (newest first)
      backups.sort((a, b) {
        final aDate = DateTime.parse(a['modified']);
        final bDate = DateTime.parse(b['modified']);
        return bDate.compareTo(aDate);
      });

      return backups;
    } catch (e) {
      debugPrint('Error getting available backups: $e');
      return [];
    }
  }

  // Delete a specific backup file
  Future<void> deleteBackup(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        debugPrint('Backup deleted: $path');
      }
    } catch (e) {
      debugPrint('Error deleting backup: $e');
      rethrow;
    }
  }

  // Delete all backups
  Future<void> deleteAllBackups() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups');

      if (await backupDir.exists()) {
        await backupDir.delete(recursive: true);
        debugPrint('All backups deleted');
      }
    } catch (e) {
      debugPrint('Error deleting all backups: $e');
      rethrow;
    }
  }

  // Get backup statistics
  Future<Map<String, dynamic>> getBackupStats() async {
    try {
      final backups = await getAvailableBackups();
      final autoBackup = await loadAutoBackup();

      int totalSize = 0;
      for (var backup in backups) {
        totalSize += (backup['size'] as int);
      }

      return {
        'total_backups': backups.length,
        'total_size': totalSize,
        'auto_backup_exists': autoBackup != null,
        'last_auto_backup': autoBackup?['timestamp'],
        'backups': backups,
      };
    } catch (e) {
      debugPrint('Error getting backup stats: $e');
      return {
        'total_backups': 0,
        'total_size': 0,
        'auto_backup_exists': false,
        'last_auto_backup': null,
        'backups': [],
      };
    }
  }

  // Schedule automatic backups
  Future<void> scheduleAutoBackup() async {
    try {
      await autoBackup();
      debugPrint('Auto backup scheduled');
    } catch (e) {
      debugPrint('Error scheduling auto backup: $e');
    }
  }

  // Validate backup file integrity
  Future<bool> validateBackupFile(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return false;

      final jsonString = await file.readAsString();
      final backup = jsonDecode(jsonString) as Map<String, dynamic>;

      // Check required fields
      final requiredFields = ['version', 'notes', 'notebooks', 'timestamp'];
      for (var field in requiredFields) {
        if (!backup.containsKey(field)) return false;
      }

      // Validate notes array
      final notes = backup['notes'] as List;
      for (var note in notes) {
        if (note is! Map<String, dynamic>) return false;
        if (!note.containsKey('id') || !note.containsKey('title')) return false;
      }

      // Validate notebooks array
      final notebooks = backup['notebooks'] as List;
      for (var notebook in notebooks) {
        if (notebook is! Map<String, dynamic>) return false;
        if (!notebook.containsKey('id') || !notebook.containsKey('name'))
          return false;
      }

      return true;
    } catch (e) {
      debugPrint('Error validating backup: $e');
      return false;
    }
  }

  // Export specific notes only
  Future<File> exportSelectedNotes(List<String> noteIds) async {
    try {
      final allNotes = await _databaseService.getAllNotes();
      final selectedNotes =
          allNotes.where((note) => noteIds.contains(note.id)).toList();

      final backup = {
        'version': '1.0.0',
        'app_name': 'StudentNotepad Pro',
        'timestamp': DateTime.now().toIso8601String(),
        'total_notes': selectedNotes.length,
        'notes': selectedNotes.map((n) => n.toJson()).toList(),
        'notebooks': [],
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(backup);

      final directory = await getApplicationDocumentsDirectory();
      final fileName =
          'selected_notes_${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File('${directory.path}/$fileName');

      await file.writeAsString(jsonString);
      debugPrint('Selected notes exported: ${selectedNotes.length} notes');

      return file;
    } catch (e) {
      debugPrint('Error exporting selected notes: $e');
      rethrow;
    }
  }

  // Merge backup with existing data (Fixed collection matching logic)
  Future<Map<String, dynamic>> mergeBackup(Map<String, dynamic> backup) async {
    try {
      int mergedNotes = 0;
      int mergedNotebooks = 0;
      int skippedNotes = 0;

      // Merge notebooks
      final notebooks = (backup['notebooks'] as List)
          .map((nb) => Notebook.fromJson(nb as Map<String, dynamic>))
          .toList();

      final existingNotebooks = await _databaseService.getAllNotebooks();

      for (var notebook in notebooks) {
        final exists = existingNotebooks.any((n) => n.id == notebook.id);
        if (!exists) {
          await _databaseService.insertNotebook(notebook);
          mergedNotebooks++;
        }
      }

      // Merge notes
      final notes = (backup['notes'] as List)
          .map((n) => Note.fromJson(n as Map<String, dynamic>))
          .toList();

      final existingNotes = await _databaseService.getAllNotes();

      for (var note in notes) {
        // Correctly lookup match or return null if it's new
        final existingNoteMatch = existingNotes.any((n) => n.id == note.id);

        if (existingNoteMatch) {
          final existingNote = existingNotes.firstWhere((n) => n.id == note.id);
          // Note already exists, keep the most recently updated one
          if (note.updatedAt.isAfter(existingNote.updatedAt)) {
            await _databaseService.updateNote(note);
            mergedNotes++;
          } else {
            skippedNotes++;
          }
        } else {
          // New note, insert it
          await _databaseService.insertNote(note);
          mergedNotes++;
        }
      }

      final result = {
        'success': true,
        'merged_notes': mergedNotes,
        'merged_notebooks': mergedNotebooks,
        'skipped_notes': skippedNotes,
        'timestamp': DateTime.now().toIso8601String(),
      };

      debugPrint(
          'Backup merged: $mergedNotes notes, $mergedNotebooks notebooks, $skippedNotes skipped');
      return result;
    } catch (e) {
      debugPrint('Error merging backup: $e');
      rethrow;
    }
  }
}
