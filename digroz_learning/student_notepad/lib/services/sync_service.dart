import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_model.dart';
import 'database_service.dart';

class SyncService {
  final DatabaseService _databaseService = DatabaseService.instance;
  bool _isSyncing = false;
  DateTime? _lastSyncTime;
  
  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncTime => _lastSyncTime;
  
  SyncService() {
    _loadLastSyncTime();
  }
  
  Future<void> _loadLastSyncTime() async {
    final prefs = await SharedPreferences.getInstance();
    final timeString = prefs.getString('last_sync_time');
    if (timeString != null) {
      _lastSyncTime = DateTime.parse(timeString);
    }
  }
  
  Future<void> _saveLastSyncTime() async {
    final prefs = await SharedPreferences.getInstance();
    _lastSyncTime = DateTime.now();
    await prefs.setString('last_sync_time', _lastSyncTime!.toIso8601String());
  }
  
  Future<void> syncNotes() async {
    if (_isSyncing) return;
    
    _isSyncing = true;
    
    try {
      // Get all local notes
      final localNotes = await _databaseService.getAllNotes();
      
      // Get all local notebooks
      final localNotebooks = await _databaseService.getAllNotebooks();
      
      // Create sync payload
      final syncData = {
        'timestamp': DateTime.now().toIso8601String(),
        'notes': localNotes.map((n) => n.toJson()).toList(),
        'notebooks': localNotebooks.map((nb) => nb.toJson()).toList(),
      };
      
      // In a real implementation, this would sync with a server
      // For now, we'll save to local storage as a sync point
      await _saveSyncPoint(syncData);
      
      await _saveLastSyncTime();
      
      debugPrint('Sync completed successfully');
    } catch (e) {
      debugPrint('Sync error: $e');
      rethrow;
    } finally {
      _isSyncing = false;
    }
  }
  
  Future<void> _saveSyncPoint(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(data);
    await prefs.setString('last_sync_data', jsonString);
  }
  
  Future<Map<String, dynamic>?> getLastSyncData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('last_sync_data');
    if (jsonString != null) {
      return jsonDecode(jsonString);
    }
    return null;
  }
  
  Future<void> resolveConflicts() async {
    try {
      final lastSync = await getLastSyncData();
      if (lastSync == null) return;
      
      final currentNotes = await _databaseService.getAllNotes();
      final syncedNotes = (lastSync['notes'] as List)
          .map((n) => Note.fromJson(n))
          .toList();
      
      // Merge logic - keep the most recently updated version
      for (var syncedNote in syncedNotes) {
        final localNote = currentNotes.firstWhere(
          (n) => n.id == syncedNote.id,
          orElse: () => syncedNote,
        );
        
        if (localNote.updatedAt.isAfter(syncedNote.updatedAt)) {
          // Local version is newer, keep it
          await _databaseService.updateNote(localNote);
        } else {
          // Synced version is newer, update local
          await _databaseService.updateNote(syncedNote);
        }
      }
      
      debugPrint('Conflicts resolved successfully');
    } catch (e) {
      debugPrint('Error resolving conflicts: $e');
    }
  }
  
  Future<bool> needsSync() async {
    if (_lastSyncTime == null) return true;
    
    final difference = DateTime.now().difference(_lastSyncTime!);
    return difference.inMinutes > 5; // Sync every 5 minutes
  }
}