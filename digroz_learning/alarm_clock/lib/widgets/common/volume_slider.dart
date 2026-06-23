import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Added for Haptic Feedback
import 'package:google_fonts/google_fonts.dart';
import '../../config/constants.dart';

class VolumeSliderWidget extends StatelessWidget {
  final double volume;
  final Function(double) onChanged;
  final Color? activeColor;
  final bool showLabel;
  
  const VolumeSliderWidget({
    super.key,
    required this.volume,
    required this.onChanged,
    this.activeColor,
    this.showLabel = true,
  });
  
  @override
  Widget build(BuildContext context) {
    final color = activeColor ?? AppConstants.alarmColor;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: color.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showLabel)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Volume',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${(volume * 100).round()}%',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          if (showLabel) const SizedBox(height: 16),
          Row(
            children: [
              // Volume Down Button
              IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  final newVolume = (volume - AppConstants.volumeStep)
                      .clamp(AppConstants.minVolume, AppConstants.maxVolume);
                  onChanged(newVolume);
                },
                icon: Icon(
                  volume <= AppConstants.minVolume
                      ? Icons.volume_mute_rounded
                      : Icons.volume_down_rounded,
                  color: volume <= AppConstants.minVolume
                      ? Colors.grey.withOpacity(0.5)
                      : color.withOpacity(0.7),
                ),
              ),
              
              // Custom Slider
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: color,
                    inactiveTrackColor: color.withOpacity(0.15),
                    thumbColor: color,
                    overlayColor: color.withOpacity(0.15),
                    trackHeight: 6,
                    trackShape: const RoundedRectSliderTrackShape(),
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 12,
                      elevation: 6, // Adds a drop shadow to the thumb
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 24,
                    ),
                  ),
                  child: Slider(
                    value: volume,
                    min: AppConstants.minVolume,
                    max: AppConstants.maxVolume,
                    divisions: 100, // Smoother sliding than 10
                    onChanged: onChanged,
                    onChangeEnd: (_) {
                      // Haptic pop when the user lets go of the slider
                      HapticFeedback.selectionClick(); 
                    },
                  ),
                ),
              ),
              
              // Volume Up Button
              IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  final newVolume = (volume + AppConstants.volumeStep)
                      .clamp(AppConstants.minVolume, AppConstants.maxVolume);
                  onChanged(newVolume);
                },
                icon: Icon(
                  Icons.volume_up_rounded,
                  color: volume >= AppConstants.maxVolume
                      ? color
                      : color.withOpacity(0.7),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Quick volume presets
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [0.25, 0.5, 0.75, 1.0].map((preset) {
              final isActive = (volume - preset).abs() < 0.05;
              
              return Material(
                color: isActive ? color.withOpacity(0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onChanged(preset);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isActive ? color.withOpacity(0.5) : Colors.grey.withOpacity(0.2),
                        width: isActive ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      '${(preset * 100).round()}%',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                        color: isActive
                            ? color
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}