import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart'; 
// 🟢 IMPORT GOOGLE ADS
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../providers/sound_provider.dart';
import '../config/constants.dart';

// 🟢 IMPORT YOUR AD MANAGER UTILITY
import '../utils/ad_manager.dart';

class SoundPickerScreen extends StatefulWidget {
  const SoundPickerScreen({super.key});

  @override
  State<SoundPickerScreen> createState() => _SoundPickerScreenState();
}

class _SoundPickerScreenState extends State<SoundPickerScreen> {
  // Local player just for this screen
  final AudioPlayer _previewPlayer = AudioPlayer(); 

  // 🟢 AD VARIABLES
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  
  @override
  void initState() {
    super.initState();
    // 🟢 INITIALIZE AD
    _initBannerAd();
  }

  void _initBannerAd() {
    _bannerAd = AdManager.loadBannerAd(
      onAdLoaded: () {
        if (mounted) {
          setState(() => _isAdLoaded = true);
        }
      },
      onAdFailed: (error) {
        if (mounted) {
          setState(() => _isAdLoaded = false);
        }
      },
    );
  }

  @override
  void dispose() {
    // Stop the sound and free memory when leaving the screen
    _previewPlayer.dispose();
    _bannerAd?.dispose(); // 🟢 CLEAN UP AD MEMORY
    super.dispose();
  }
  
  // FIX: Added 'isCustom' boolean to handle device files vs app assets
  Future<void> _playPreview(String path, bool isCustom) async {
    await _previewPlayer.stop();
    await _previewPlayer.setVolume(1.0);
    
    try {
      if (isCustom) {
        // FIX: If it's a user's file, read directly from the device storage
        await _previewPlayer.play(DeviceFileSource(path));
      } else {
        // If it's an app asset, read from the assets folder
        await _previewPlayer.play(AssetSource('sounds/$path')); 
      }
    } catch (e) {
      debugPrint("Error playing audio preview: $e");
    }
  }
  
  Future<void> _stopPreview() async {
    await _previewPlayer.stop();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Choose Sound',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppConstants.alarmColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: () {
                context.read<SoundProvider>().pickCustomSound();
              },
              icon: const Icon(Icons.add_rounded),
              color: AppConstants.alarmColor,
              tooltip: 'Add custom sound',
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.background,
              Theme.of(context).colorScheme.primary.withOpacity(0.03),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              _buildCategoryFilter(),
              const SizedBox(height: 16),
              Expanded(child: _buildSoundList()),
            ],
          ),
        ),
      ),
      // 🟢 ANCHORED BANNER AD AT THE BOTTOM
      bottomNavigationBar: _isAdLoaded && _bannerAd != null
          ? SafeArea(
              child: SizedBox(
                width: _bannerAd!.size.width.toDouble(),
                height: _bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
  
  Widget _buildCategoryFilter() {
    return Consumer<SoundProvider>(
      builder: (context, provider, child) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: AppConstants.soundCategories.map((category) {
              final isSelected = provider.selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ChoiceChip(
                  label: Text(
                    category,
                    style: GoogleFonts.inter(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (_) => provider.setCategory(category),
                  selectedColor: AppConstants.alarmColor,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  showCheckmark: false,
                  elevation: 0,
                  pressElevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.2),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
  
  Widget _buildSoundList() {
    return Consumer<SoundProvider>(
      builder: (context, provider, child) {
        final sounds = provider.sounds;
        
        if (sounds.isEmpty) {
          return Center(
            child: Text(
              'No sounds found in this category.',
              style: GoogleFonts.inter(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          );
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          itemCount: sounds.length,
          itemBuilder: (context, index) {
            final sound = sounds[index];
            final isPreviewing = provider.previewingSound?.path == sound.path;
            
            // 🟢 REMOVED INLINE AD LOGIC - Returned just the Container
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias, 
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isPreviewing 
                          ? AppConstants.alarmColor 
                          : AppConstants.alarmColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      sound.isCustom ? Icons.audio_file_rounded : Icons.music_note_rounded,
                      color: isPreviewing ? Colors.white : AppConstants.alarmColor,
                    ),
                  ),
                  title: Text(
                    sound.name,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${sound.category}${sound.isCustom ? ' • Custom' : ''}',
                    style: GoogleFonts.inter(
                      fontSize: 13, 
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () async {
                          if (isPreviewing) {
                            await _stopPreview();
                            provider.stopPreview();
                          } else {
                            await _playPreview(sound.path, sound.isCustom);
                            provider.startPreview(sound);
                          }
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isPreviewing 
                                ? Colors.red.withOpacity(0.1) 
                                : AppConstants.alarmColor.withOpacity(0.1),
                          ),
                          child: Icon(
                            isPreviewing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                            color: isPreviewing ? Colors.red : AppConstants.alarmColor,
                            size: 20,
                          ),
                        ),
                      ),
                      if (sound.isCustom)
                        IconButton(
                          onPressed: () => provider.removeCustomSound(sound),
                          icon: const Icon(Icons.delete_outline_rounded, size: 22, color: Colors.redAccent),
                          tooltip: 'Remove custom sound',
                        ),
                    ],
                  ),
                  onTap: () async {
                    await _stopPreview();
                    provider.stopPreview();
                    
                    Navigator.pop(context, {
                      'path': sound.path,
                      'name': sound.name,
                    });
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}