import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_alarm/widgets/alarm/time_picker.dart';
import '../providers/alarm_provider.dart';
import '../widgets/alarm_editor/editor_components.dart'; 
import '../config/constants.dart';
import '../config/routes.dart';
import '../models/alarm_model.dart';

class AlarmEditorScreen extends StatefulWidget {
  final int? alarmId;
  const AlarmEditorScreen({super.key, this.alarmId});

  @override
  State<AlarmEditorScreen> createState() => _AlarmEditorScreenState();
}

class _AlarmEditorScreenState extends State<AlarmEditorScreen> {
  int _hour = 7;
  int _minute = 0;
  List<int> _repeatDays = [1, 2, 3, 4, 5, 6, 7];
  String _soundPath = 'default_alarm.mp3';
  String _soundName = 'Classic Alarm';
  double _volume = 0.8;
  bool _isVibrationEnabled = true;
  bool _isSnoozeEnabled = true;
  int _snoozeMinutes = 5;
  String _challengeType = 'Math Problems';
  String _challengeDifficulty = 'Medium';
  bool _isGradualVolume = false;
  String _label = '';
  bool _isEditing = false;

  late TextEditingController _labelController;

  @override
  void initState() {
    super.initState();
    
    // Safety fallback for defaults
    if (!AppConstants.challengeTypes.contains(_challengeType)) {
      _challengeType = AppConstants.challengeTypes.first;
    }
    
    _labelController = TextEditingController(text: _label);
    if (widget.alarmId != null) {
      _loadAlarm();
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  void _loadAlarm() {
    final alarm = context.read<AlarmProvider>().getAlarmById(widget.alarmId!);
    if (alarm != null) {
      setState(() {
        _isEditing = true;
        _hour = alarm.hour;
        _minute = alarm.minute;
        _repeatDays = alarm.repeatDays;
        _soundPath = alarm.soundPath;
        _soundName = alarm.soundName;
        _volume = alarm.volume;
        _isVibrationEnabled = alarm.isVibrationEnabled;
        _isSnoozeEnabled = alarm.isSnoozeEnabled;
        _snoozeMinutes = alarm.snoozeMinutes;
        
        // Load safely
        _challengeType = AppConstants.challengeTypes.contains(alarm.challengeType) 
            ? alarm.challengeType 
            : AppConstants.challengeTypes.first;
            
        _challengeDifficulty = AppConstants.difficultyLevels.contains(alarm.challengeDifficulty)
            ? alarm.challengeDifficulty
            : 'Medium';
            
        _isGradualVolume = alarm.isGradualVolume;
        _label = alarm.label;
        _labelController.text = _label;
      });
    }
  }

  void _selectTimeDirectly(BuildContext context) {
    int tempHour = _hour;
    int tempMinute = _minute;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
          ),
          padding: const EdgeInsets.only(top: 24, bottom: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Set Alarm Time',
                style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 24),
              CustomTimePicker(
                hour: _hour,
                minute: _minute,
                onHourChanged: (val) => tempHour = val,
                onMinuteChanged: (val) => tempMinute = val,
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _hour = tempHour;
                      _minute = tempMinute;
                    });
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.alarmColor,
                    minimumSize: const Size(double.infinity, 56),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text('Confirm', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 1)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close_rounded, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Edit Alarm' : 'New Alarm',
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: TextButton(
              onPressed: _saveAlarm,
              style: TextButton.styleFrom(
                foregroundColor: AppConstants.alarmColor,
                textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              child: const Text('Save'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHugeTimeDisplay(),
              const SizedBox(height: 32),
              _buildLabelField(),
              const SizedBox(height: 24),
              _buildRepeatDays(),
              const SizedBox(height: 24),
              const SectionTitleWidget(title: 'Sound & Volume'),
              SettingsCardWidget(children: [
                _buildSoundSelector(),
                const Divider(height: 1, indent: 56),
                _buildVolumeSlider(),
              ]),
              const SizedBox(height: 24),
              const SectionTitleWidget(title: 'Wake-Up Challenge'),
              SettingsCardWidget(children: [
                _buildChallengeSettings(),
              ]),
              const SizedBox(height: 24),
              const SectionTitleWidget(title: 'Advanced'),
              SettingsCardWidget(children: [
                _buildAdvancedSettings(),
              ]),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // --- INTERNAL WIDGET BUILDERS ---

  Widget _buildHugeTimeDisplay() {
    final timeOfDay = TimeOfDay(hour: _hour, minute: _minute);
    final String formattedTime = timeOfDay.format(context);
    final parts = formattedTime.split(' ');
    final timeStr = parts[0];
    final periodStr = parts.length > 1 ? parts[1] : '';

    return Center(
      child: GestureDetector(
        onTap: () => _selectTimeDirectly(context),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
          decoration: BoxDecoration(
            color: AppConstants.alarmColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppConstants.alarmColor.withOpacity(0.3), width: 2),
          ),
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    timeStr,
                    style: GoogleFonts.poppins(fontSize: 64, fontWeight: FontWeight.w700, color: AppConstants.alarmColor, letterSpacing: -2),
                  ),
                  if (periodStr.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(periodStr, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, color: AppConstants.alarmColor.withOpacity(0.8))),
                  ]
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit_rounded, size: 16, color: AppConstants.alarmColor.withOpacity(0.8)),
                  const SizedBox(width: 8),
                  Text('Tap to enter time', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppConstants.alarmColor.withOpacity(0.8))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabelField() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextField(
        controller: _labelController,
        onChanged: (value) => _label = value,
        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface),
        decoration: InputDecoration(
          labelText: 'Alarm Label',
          labelStyle: GoogleFonts.inter(color: Colors.grey.shade500),
          prefixIcon: Icon(Icons.label_outline_rounded, color: AppConstants.alarmColor),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildRepeatDays() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitleWidget(title: 'Repeat Days'),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: AppConstants.weekDays.entries.map((entry) {
            final isSelected = _repeatDays.contains(entry.key);
            return GestureDetector(
              onTap: () {
                setState(() {
                  isSelected ? _repeatDays.remove(entry.key) : _repeatDays.add(entry.key);
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: isSelected ? AppConstants.alarmColor : Theme.of(context).colorScheme.surface,
                  shape: BoxShape.circle,
                  boxShadow: isSelected ? [BoxShadow(color: AppConstants.alarmColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
                ),
                child: Center(
                  child: Text(
                    entry.value,
                    style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSoundSelector() {
    return InkWell(
      onTap: () async {
        final result = await Navigator.pushNamed(context, AppRoutes.soundPicker);
        if (result != null && result is Map) {
          setState(() {
            _soundPath = result['path'];
            _soundName = result['name'];
          });
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppConstants.alarmColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.music_note_rounded, color: AppConstants.alarmColor, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ringtone', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface)),
                  const SizedBox(height: 2),
                  Text(_soundName, style: GoogleFonts.inter(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildVolumeSlider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.volume_down_rounded, color: Colors.grey.shade500, size: 24),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppConstants.alarmColor, inactiveTrackColor: AppConstants.alarmColor.withOpacity(0.2),
                thumbColor: AppConstants.alarmColor, overlayColor: AppConstants.alarmColor.withOpacity(0.1), trackHeight: 4.0,
              ),
              child: Slider(value: _volume, min: 0, max: 1, onChanged: (value) => setState(() => _volume = value)),
            ),
          ),
          Icon(Icons.volume_up_rounded, color: Colors.grey.shade500, size: 24),
        ],
      ),
    );
  }

  Widget _buildChallengeSettings() {
    final safeChallengeType = AppConstants.challengeTypes.contains(_challengeType) 
        ? _challengeType 
        : AppConstants.challengeTypes.first;
        
    final safeDifficulty = AppConstants.difficultyLevels.contains(_challengeDifficulty) 
        ? _challengeDifficulty 
        : 'Medium';

    return Column(
      children: [
        // 🔴 FIX: Wrapped inside Material to stop the console crash logs!
        Material(
          color: Colors.transparent,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppConstants.alarmColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.extension_rounded, color: AppConstants.alarmColor, size: 22),
            ),
            title: Text('Type', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500)),
            trailing: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: safeChallengeType, 
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade500),
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppConstants.alarmColor),
                items: AppConstants.challengeTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                onChanged: (value) { if (value != null) setState(() => _challengeType = value); },
              ),
            ),
          ),
        ),
        const Divider(height: 1, indent: 56),
        // 🔴 FIX: Wrapped inside Material
        Material(
          color: Colors.transparent,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: const SizedBox(width: 42),
            title: Text('Difficulty', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500)),
            trailing: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: safeDifficulty, 
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade500),
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppConstants.alarmColor),
                items: AppConstants.difficultyLevels.map((level) => DropdownMenuItem(value: level, child: Text(level))).toList(),
                onChanged: (value) { if (value != null) setState(() => _challengeDifficulty = value); },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdvancedSettings() {
    return Column(
      children: [
        CustomSwitchWidget(
          title: 'Vibrate', icon: Icons.vibration_rounded, value: _isVibrationEnabled,
          onChanged: (v) => setState(() => _isVibrationEnabled = v),
        ),
        const Divider(height: 1, indent: 56),
        CustomSwitchWidget(
          title: 'Snooze', icon: Icons.snooze_rounded, value: _isSnoozeEnabled,
          onChanged: (v) => setState(() => _isSnoozeEnabled = v),
        ),
        if (_isSnoozeEnabled) ...[
          const Divider(height: 1, indent: 56),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: const SizedBox(width: 42),
            title: Text('Snooze Duration', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500)),
            trailing: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _snoozeMinutes,
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade500),
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppConstants.alarmColor),
                items: [5, 10, 15, 20, 30].map((min) => DropdownMenuItem(value: min, child: Text('$min min'))).toList(),
                onChanged: (value) { if (value != null) setState(() => _snoozeMinutes = value); },
              ),
            ),
          ),
        ],
        const Divider(height: 1, indent: 56),
        CustomSwitchWidget(
          title: 'Gradual Volume', icon: Icons.trending_up_rounded, value: _isGradualVolume,
          onChanged: (v) => setState(() => _isGradualVolume = v),
        ),
      ],
    );
  }

  // --- SAVE LOGIC ---
  void _saveAlarm() async {
    final provider = context.read<AlarmProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    AlarmModel? savedAlarm;

    // Force safe variables into storage
    final finalChallengeType = AppConstants.challengeTypes.contains(_challengeType) 
        ? _challengeType 
        : AppConstants.challengeTypes.first;
        
    final finalDifficulty = AppConstants.difficultyLevels.contains(_challengeDifficulty) 
        ? _challengeDifficulty 
        : 'Medium';

    if (_isEditing && widget.alarmId != null) {
      final existing = provider.getAlarmById(widget.alarmId!);
      if (existing != null) {
        final updated = existing.copyWith(
          hour: _hour, minute: _minute, repeatDays: _repeatDays, soundPath: _soundPath, soundName: _soundName,
          volume: _volume, isVibrationEnabled: _isVibrationEnabled, isSnoozeEnabled: _isSnoozeEnabled,
          snoozeMinutes: _snoozeMinutes, challengeType: finalChallengeType, challengeDifficulty: finalDifficulty,
          isGradualVolume: _isGradualVolume, label: _label,
        );
        await provider.updateAlarm(updated);
        savedAlarm = updated;
      }
    } else {
      savedAlarm = await provider.createAlarm(
        hour: _hour, minute: _minute, repeatDays: _repeatDays, soundPath: _soundPath, soundName: _soundName,
        volume: _volume, isVibrationEnabled: _isVibrationEnabled, isSnoozeEnabled: _isSnoozeEnabled,
        snoozeMinutes: _snoozeMinutes, challengeType: finalChallengeType, challengeDifficulty: finalDifficulty,
        isGradualVolume: _isGradualVolume, label: _label,
      );
    }

    if (!mounted) return;

    if (savedAlarm != null && savedAlarm.isEnabled) {
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.alarm_on_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text('Alarm set for ${savedAlarm.timeUntilAlarm} from now', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600))),
            ],
          ),
          behavior: SnackBarBehavior.floating, backgroundColor: AppConstants.alarmColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 3), margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
        ),
      );
    }
    navigator.pop();
  }
}