import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';

// Providers & Services
import '../providers/theme_provider.dart';
import '../providers/notes_provider.dart';
import '../providers/notebooks_provider.dart'; 
import '../services/backup_service.dart';
import '../services/export_service.dart';
import '../services/sync_service.dart';

// Widgets
import '../widgets/common/banner_ad_widget.dart'; // The modular ad widget

// Config
import '../config/theme.dart';
import '../config/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Container(
        // UX UPGRADE: Premium fade gradient matching Home and Editor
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
              const SettingsAppBar().animate().fadeIn(duration: 300.ms).slideY(begin: -0.1),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.defaultPadding, 
                    vertical: 16
                  ),
                  child: Column(
                    children: [
                      const AppearanceSection()
                          .animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1),
                      const SizedBox(height: 24),
                      const EditorPreferencesSection()
                          .animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.1),
                      const SizedBox(height: 24),
                      const BackupAndSyncSection()
                          .animate().fadeIn(delay: 300.ms, duration: 400.ms).slideY(begin: 0.1),
                      const SizedBox(height: 24),
                      const AboutSection()
                          .animate().fadeIn(delay: 400.ms, duration: 400.ms).slideY(begin: 0.1),
                      const SizedBox(height: 24), // Extra padding at the bottom
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomBannerAd(), // Monetization active!
    );
  }
}

// ============================================================================
// MODULAR SUB-WIDGETS 
// ============================================================================

class SettingsAppBar extends StatelessWidget {
  const SettingsAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppConstants.defaultPadding, 16, AppConstants.defaultPadding, 8),
      child: Row(
        children: [
          // UX UPGRADE: Glassy back button
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded, 
                size: 20, 
                color: Theme.of(context).colorScheme.primary
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'Settings',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// A reusable wrapper card for settings sections
class SettingsSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const SettingsSectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.08)),
        // UX UPGRADE: Clean, modern shadow
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.05),
            blurRadius: 12,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22),
                ),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          ...children,
          const SizedBox(height: 8), // Bottom padding for the card
        ],
      ),
    );
  }
}

