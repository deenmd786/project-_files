import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/sound_provider.dart';
import '../../services/audio_service.dart';
import '../../models/sound_model.dart';
import 'sound_card.dart';
import '../../config/constants.dart';

class SoundListWidget extends StatefulWidget {
  final Function(SoundModel)? onSoundSelected;
  final String? selectedSoundPath;
  
  const SoundListWidget({
    super.key,
    this.onSoundSelected,
    this.selectedSoundPath,
  });
  
  @override
  State<SoundListWidget> createState() => _SoundListWidgetState();
}

class _SoundListWidgetState extends State<SoundListWidget> {
  final AudioService _audioService = AudioService.instance;
  
  @override
  void dispose() {
    _audioService.stopAlarm();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Consumer<SoundProvider>(
      builder: (context, provider, child) {
        final sounds = provider.sounds;
        
        if (sounds.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.music_off_rounded,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'No sounds available',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap + to add custom sounds',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                  ),
                ),
              ],
            ),
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: sounds.length,
          itemBuilder: (context, index) {
            final sound = sounds[index];
            final isSelected = widget.selectedSoundPath == sound.path;
            final isPlaying = provider.previewingSound?.path == sound.path && 
                             provider.isPreviewing;
            
            return SoundCardWidget(
              sound: sound,
              isSelected: isSelected,
              isPlaying: isPlaying,
              onTap: () {
                widget.onSoundSelected?.call(sound);
              },
              onPlay: () {
                if (isPlaying) {
                  _audioService.stopAlarm();
                  provider.stopPreview();
                } else {
                  _audioService.previewSound(sound.path);
                  provider.startPreview(sound);
                }
              },
              onDelete: sound.isCustom
                  ? () => _showDeleteConfirmation(provider, sound)
                  : null,
            );
          },
        );
      },
    );
  }
  
  void _showDeleteConfirmation(SoundProvider provider, SoundModel sound) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        ),
        title: const Text('Delete Sound'),
        content: Text('Are you sure you want to delete "${sound.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.removeCustomSound(sound);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}