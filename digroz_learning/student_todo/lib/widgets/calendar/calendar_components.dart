import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../config/constants.dart';
import '../../providers/task_provider.dart';
import '../tasks/task_card.dart';

// ==========================================
// CALENDAR APP BAR
// ==========================================
class CalendarAppBar extends StatelessWidget {
  const CalendarAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppConstants.defaultPadding, 24, AppConstants.defaultPadding, 8),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'Calendar',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: -0.5, 
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: -0.05);
  }
}

// ==========================================
// TASK CALENDAR WIDGET (DYNAMIC)
// ==========================================
class TaskCalendarWidget extends StatelessWidget {
  final DateTime focusedDay;
  final DateTime selectedDay;
  final CalendarFormat calendarFormat;
  final void Function(DateTime, DateTime) onDaySelected;
  final void Function(CalendarFormat) onFormatChanged;
  final void Function(DateTime) onPageChanged;

  const TaskCalendarWidget({
    super.key,
    required this.focusedDay,
    required this.selectedDay,
    required this.calendarFormat,
    required this.onDaySelected,
    required this.onFormatChanged,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(isDark ? 0.2 : 0.05),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(isDark ? 0.1 : 0.03),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      // DYNAMIC: Listens to TaskProvider to render event dots under dates!
      child: Consumer<TaskProvider>(
        builder: (context, provider, child) {
          return TableCalendar(
            firstDay: DateTime(2020),
            lastDay: DateTime(2030),
            focusedDay: focusedDay,
            selectedDayPredicate: (day) => isSameDay(selectedDay, day),
            calendarFormat: calendarFormat,
            
            // Filters tasks to see if any fall on the current calendar day
            eventLoader: (day) {
              return provider.allTasks.where((task) {
                if (task.dueDate == null) return false;
                return isSameDay(task.dueDate!, day);
              }).toList();
            },
            
            onFormatChanged: onFormatChanged,
            onPageChanged: onPageChanged,
            onDaySelected: onDaySelected,
            
            calendarStyle: CalendarStyle(
              selectedDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              todayDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              todayTextStyle: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
              markerDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.tertiary,
                shape: BoxShape.circle,
              ),
              defaultTextStyle: Theme.of(context).textTheme.bodyMedium ?? const TextStyle(),
              weekendTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.w600,
              ) ?? const TextStyle(),
              outsideTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.4),
              ) ?? const TextStyle(),
            ),
            
            headerStyle: HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              formatButtonShowsNext: false,
              titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
                letterSpacing: -0.5,
              ) ?? const TextStyle(),
              formatButtonTextStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ) ?? const TextStyle(),
              formatButtonDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              leftChevronIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.chevron_left_rounded, size: 20, color: Theme.of(context).colorScheme.onSurface),
              ),
              rightChevronIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.chevron_right_rounded, size: 20, color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
          );
        },
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95));
  }
}

// ==========================================
// DAY TASKS LIST VIEW (DYNAMIC)
// ==========================================
class DayTasksListView extends StatelessWidget {
  final DateTime selectedDay;

  const DayTasksListView({super.key, required this.selectedDay});

  @override
  Widget build(BuildContext context) {
    // DYNAMIC: Instantly updates the list below the calendar when a task is added/removed
    return Consumer<TaskProvider>(
      builder: (context, provider, child) {
        final dayTasks = provider.allTasks.where((task) {
          if (task.dueDate == null) return false;
          return isSameDay(task.dueDate!, selectedDay);
        }).toList();
        
        if (dayTasks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.event_busy_rounded,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'No tasks for this day',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9));
        }
        
        return ListView.builder(
          padding: const EdgeInsets.only(
            left: AppConstants.defaultPadding, 
            right: AppConstants.defaultPadding, 
            top: 8, 
            bottom: 100, // Safe area padding for the new FAB
          ),
          physics: const BouncingScrollPhysics(),
          itemCount: dayTasks.length,
          itemBuilder: (context, index) {
            return TaskCardWidget(task: dayTasks[index])
              .animate()
              .fadeIn(duration: AppConstants.normalAnim, delay: (40 * index).ms)
              .slideX(begin: 0.05); 
          },
        );
      },
    );
  }
}