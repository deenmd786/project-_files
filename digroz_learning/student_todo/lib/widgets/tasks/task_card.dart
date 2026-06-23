import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../providers/category_provider.dart';
import '../common/priority_badge.dart';
import '../../config/constants.dart';
import '../../config/routes.dart';

class TaskCardWidget extends StatelessWidget {
  final Task task;
  
  const TaskCardWidget({super.key, required this.task});

  // UX UPGRADE: Unified delete handler with dynamic data and an Undo action
  void _handleDelete(BuildContext context) {
    final taskProvider = context.read<TaskProvider>();
    final deletedTask = task; // Store the exact task data before deleting

    // 1. Delete the task
    taskProvider.deleteTask(deletedTask.id);

    // 2. Clear any existing snackbars so they don't pile up
    ScaffoldMessenger.of(context).clearSnackBars();

    // 3. Show the dynamic SnackBar with Undo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${deletedTask.title.isEmpty ? 'Untitled Task' : deletedTask.title}" deleted', 
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).colorScheme.inverseSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4), // Give them a few seconds to react
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Theme.of(context).colorScheme.primary, // Dynamic theme color
          onPressed: () {
            // Restore the exact task object back to the provider
            taskProvider.addTask(deletedTask); 
          },
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                ListTile(
                  leading: Icon(
                    task.isCompleted ? Icons.remove_done_rounded : Icons.done_all_rounded,
                    color: task.isCompleted 
                        ? Theme.of(context).colorScheme.secondary 
                        : Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(
                    task.isCompleted ? 'Mark as Pending' : 'Mark as Complete',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    context.read<TaskProvider>().toggleComplete(task.id);
                    Navigator.pop(bottomSheetContext); 
                  },
                ),
                ListTile(
                  leading: Icon(Icons.delete_outline_rounded, color: Theme.of(context).colorScheme.error),
                  title: Text(
                    'Delete Task', 
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error, 
                      fontWeight: FontWeight.bold
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(bottomSheetContext); // Close sheet first
                    _handleDelete(context); // Call our unified delete method
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart, 
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: AppConstants.defaultPadding),
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        child: Icon(Icons.delete_sweep_rounded, color: Theme.of(context).colorScheme.onError, size: 28),
      ),
      onDismissed: (direction) {
        // Just call the unified delete method here as well
        _handleDelete(context); 
      },
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, AppRoutes.taskEditor, arguments: task.id),
        onLongPress: () => _showOptions(context), 
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: AppConstants.defaultPadding),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: task.isCompleted 
                  ? Colors.transparent 
                  : Theme.of(context).dividerColor.withOpacity(isDark ? 0.2 : 0.05),
              width: 1,
            ),
            boxShadow: task.isCompleted ? [] : [
              BoxShadow(
                color: Theme.of(context).shadowColor.withOpacity(isDark ? 0.1 : 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: task.isCompleted ? 0.5 : 1.0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCheckbox(context),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (task.isPinned == true) ...[
                            Padding(
                              padding: const EdgeInsets.only(top: 2.0),
                              child: Icon(Icons.push_pin_rounded, size: 16, color: Theme.of(context).colorScheme.primary),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 300),
                              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                fontWeight: FontWeight.bold,
                                decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              child: Text(
                                task.title.isEmpty ? 'Untitled Task' : task.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          task.description,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          PriorityBadge(priority: task.priority),
                          if (task.categoryId.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            _buildCategoryChip(context),
                          ],
                          const Spacer(),
                          if (task.dueDate != null)
                            _buildDueDate(context),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildCheckbox(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.read<TaskProvider>().toggleComplete(task.id);
      },
      child: Padding(
        padding: const EdgeInsets.only(right: 4.0, bottom: 8.0, top: 2.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: task.isCompleted ? Theme.of(context).colorScheme.primary : Colors.transparent,
            border: Border.all(
              color: task.isCompleted
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
              width: 2,
            ),
          ),
          child: task.isCompleted
              ? Icon(Icons.check_rounded, size: 16, color: Theme.of(context).colorScheme.onPrimary)
                  .animate().scale(duration: 250.ms, curve: Curves.easeOutBack)
              : null,
        ),
      ),
    );
  }
  
  Widget _buildCategoryChip(BuildContext context) {
    final category = context.read<CategoryProvider>().getCategoryById(task.categoryId);
    if (category == null) return const SizedBox();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: category.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 12, color: category.color),
          const SizedBox(width: 4),
          Text(
            category.name,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: category.color,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDueDate(BuildContext context) {
    final isOverdue = task.isOverdue;
    final statusColor = isOverdue ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.access_time_rounded, size: 12, color: statusColor),
          const SizedBox(width: 4),
          Text(
            _formatDate(task.dueDate!),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
        ],
      ),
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
    return '${date.day}/${date.month}';
  }
}