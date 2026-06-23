import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/alarm_model.dart';
import '../../providers/alarm_provider.dart';
import '../../config/constants.dart';
import '../../config/routes.dart';

class AlarmCardWidget extends StatelessWidget {
  final AlarmModel alarm;
  
  const AlarmCardWidget({super.key, required this.alarm});
  
  @override
  Widget build(BuildContext context) {
    final bool isActive = alarm.isEnabled;

    // --- REUSABLE DELETE LOGIC ---
    // We use this for both the Swipe-to-Delete and the Trash Button
    void executeDelete() {
      final deletedAlarm = alarm; 
      
      context.read<AlarmProvider>().deleteAlarm(alarm.id);
      ScaffoldMessenger.of(context).clearSnackBars(); 
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Alarm deleted', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: Colors.black87,
          duration: const Duration(seconds: 4), 
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppConstants.alarmColor,
            onPressed: () {
              context.read<AlarmProvider>().addAlarm(deletedAlarm); 
            },
          ),
        ),
      );
    }

    return Dismissible(
      key: Key(alarm.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 32),
      ),
      onDismissed: (direction) => executeDelete(),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: isActive ? 1.0 : 0.5,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: isActive 
                    ? AppConstants.alarmColor.withOpacity(0.12)
                    : Colors.black.withOpacity(0.04),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(
              color: isActive
                  ? AppConstants.alarmColor.withOpacity(0.2)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.alarmEditor, arguments: alarm.id);
              },
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // --- LEFT SIDE: Time Block ---
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          alarm.timeString,
                          style: GoogleFonts.poppins(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            color: isActive
                                ? Theme.of(context).colorScheme.onSurface
                                : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                            height: 1.0,
                            letterSpacing: -1,
                          ),
                        ),
                        Text(
                          alarm.period,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isActive ? AppConstants.alarmColor : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(width: 20),
                    
                    // --- MIDDLE: Details Block ---
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (alarm.label.isNotEmpty) ...[
                            Text(
                              alarm.label,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                          ],
                          
                          Text(
                            alarm.repeatDaysString,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          
                          const SizedBox(height: 8),
                          
                          Wrap(
                            spacing: 12,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _buildInfoItem(Icons.music_note_rounded, alarm.soundName),
                              _buildInfoItem(Icons.extension_rounded, alarm.challengeType),
                            ],
                          ),
                          
                          if (isActive && alarm.timeUntilAlarm.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppConstants.alarmColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppConstants.alarmColor.withOpacity(0.2)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.timer_outlined, size: 12, color: AppConstants.alarmColor),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Rings in ${alarm.timeUntilAlarm}',
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        color: AppConstants.alarmColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    
                    const SizedBox(width: 8),
                    
                    // --- RIGHT SIDE: Actions (Toggle + Delete) ---
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Switch.adaptive(
                          value: isActive,
                          onChanged: (bool newValue) async {
                            HapticFeedback.lightImpact();
                            
                            await context.read<AlarmProvider>().toggleAlarm(alarm.id);
                            
                            if (newValue == true && context.mounted) {
                              ScaffoldMessenger.of(context).clearSnackBars();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.alarm_on_rounded, color: Colors.white, size: 20),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Alarm set for ${alarm.timeUntilAlarm} from now',
                                          style: GoogleFonts.inter(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: AppConstants.alarmColor, 
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  duration: const Duration(seconds: 3),
                                  margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
                                ),
                              );
                            }
                          },
                          activeColor: Colors.white,
                          activeTrackColor: AppConstants.alarmColor,
                          inactiveThumbColor: Colors.grey.shade400,
                          inactiveTrackColor: Colors.grey.shade200,
                        ),
                        
                        // 🔴 NEW: Explicit Delete Button
                        IconButton(
                          onPressed: executeDelete,
                          icon: Icon(
                            Icons.delete_outline_rounded, 
                            color: Colors.redAccent.withOpacity(0.8),
                            size: 26,
                          ),
                          tooltip: 'Delete Alarm',
                          splashRadius: 24,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade500),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}