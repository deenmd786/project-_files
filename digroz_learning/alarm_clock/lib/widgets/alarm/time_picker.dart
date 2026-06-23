import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomTimePicker extends StatefulWidget {
  final int hour;
  final int minute;
  final Function(int) onHourChanged;
  final Function(int) onMinuteChanged;

  const CustomTimePicker({
    super.key,
    required this.hour,
    required this.minute,
    required this.onHourChanged,
    required this.onMinuteChanged,
  });

  @override
  State<CustomTimePicker> createState() => _CustomTimePickerState();
}

class _CustomTimePickerState extends State<CustomTimePicker> {
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;
  
  // Track the current selection to update UI dynamically
  late int _currentHour;
  late int _currentMinute;

  @override
  void initState() {
    super.initState();
    _currentHour = widget.hour;
    _currentMinute = widget.minute;
    _hourController = FixedExtentScrollController(initialItem: widget.hour);
    _minuteController = FixedExtentScrollController(initialItem: widget.minute);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 240,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
          width: 1,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // --- HIGHLIGHT OVERLAY ---
          Container(
            height: 64,
            decoration: BoxDecoration(
              color: isDark 
                  ? Colors.white.withOpacity(0.08) 
                  : Theme.of(context).colorScheme.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          
          // --- SHADER MASK FOR SMOOTH TOP/BOTTOM FADING ---
          ShaderMask(
            shaderCallback: (Rect bounds) {
              return LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(1),
                  Colors.black.withOpacity(1),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.2, 0.8, 1.0],
              ).createShader(bounds);
            },
            blendMode: BlendMode.dstIn,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // HOUR WHEEL
                Expanded(
                  child: _buildScrollWheel(
                    controller: _hourController,
                    itemCount: 24,
                    currentIndex: _currentHour,
                    label: 'HR',
                    onChanged: (val) {
                      setState(() => _currentHour = val);
                      widget.onHourChanged(val);
                    },
                  ),
                ),

                // CENTER COLON
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    ':',
                    style: GoogleFonts.poppins(
                      fontSize: 40,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),

                // MINUTE WHEEL
                Expanded(
                  child: _buildScrollWheel(
                    controller: _minuteController,
                    itemCount: 60,
                    currentIndex: _currentMinute,
                    label: 'MIN',
                    onChanged: (val) {
                      setState(() => _currentMinute = val);
                      widget.onMinuteChanged(val);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollWheel({
    required FixedExtentScrollController controller,
    required int itemCount,
    required int currentIndex,
    required Function(int) onChanged,
    required String label,
  }) {
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 64,
      physics: const FixedExtentScrollPhysics(),
      perspective: 0.005,
      diameterRatio: 1.2,
      useMagnifier: true,
      magnification: 1.1,
      onSelectedItemChanged: (index) {
        HapticFeedback.selectionClick();
        onChanged(index);
      },
      childDelegate: ListWheelChildLoopingListDelegate(
        children: List.generate(itemCount, (index) {
          final isSelected = index == currentIndex;

          return Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                // Animated Text Style for smooth zooming/color shifting
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOut,
                  style: GoogleFonts.poppins(
                    fontSize: isSelected ? 40 : 30,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                    letterSpacing: -1,
                  ),
                  child: Text(index.toString().padLeft(2, '0')),
                ),
                const SizedBox(width: 4),
                // Animated Label that only appears on the selected item
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: isSelected ? 1.0 : 0.0,
                  child: Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}