import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class CustomDatePicker extends StatefulWidget {
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final Function(DateTime)? onDateSelected;
  final Function(DateTime)? onTimeSelected;
  
  const CustomDatePicker({
    super.key,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    this.onDateSelected,
    this.onTimeSelected,
  });
  
  @override
  State<CustomDatePicker> createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<CustomDatePicker> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  
  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _selectedTime = TimeOfDay.fromDateTime(_selectedDate!);
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceTint = Theme.of(context).colorScheme.surfaceVariant.withOpacity(isDark ? 0.3 : 0.6);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(32), // Premium heavy rounding
        border: Border.all(color: Theme.of(context).dividerColor.withOpacity(isDark ? 0.1 : 0.05)),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(isDark ? 0.1 : 0.05),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Date & Time',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900, // Punchier typography
              letterSpacing: -0.5,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ).animate().fadeIn(delay: 50.ms).slideX(begin: -0.1),
          const SizedBox(height: 24),
          
          _buildSelectorTile(
            context: context,
            icon: Icons.calendar_month_rounded,
            label: _formatDate(_selectedDate!),
            surfaceTint: surfaceTint,
            onTap: _selectDate,
          ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
          
          const SizedBox(height: 16),
          
          _buildSelectorTile(
            context: context,
            icon: Icons.access_time_filled_rounded,
            label: _selectedTime?.format(context) ?? 'Select time',
            surfaceTint: surfaceTint,
            onTap: _selectTime,
          ).animate().fadeIn(delay: 150.ms).slideX(begin: -0.1),
          
          const SizedBox(height: 32),
          _buildActionButtons().animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms, curve: Curves.easeOutCubic).scale(begin: const Offset(0.95, 0.95));
  }

  // Unified, sleek animated list tiles for selectors
  Widget _buildSelectorTile({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color surfaceTint,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: surfaceTint,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).dividerColor.withOpacity(0.05),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22),
            const SizedBox(width: 16),
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.chevron_right_rounded, size: 16, color: Theme.of(context).colorScheme.primary),
            ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: widget.firstDate ?? DateTime.now(),
      lastDate: widget.lastDate ?? DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Theme.of(context).colorScheme.primary, 
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      setState(() => _selectedDate = date);
      widget.onDateSelected?.call(date);
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Theme.of(context).colorScheme.primary, 
            ),
          ),
          child: child!,
        );
      },
    );
    if (time != null) {
      setState(() => _selectedTime = time);
      if (_selectedDate != null) {
        final dateTime = DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
          time.hour,
          time.minute,
        );
        widget.onTimeSelected?.call(dateTime);
      }
    }
  }
  
  Widget _buildActionButtons() {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final textColor = primaryColor.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;

    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: () {
              setState(() {
                _selectedDate = null;
                _selectedTime = null;
              });
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30), // Pill Shape
              ),
            ),
            child: Text('Clear', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              if (_selectedDate != null && _selectedTime != null) {
                final dateTime = DateTime(
                  _selectedDate!.year,
                  _selectedDate!.month,
                  _selectedDate!.day,
                  _selectedTime!.hour,
                  _selectedTime!.minute,
                );
                widget.onDateSelected?.call(dateTime);
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: textColor, 
              padding: const EdgeInsets.symmetric(vertical: 18),
              elevation: 4,
              shadowColor: primaryColor.withOpacity(0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30), // Pill Shape
              ),
            ),
            child: const Text('Confirm', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          ),
        ),
      ],
    );
  }
  
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Today';
    }
    final tomorrow = now.add(const Duration(days: 1));
    if (date.year == tomorrow.year && date.month == tomorrow.month && date.day == tomorrow.day) {
      return 'Tomorrow';
    }
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}