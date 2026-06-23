import 'package:flutter/material.dart';

class ColorPicker extends StatelessWidget {
  final Color selectedColor;
  final Function(Color) onColorSelected;
  final List<Color> colors;
  
  const ColorPicker({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
    this.colors = const [
      Colors.white,
      Color(0xFFFFF3E0),
      Color(0xFFF3E5F5),
      Color(0xFFE8F5E9),
      Color(0xFFE3F2FD),
      Color(0xFFFFF9C4),
      Color(0xFFFCE4EC),
      Color(0xFFF1F8E9),
      Color(0xFFF5F5F5),
      Color(0xFFE0E0E0),
    ],
  });
  
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: colors.map((color) {
        final isSelected = selectedColor == color;
        return GestureDetector(
          onTap: () => onColorSelected(color),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.withOpacity(0.3),
                width: isSelected ? 3 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: isSelected
                ? Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: color.computeLuminance() > 0.5
                        ? Colors.black54
                        : Colors.white,
                  )
                : null,
          ),
        );
      }).toList(),
    );
  }
}