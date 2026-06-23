import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../config/constants.dart';
import '../../config/routes.dart';

class CategoriesAppBar extends StatelessWidget {
  const CategoriesAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppConstants.defaultPadding, 24, AppConstants.defaultPadding, 16),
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
            'Categories',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900, 
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          // THE DOOR: Navigates straight to the Calendar View
          InkWell(
            onTap: () => Navigator.pushNamed(context, AppRoutes.calendar),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.calendar_month_rounded, size: 22, color: Theme.of(context).colorScheme.primary),
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: () => _showSortOptions(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.sort_rounded, size: 22, color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: -0.05);
  }

  void _showSortOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sort By',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.access_time_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
                title: Text('Date Created', style: Theme.of(context).textTheme.bodyLarge),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: Icon(Icons.sort_by_alpha_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
                title: Text('Name', style: Theme.of(context).textTheme.bodyLarge),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: Icon(Icons.task_alt_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
                title: Text('Number of Tasks', style: Theme.of(context).textTheme.bodyLarge),
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}