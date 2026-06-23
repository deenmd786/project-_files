import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/task_model.dart';
import 'task_card.dart';
import '../../config/constants.dart';

class TaskListWidget extends StatelessWidget {
  final List<Task> tasks; 
  
  const TaskListWidget({super.key, required this.tasks});
  
  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            'No tasks remaining',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    
    final pinnedTasks = tasks.where((t) => t.isPinned == true).toList(); 
    final unpinnedTasks = tasks.where((t) => t.isPinned != true).toList();
    
    // Only show the header if there are BOTH pinned and unpinned tasks
    final hasHeader = (pinnedTasks.isNotEmpty && unpinnedTasks.isNotEmpty) ? 1 : 0;
    final totalTaskItems = pinnedTasks.length + hasHeader + unpinnedTasks.length;
    
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          // --- 1. Render Pinned Tasks First ---
          if (index < pinnedTasks.length) {
            return TaskCardWidget(task: pinnedTasks[index])
                .animate()
                .fadeIn(duration: AppConstants.normalAnim, delay: (30 * index).ms)
                .slideX(begin: 0.05); // Subtle, premium entrance slide
          }
          
          final unpinnedIndex = index - pinnedTasks.length;
          
          // --- 2. Render Section Header (if pinned tasks exist) ---
          if (hasHeader == 1 && unpinnedIndex == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.defaultPadding,
                16,
                AppConstants.defaultPadding,
                8,
              ),
              child: Text(
                'OTHER TASKS',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2, // Modern, spacious section header styling
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ).animate().fadeIn(),
            );
          }
          
          // --- 3. Render Unpinned Tasks ---
          final taskIndex = hasHeader == 1 ? unpinnedIndex - 1 : unpinnedIndex;
          if (taskIndex >= unpinnedTasks.length) return null;
          
          return TaskCardWidget(task: unpinnedTasks[taskIndex])
              .animate()
              .fadeIn(duration: AppConstants.normalAnim, delay: (30 * index).ms)
              .slideX(begin: 0.05);
        },
        childCount: totalTaskItems,
      ),
    );
  }
}