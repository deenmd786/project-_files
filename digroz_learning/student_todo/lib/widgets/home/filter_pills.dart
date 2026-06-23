import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/constants.dart';

class FilterPillsSection extends StatelessWidget {
  final String viewMode;
  final Function(String) onViewModeChanged;

  const FilterPillsSection({
    super.key,
    required this.viewMode,
    required this.onViewModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 50,
        child: ListView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
          children: [
            _buildPill(context, 'All', Icons.all_inbox_rounded, Theme.of(context).colorScheme.primary),
            _buildPill(context, 'Today', Icons.today_rounded, Theme.of(context).colorScheme.secondary),
            _buildPill(context, 'Upcoming', Icons.upcoming_rounded, Theme.of(context).colorScheme.tertiary),
            _buildPill(context, 'Overdue', Icons.warning_rounded, Theme.of(context).colorScheme.error),
            _buildPill(context, 'Completed', Icons.check_circle_rounded, const Color(0xFF4CAF50)), 
          ],
        ),
      ),
    );
  }

  Widget _buildPill(BuildContext context, String title, IconData icon, Color color) {
    bool isSelected = viewMode == title || (viewMode == AppConstants.viewModes.first && title == 'All');
    
    final textColor = isSelected 
        ? (color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white) 
        : Theme.of(context).colorScheme.onSurface;
        
    final unselectedIconColor = isSelected ? textColor : color;

    return GestureDetector(
      onTap: () {
        onViewModeChanged(isSelected ? AppConstants.viewModes.first : title);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: isSelected ? color : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? color : Theme.of(context).dividerColor.withOpacity(0.1),
            width: 1.5,
          ),
          boxShadow: isSelected ? [
            BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))
          ] : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: unselectedIconColor, size: 20),
            const SizedBox(width: 8),
            Text(
              title, 
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold, 
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
  }
}