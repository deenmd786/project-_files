import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/theme_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/backup_service.dart';
import '../../config/constants.dart';
import 'settings_components.dart';

// ==========================================
// APPEARANCE SECTION
// ==========================================
class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return SettingsSectionWrapper(
          title: 'Appearance',
          icon: Icons.palette_rounded,
          children: [
            SwitchListTile(
              title: Text('Dark Mode', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('Switch between light and dark themes', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              value: themeProvider.themeMode == ThemeMode.dark,
              onChanged: (value) {
                themeProvider.setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
              },
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            ListTile(
              title: Text('Accent Color', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              trailing: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: themeProvider.getAccentColorValue(),
                  shape: BoxShape.circle,
                  border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.2), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: themeProvider.getAccentColorValue().withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
              ),
              onTap: () => _showColorPicker(context, themeProvider),
            ),
            ListTile(
              title: Text('Font Scale', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              trailing: SizedBox(
                width: 150,
                child: Slider(
                  value: themeProvider.fontScale,
                  min: 0.8,
                  max: 1.5,
                  divisions: 7,
                  label: '${themeProvider.fontScale.toStringAsFixed(1)}x',
                  onChanged: (value) => themeProvider.setFontScale(value),
                  activeColor: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showColorPicker(BuildContext context, ThemeProvider themeProvider) {
    final colors = {
      'Purple': AppConstants.primaryColor,
      'Blue': const Color(0xFF2196F3),
      'Green': const Color(0xFF4CAF50),
      'Orange': const Color(0xFFFF9800),
      'Red': const Color(0xFFF44336),
      'Teal': const Color(0xFF009688),
      'Pink': const Color(0xFFE91E63),
      'Indigo': const Color(0xFF3F51B5),
    };
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Choose Accent Color', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: colors.entries.map((entry) {
              final isSelected = themeProvider.accentColor == entry.key;
              return GestureDetector(
                onTap: () {
                  themeProvider.setAccentColor(entry.key);
                  Navigator.pop(context);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: entry.value,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: isSelected
                        ? [BoxShadow(color: entry.value.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))]
                        : null,
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check_rounded, 
                          color: entry.value.computeLuminance() > 0.5 ? Colors.black87 : Colors.white,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// NOTIFICATIONS SECTION
// ==========================================
class NotificationsSection extends StatelessWidget {
  const NotificationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (context, notifProvider, child) {
        return SettingsSectionWrapper(
          title: 'Notifications',
          icon: Icons.notifications_active_rounded,
          children: [
            SwitchListTile(
              title: Text('Enable Notifications', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('Get reminded about your tasks', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              value: notifProvider.notificationsEnabled,
              onChanged: (value) => notifProvider.toggleNotifications(value),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            SwitchListTile(
              title: Text('Reminder Before Due', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('Get notified before task deadline', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              value: notifProvider.reminderBeforeDue,
              onChanged: (value) => notifProvider.setReminderBeforeDue(value),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            if (notifProvider.reminderBeforeDue)
              ListTile(
                title: Text('Reminder Time', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButton<int>(
                    value: notifProvider.reminderMinutes,
                    underline: const SizedBox(),
                    icon: Icon(Icons.expand_more_rounded, color: Theme.of(context).colorScheme.primary),
                    items: [15, 30, 60, 120].map((minutes) {
                      return DropdownMenuItem(
                        value: minutes,
                        child: Text('${minutes}min', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        notifProvider.setReminderMinutes(value);
                      }
                    },
                  ),
                ),
              ),
            SwitchListTile(
              title: Text('Daily Summary', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('Get a daily overview of your tasks', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              value: notifProvider.dailySummary,
              onChanged: (value) => notifProvider.toggleDailySummary(value),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
          ],
        );
      },
    );
  }
}

// ==========================================
// TASK DEFAULTS SECTION
// ==========================================
class TaskDefaultsSection extends StatelessWidget {
  const TaskDefaultsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        return SettingsSectionWrapper(
          title: 'Task Defaults',
          icon: Icons.task_alt_rounded,
          children: [
            SwitchListTile(
              title: Text('Auto-save', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('Automatically save tasks while editing', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              value: settingsProvider.autoSave,
              onChanged: (value) => settingsProvider.toggleAutoSave(value),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            SwitchListTile(
              title: Text('Confirm Delete', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('Ask before deleting tasks', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              value: settingsProvider.confirmDelete,
              onChanged: (value) => settingsProvider.toggleConfirmDelete(value),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            ListTile(
              title: Text('Default Priority', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButton<String>(
                  value: settingsProvider.defaultPriority,
                  underline: const SizedBox(),
                  icon: Icon(Icons.expand_more_rounded, color: Theme.of(context).colorScheme.primary),
                  items: AppConstants.priorities.map((priority) {
                    return DropdownMenuItem(
                      value: priority,
                      child: Text(priority, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) settingsProvider.setDefaultPriority(value);
                  },
                ),
              ),
            ),
            ListTile(
              title: Text('Default Sort', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButton<String>(
                  value: settingsProvider.defaultSortBy,
                  underline: const SizedBox(),
                  icon: Icon(Icons.expand_more_rounded, color: Theme.of(context).colorScheme.primary),
                  items: AppConstants.sortOptions.map((sort) {
                    return DropdownMenuItem(
                      value: sort,
                      child: Text(sort, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) settingsProvider.setDefaultSortBy(value);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ==========================================
// BACKUP SECTION
// ==========================================
class BackupSection extends StatelessWidget {
  const BackupSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsSectionWrapper(
      title: 'Backup & Export',
      icon: Icons.cloud_rounded,
      children: [
        ListTile(
          leading: SettingsIconContainer(icon: Icons.backup_rounded, color: Theme.of(context).colorScheme.primary),
          title: Text('Create Backup', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('Export all tasks and settings', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
          onTap: () async {
            try {
              final backupService = BackupService();
              await backupService.shareBackup();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Backup created successfully', style: TextStyle(fontWeight: FontWeight.bold)),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            } catch (e) {
              if(context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error creating backup: $e'),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            }
          },
        ),
        ListTile(
          leading: SettingsIconContainer(icon: Icons.restore_rounded, color: Theme.of(context).colorScheme.secondary),
          title: Text('Restore Backup', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('Restore tasks from a backup file', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
          onTap: () async {
            try {
              final backupService = BackupService();
              final result = await backupService.pickAndRestoreBackup();
              if (context.mounted && result != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Restored ${result['restored_tasks']} tasks and ${result['restored_categories']} categories'),
                    backgroundColor: AppConstants.successColor,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error restoring backup: $e'),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            }
          },
        ),
      ],
    );
  }
}

// ==========================================
// ABOUT SECTION
// ==========================================
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsSectionWrapper(
      title: 'About',
      icon: Icons.info_rounded,
      children: [
        ListTile(
          leading: SettingsIconContainer(icon: Icons.verified_rounded, color: Theme.of(context).colorScheme.primary),
          title: Text('Version', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          trailing: Text(
            AppConstants.appVersion,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ListTile(
          leading: const SettingsIconContainer(icon: Icons.star_rounded, color: Colors.amber),
          title: Text('Rate the App', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(5, (index) => const Icon(
              Icons.star_rounded,
              color: Colors.amber,
              size: 18,
            )),
          ),
          onTap: () {
            // Open app store rating
          },
        ),
        ListTile(
          leading: SettingsIconContainer(icon: Icons.shield_rounded, color: Theme.of(context).colorScheme.tertiary),
          title: Text('Privacy Policy', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
          onTap: () {
            // Open privacy policy
          },
        ),
      ],
    );
  }
}