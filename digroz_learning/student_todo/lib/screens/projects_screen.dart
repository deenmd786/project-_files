import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

// Providers & Models
import '../providers/project_provider.dart';

// Widgets
import '../widgets/common/banner_ad_widget.dart'; 
import '../widgets/projects/project_card.dart';
import '../widgets/projects/project_dialog.dart';
import '../widgets/common/empty_state.dart';

import '../config/constants.dart';
import '../config/routes.dart'; // REQUIRED for navigation

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  bool _showArchived = false;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Container(
        decoration: BoxDecoration(
          // UX UPGRADE: Matched the premium fade gradient from the HomeScreen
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
              _buildHeader(),
              Expanded(
                child: Consumer<ProjectProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      );
                    }
                    
                    final displayProjects = _showArchived 
                        ? provider.archivedProjects 
                        : provider.projects;
                    
                    if (displayProjects.isEmpty) {
                      return EmptyState(
                        icon: Icons.folder_rounded,
                        title: _showArchived ? 'No Archived Projects' : 'No Projects',
                        subtitle: _showArchived 
                            ? 'Archived projects will appear here'
                            : 'Create projects to group your tasks',
                        actionLabel: _showArchived ? null : 'Create Project',
                        onAction: _showArchived ? null : _showCreateDialog,
                      );
                    }
                    
                    return _buildProjectsList(displayProjects);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _showArchived 
          ? null 
          : FloatingActionButton.extended(
              onPressed: _showCreateDialog,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Project', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              elevation: 4,
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 1.0),
      bottomNavigationBar: const BottomBannerAd(), // MONETIZATION ADDED
    );
  }
  
  Widget _buildHeader() {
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
            'Projects',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: -0.5, // UX UPGRADE: Tighter letter spacing for modern feel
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
            onTap: () {
              setState(() => _showArchived = !_showArchived);
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _showArchived ? Icons.folder_rounded : Icons.archive_rounded,
                size: 22, 
                color: Theme.of(context).colorScheme.primary
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: -0.05);
  }
  
  Widget _buildProjectsList(List<dynamic> projects) {
    return ListView.builder(
      // UX UPGRADE: Added 100px bottom padding so the FAB doesn't cover the last project
      padding: const EdgeInsets.fromLTRB(AppConstants.defaultPadding, 8, AppConstants.defaultPadding, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: ProjectCardWidget(
            project: project,
            onTap: () {
              context.read<ProjectProvider>().setSelectedProject(project);
              Navigator.pop(context, project);
            },
            onEdit: () => _showEditDialog(project),
            onDelete: () => _showDeleteDialog(project),
            onArchive: () {
              context.read<ProjectProvider>().toggleArchive(project.id);
            },
          ).animate()
            .fadeIn(duration: AppConstants.normalAnim, delay: (50 * index).ms)
            .slideX(begin: 0.05), // Subtle entrance slide
        );
      },
    );
  }
  
  void _showCreateDialog() {
    showDialog(
      context: context,
      builder: (context) => const ProjectDialog(),
    ).then((_) {
      if (mounted) {
        context.read<ProjectProvider>().loadProjects();
      }
    });
  }
  
  void _showEditDialog(dynamic project) {
    showDialog(
      context: context,
      builder: (context) => ProjectDialog(project: project),
    );
  }
  
  void _showDeleteDialog(dynamic project) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        ),
        title: Text(
          'Delete Project',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)
        ),
        content: Text(
          'Are you sure you want to delete "${project.name}"?\n\nAll tasks in this project will become unassigned.',
          style: Theme.of(context).textTheme.bodyLarge
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ProjectProvider>().deleteProject(project.id);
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