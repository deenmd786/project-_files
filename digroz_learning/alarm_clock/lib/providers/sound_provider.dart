import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../models/sound_model.dart';
import '../config/constants.dart';

class SoundProvider extends ChangeNotifier {
  List<SoundModel> _sounds = [];
  String _selectedCategory = 'All';
  SoundModel? _previewingSound;
  bool _isPreviewing = false;
  
  List<SoundModel> get sounds {
    if (_selectedCategory == 'All') return _sounds;
    return _sounds.where((s) => s.category == _selectedCategory).toList();
  }
  String get selectedCategory => _selectedCategory;
  SoundModel? get previewingSound => _previewingSound;
  bool get isPreviewing => _isPreviewing;
  
  SoundProvider() {
    _loadSounds();
  }
  
  void _loadSounds() {
    _sounds = AppConstants.preloadedSounds.map((sound) {
      return SoundModel(
        name: sound['name']!,
        path: sound['file']!,
        category: sound['category']!,
        isCustom: false,
      );
    }).toList();
    notifyListeners();
  }
  
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
  
  Future<SoundModel?> pickCustomSound() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );
      
      if (result != null && result.files.single.path != null) {
        final sourceFile = File(result.files.single.path!);
        final fileName = result.files.single.name;
        
        // Copy to app's documents directory
        final appDir = await getApplicationDocumentsDirectory();
        final soundsDir = Directory('${appDir.path}/custom_sounds');
        
        if (!await soundsDir.exists()) {
          await soundsDir.create(recursive: true);
        }
        
        final destPath = '${soundsDir.path}/$fileName';
        await sourceFile.copy(destPath);
        
        final sound = SoundModel(
          name: fileName.replaceAll(RegExp(r'\.(mp3|wav|aac|ogg)$'), ''),
          path: destPath,
          category: 'Custom',
          isCustom: true,
        );
        
        _sounds.add(sound);
        notifyListeners();
        
        return sound;
      }
    } catch (e) {
      debugPrint('Error picking sound: $e');
    }
    return null;
  }
  
  void removeCustomSound(SoundModel sound) {
    if (sound.isCustom) {
      final file = File(sound.path);
      if (file.existsSync()) {
        file.deleteSync();
      }
      _sounds.remove(sound);
      notifyListeners();
    }
  }
  
  void startPreview(SoundModel sound) {
    _previewingSound = sound;
    _isPreviewing = true;
    notifyListeners();
  }
  
  void stopPreview() {
    _previewingSound = null;
    _isPreviewing = false;
    notifyListeners();
  }
}