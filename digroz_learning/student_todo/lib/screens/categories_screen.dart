import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

// Providers
import '../providers/category_provider.dart';

// Widgets
import '../widgets/categories/category_dialog.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/banner_ad_widget.dart'; 

// Extracted Components
import '../widgets/categories/categories_app_bar.dart';
import '../widgets/categories/categories_grid_content.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.08),
              Theme.of(context).colorScheme.surface,
            ],
            stops: const [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const CategoriesAppBar(),
              Expanded(
                child: Consumer<CategoryProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      );
                    }

                    if (provider.categories.isEmpty) {
                      return EmptyState(
                        icon: Icons.category_rounded,
                        title: 'No Categories',
                        subtitle: 'Create categories to organize your tasks',
                        onAction: () => _showCreateDialog(context),
                        actionLabel: 'Create Category',
                      );
                    }

                    return const CategoriesGridContent();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        elevation: 4,
        onPressed: () => _showCreateDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Category', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary, 
      ).animate().fadeIn(delay: 200.ms).slideY(begin: 1.0),
      bottomNavigationBar: const BottomBannerAd(),
    );
  }

  void _showCreateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const CategoryDialog(),
    ).then((_) {
      if (context.mounted) {
        context.read<CategoryProvider>().loadCategories();
      }
    });
  }
}