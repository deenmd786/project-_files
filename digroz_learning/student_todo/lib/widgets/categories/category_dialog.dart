import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/category_provider.dart';
import '../../config/constants.dart';

class CategoryDialog extends StatefulWidget {
  final dynamic category;
  
  const CategoryDialog({super.key, this.category});
  
  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  final TextEditingController _nameController = TextEditingController();
  
  Color? _selectedColor; // Nullable so it dynamically fetches Theme primary color
  IconData _selectedIcon = AppConstants.categoryIcons.first;
  bool _isEditing = false;
  
  // UX UPGRADE: Use Flutter's built-in dynamic Material primaries for a massive color palette
  final List<Color> _dynamicColors = Colors.primaries;
  
  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _isEditing = true;
      _nameController.text = widget.category.name;
      _selectedColor = widget.category.color;
      _selectedIcon = widget.category.icon;
    }
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceTint = Theme.of(context).colorScheme.surfaceVariant.withOpacity(isDark ? 0.3 : 0.6);
    
    // DYNAMIC: Automatically inherit the app's primary theme color for new categories
    _selectedColor ??= Theme.of(context).colorScheme.primary;

    return Dialog(
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing ? 'Edit Category' : 'New Category',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 24),
              
              // UX UPGRADE: Modern, borderless filled inputs
              TextField(
                controller: _nameController,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Category Name',
                  labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  filled: true,
                  fillColor: surfaceTint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: Icon(_selectedIcon, color: _selectedColor),
                ),
                autofocus: true,
                textCapitalization: TextCapitalization.words, // Auto-capitalize for cleaner lists
              ),
              const SizedBox(height: 24),
              
              // Color Picker Section
              Text(
                'Color',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _dynamicColors.length,
                  itemBuilder: (context, index) {
                    final color = _dynamicColors[index];
                    final isSelected = _selectedColor == color;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 12),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
                            width: 2.5,
                          ),
                          boxShadow: isSelected ? [
                            BoxShadow(color: color.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 2))
                          ] : null,
                        ),
                        child: isSelected 
                            // UX UPGRADE: Contrast safety checking for the checkmark
                            ? Icon(Icons.check_rounded, color: color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white, size: 20)
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              
              // Icon Picker Section
              Text(
                'Icon',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: AppConstants.categoryIcons.map((icon) {
                  final isSelected = _selectedIcon.codePoint == icon.codePoint;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIcon = icon),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected ? _selectedColor!.withOpacity(0.15) : surfaceTint,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? _selectedColor! : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        icon, 
                        color: isSelected ? _selectedColor : Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 24,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        foregroundColor: Theme.of(context).colorScheme.onSurface,
                      ),
                      child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveCategory,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedColor,
                        // UX UPGRADE: Contrast safety checking for dynamic text color
                        foregroundColor: _selectedColor!.computeLuminance() > 0.5 ? Colors.black87 : Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(_isEditing ? 'Update' : 'Create', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _saveCategory() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a category name', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    
    final provider = context.read<CategoryProvider>();
    
    if (_isEditing) {
      final updated = widget.category.copyWith(
        name: _nameController.text.trim(),
        color: _selectedColor,
        icon: _selectedIcon,
      );
      provider.updateCategory(updated);
    } else {
      provider.createCategory(
        name: _nameController.text.trim(),
        color: _selectedColor!,
        icon: _selectedIcon,
      );
    }
    
    Navigator.pop(context);
  }
}