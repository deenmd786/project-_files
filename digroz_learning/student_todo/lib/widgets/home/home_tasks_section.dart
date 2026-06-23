import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/constants.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import '../common/empty_state.dart';
import '../tasks/task_list.dart';

class HomeTasksSection extends StatelessWidget {
  final String viewMode;

  const HomeTasksSection({super.key, required this.viewMode});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return SliverFillRemaining(
            child: Center(
              child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary),
            ),
          );
        }
        
        List<Task> displayTasks;
        switch (viewMode) {
          case 'Today': displayTasks = provider.todayTasks; break;
          case 'Upcoming': displayTasks = provider.upcomingTasks; break;
          case 'Overdue': displayTasks = provider.overdueTasks; break;
          case 'Completed': displayTasks = provider.completedTasks; break;
          case 'All': 
          default: displayTasks = provider.tasks;
        }
        
        return KeyedSubtree(
          key: ValueKey(viewMode + displayTasks.length.toString()),
          child: SliverPadding(
            padding: const EdgeInsets.only(
              left: AppConstants.defaultPadding,
              right: AppConstants.defaultPadding,
              bottom: 100, // Padding so the FAB doesn't cover the last task
            ),
            sliver: displayTasks.isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.task_alt_rounded,
                      title: 'No tasks found',
                      subtitle: 'Nothing to see here for $viewMode',
                    ),
                  )
                : TaskListWidget(tasks: displayTasks),
          ),
        );
      },
    );
  }
}