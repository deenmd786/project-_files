import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/constants.dart';
import '../../providers/task_provider.dart';
import '../common/search_bar.dart';

class HomeSortBarSection extends StatelessWidget {
  const HomeSortBarSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppConstants.defaultPadding, 24, AppConstants.defaultPadding, 8),
        child: Row(
          children: [
            const Expanded(child: PremiumSearchBar()), 
            const SizedBox(width: 12),
            _buildSortDropdown(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSortDropdown(BuildContext context) {
    return PopupMenuButton<String>(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Theme.of(context).colorScheme.surface,
      tooltip: 'Sort Tasks',
      onSelected: (value) {
        // Calls the setter on your provider without needing a getter
        context.read<TaskProvider>().setSortBy(value);
      },
      itemBuilder: (context) => AppConstants.sortOptions.map((option) {
        return PopupMenuItem(
          value: option, 
          child: Text(
            option, 
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        );
      }).toList(),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          Icons.sort_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}