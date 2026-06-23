import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/task_model.dart';
import '../../config/constants.dart';

class SubtaskListWidget extends StatelessWidget {
  final List<Subtask> subtasks;
  final VoidCallback onAdd;
  final Function(int, Subtask) onUpdate;
  final Function(int) onDelete;
  
  const SubtaskListWidget({
    super.key,
    required this.subtasks,
    required this.onAdd,
    required this.onUpdate,
    required this.onDelete,
  });
  
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Subtasks',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            // UX UPGRADE: Show a counter if there are subtasks
            if (subtasks.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${subtasks.where((s) => s.isCompleted).length}/${subtasks.length}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        ...subtasks.asMap().entries.map((entry) {
          return _buildSubtaskItem(context, entry.key, entry.value);
        }),
        const SizedBox(height: 8),
        InkWell(
          onTap: onAdd,
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_circle_outline_rounded, color: Theme.of(context).colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Add Subtask', 
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildSubtaskItem(BuildContext context, int index, Subtask subtask) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        // UX UPGRADE: Subtle background for active tasks, transparent for completed ones
        color: subtask.isCompleted
            ? Colors.transparent
            : Theme.of(context).colorScheme.surfaceVariant.withOpacity(isDark ? 0.2 : 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: subtask.isCompleted
              ? Colors.transparent
              : Theme.of(context).dividerColor.withOpacity(0.05),
        ),
      ),
      child: AnimatedOpacity(
        // UX UPGRADE: Smoothly dim the subtask when completed
        duration: const Duration(milliseconds: 300),
        opacity: subtask.isCompleted ? 0.5 : 1.0,
        child: Row(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque, // Expands the tap target area
              onTap: () {
                subtask.isCompleted = !subtask.isCompleted;
                onUpdate(index, subtask);
              },
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle, // Circular checkboxes for consistency
                    color: subtask.isCompleted
                        ? Theme.of(context).colorScheme.primary
                        : Colors.transparent,
                    border: Border.all(
                      color: subtask.isCompleted
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: subtask.isCompleted
                      ? Icon(Icons.check_rounded, size: 14, color: Theme.of(context).colorScheme.onPrimary)
                          .animate().scale(duration: 250.ms, curve: Curves.easeOutBack)
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                initialValue: subtask.title,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'What needs to be done?',
                  hintStyle: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
                    fontSize: AppConstants.fontSizeS,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  isDense: true,
                ),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  decoration: subtask.isCompleted ? TextDecoration.lineThrough : null,
                  color: subtask.isCompleted 
                      ? Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.6)
                      : Theme.of(context).colorScheme.onSurface,
                ),
                onChanged: (value) {
                  subtask.title = value;
                  onUpdate(index, subtask);
                },
              ),
            ),
            IconButton(
              onPressed: () => onDelete(index),
              icon: Icon(Icons.close_rounded, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              splashRadius: 20,
              tooltip: 'Remove subtask',
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.05); // Smooth entrance animation
  }
}