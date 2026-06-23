import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../config/constants.dart';
import '../../providers/category_provider.dart';
import 'category_card.dart';
import 'category_dialog.dart';

class CategoriesGridContent extends StatelessWidget {
  const CategoriesGridContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<CategoryProvider, List<dynamic>>(
      selector: (_, provider) => provider.categories,
      builder: (context, categories, child) {
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(AppConstants.defaultPadding, 8, AppConstants.defaultPadding, 100),
          physics: const BouncingScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.9,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final currentCategory = categories[index]; 
            return CategoryCardWidget(
              category: currentCategory,
              onTap: () {
                context.read<CategoryProvider>().setSelectedCategory(currentCategory);
                Navigator.pop(context, currentCategory);
              },
              onEdit: () => _showEditDialog(context, currentCategory),
              onDelete: () => _showDeleteDialog(context, currentCategory),
            ).animate()
              .fadeIn(duration: AppConstants.normalAnim, delay: (40 * index).ms)
              .slideY(begin: 0.1); 
          },
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, dynamic category) {
    showDialog(
      context: context,
      builder: (context) => CategoryDialog(category: category),
    );
  }

  void _showDeleteDialog(BuildContext context, dynamic category) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Category', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to delete "${category.name}"?\n\nTasks in this category will become uncategorized.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<CategoryProvider>().deleteCategory(category.id);
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError, 
              elevation: 0,
            ),
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}