// --- Domain 1: Appearance ---
class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return SettingsSectionCard(
          title: 'Appearance',
          icon: Icons.palette_rounded,
          children: [
            SwitchListTile(
              title: Text('Dark Mode', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('Switch between light and dark themes', style: Theme.of(context).textTheme.bodyMedium),
              value: themeProvider.themeMode == ThemeMode.dark,
              onChanged: (value) => themeProvider.setThemeMode(value ? ThemeMode.dark : ThemeMode.light),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            ListTile(
              title: Text('Accent Color', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('Choose your preferred accent color', style: Theme.of(context).textTheme.bodyMedium),
              trailing: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _getColorForName(themeProvider.accentColor), 
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _getColorForName(themeProvider.accentColor).withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ]
                ),
              ),
              onTap: () => _showColorPicker(context, themeProvider),
            ),
            ListTile(
              title: Text('Font Scale', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Slider(
                value: themeProvider.fontScale,
                min: 0.8,
                max: 1.5,
                divisions: 7,
                label: '${themeProvider.fontScale.toStringAsFixed(1)}x',
                onChanged: (value) => themeProvider.setFontScale(value),
                activeColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            SwitchListTile(
              title: Text('Compact View', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text('Display more notes on screen', style: Theme.of(context).textTheme.bodyMedium),
              value: themeProvider.useCompactView,
              onChanged: (value) => themeProvider.setCompactView(value),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
          ],
        );
      },
    );
  }

  Color _getColorForName(String name) {
    switch (name.toLowerCase()) {
      case 'cyan': return const Color(0xFF61C6C6); // <-- Added new color mapped to exact Hex
      case 'purple': return const Color(0xFF6C63FF); // Use hex directly here to avoid AppTheme conflict
      case 'blue': return AppTheme.secondaryColor;
      case 'teal': return const Color(0xFF009688);
      case 'green': return AppTheme.successColor;
      case 'orange': return AppTheme.warningColor;
      case 'red': return AppTheme.accentColor;
      default: return const Color(0xFF61C6C6); // Default fallback
    }
  }

  void _showColorPicker(BuildContext context, ThemeProvider themeProvider) {
    // Added 'cyan' to the start of the list so it shows up first
    final colors = ['cyan', 'purple', 'blue', 'teal', 'green', 'orange', 'red'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.cardRadius)),
        title: Text('Choose Accent Color', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: colors.map((color) {
              final colorValue = _getColorForName(color);
              final isSelected = themeProvider.accentColor == color;
              return GestureDetector(
                onTap: () {
                  themeProvider.setAccentColor(color);
                  Navigator.pop(context);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: colorValue,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
                      width: 3,
                    ),
                    boxShadow: isSelected ? [
                      BoxShadow(color: colorValue.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))
                    ] : null,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// --- Domain 2: Editor Preferences ---
class EditorPreferencesSection extends StatefulWidget {
  const EditorPreferencesSection({super.key});

  @override
  State<EditorPreferencesSection> createState() => _EditorPreferencesSectionState();
}

class _EditorPreferencesSectionState extends State<EditorPreferencesSection> {
  bool _autoSave = true;
  bool _showPreview = true;
  String _defaultExportFormat = 'PDF';

  @override
  Widget build(BuildContext context) {
    return SettingsSectionCard(
      title: 'Editor Preferences',
      icon: Icons.edit_rounded,
      children: [
        SwitchListTile(
          title: Text('Auto-save', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('Automatically save notes while editing', style: Theme.of(context).textTheme.bodyMedium),
          value: _autoSave,
          onChanged: (value) => setState(() => _autoSave = value),
          activeColor: Theme.of(context).colorScheme.primary,
        ),
        SwitchListTile(
          title: Text('Show Preview', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('Show note preview in list/grid view', style: Theme.of(context).textTheme.bodyMedium),
          value: _showPreview,
          onChanged: (value) => setState(() => _showPreview = value),
          activeColor: Theme.of(context).colorScheme.primary,
        ),
        ListTile(
          title: Text('Default Export Format', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text(_defaultExportFormat, style: Theme.of(context).textTheme.bodyMedium),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          onTap: () => _showExportFormatPicker(context),
        ),
      ],
    );
  }

  void _showExportFormatPicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.cardRadius)),
        title: Text('Export Format', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        children: AppConstants.exportFormats.map((format) {
          return RadioListTile<String>(
            title: Text(format, style: Theme.of(context).textTheme.bodyLarge),
            value: format,
            groupValue: _defaultExportFormat,
            activeColor: Theme.of(context).colorScheme.primary,
            onChanged: (value) {
              setState(() => _defaultExportFormat = value!);
              Navigator.pop(dialogContext);
            },
          );
        }).toList(),
      ),
    );
  }
}

// --- Domain 3: Backup & Sync ---
class BackupAndSyncSection extends StatefulWidget {
  const BackupAndSyncSection({super.key});

  @override
  State<BackupAndSyncSection> createState() => _BackupAndSyncSectionState();
}

class _BackupAndSyncSectionState extends State<BackupAndSyncSection> {
  final SyncService _syncService = SyncService();
  final BackupService _backupService = BackupService();
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() {}); 
    });
  }

  @override
  Widget build(BuildContext context) {
    return SettingsSectionCard(
      title: 'Export, Backup & Sync',
      icon: Icons.cloud_done_rounded,
      children: [
        ListTile(
          leading: Icon(Icons.picture_as_pdf_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
          title: Text('Export All Notes', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('Combine all notes into a single document', style: Theme.of(context).textTheme.bodyMedium),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          onTap: () => _exportAllNotes(context),
        ),
        ListTile(
          leading: Icon(Icons.sync_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
          title: Text('Sync Data Now', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text(
            _syncService.lastSyncTime != null 
                ? 'Last synced: ${DateFormat('MMM d, h:mm a').format(_syncService.lastSyncTime!)}'
                : 'Never synced', 
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          trailing: _isSyncing 
              ? SizedBox(
                  width: 20, height: 20, 
                  child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.primary),
                )
              : const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          onTap: () => _performSync(context),
        ),
        ListTile(
          leading: Icon(Icons.save_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
          title: Text('Create Backup', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('Export the entire raw database file', style: Theme.of(context).textTheme.bodyMedium),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          onTap: () => _createBackup(context),
        ),
        ListTile(
          leading: Icon(Icons.restore_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
          title: Text('Restore Backup', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('Restore notes from a database file', style: Theme.of(context).textTheme.bodyMedium),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          onTap: () => _restoreBackup(context),
        ),
      ],
    );
  }

  Future<void> _exportAllNotes(BuildContext context) async {
    final notes = context.read<NotesProvider>().allNotes;
    if (notes.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary)),
    );

    try {
      await ExportService.exportMultipleNotes(notes);
      if (mounted) Navigator.pop(context); 
    } catch (e) {
      if (mounted) Navigator.pop(context); 
    }
  }

  Future<void> _performSync(BuildContext context) async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    
    try {
      await _syncService.syncNotes();
      if (mounted) {
        _showSnackBar(context, 'Sync completed successfully!', isError: false);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar(context, 'Sync failed: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _createBackup(BuildContext context) async {
    try {
      await _backupService.shareBackup();
      if (mounted) {
        _showSnackBar(context, 'Backup created successfully', isError: false);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar(context, 'Error creating backup: $e', isError: true);
      }
    }
  }

  Future<void> _restoreBackup(BuildContext context) async {
    try {
      final result = await _backupService.pickAndRestoreBackup();
      
      if (result != null && mounted) {
        await context.read<NotesProvider>().loadNotes();
        await context.read<NotebooksProvider>().loadNotebooks();
        _showSnackBar(context, 'Successfully restored ${result['restored_notes']} notes and ${result['restored_notebooks']} notebooks!', isError: false);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar(context, 'Failed to restore backup: $e', isError: true);
      }
    }
  }

  void _showSnackBar(BuildContext context, String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// --- Domain 4: About ---
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsSectionCard(
      title: 'About',
      icon: Icons.info_outline_rounded,
      children: [
        ListTile(
          title: Text('Version', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              AppConstants.appVersion,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}