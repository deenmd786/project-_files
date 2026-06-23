import 'package:flutter/material.dart';

class LanguageSelector extends StatelessWidget {
  final String? selectedLanguage;
  final VoidCallback onTap;

  const LanguageSelector({
    Key? key,
    required this.selectedLanguage,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.blueAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(
              selectedLanguage?.toUpperCase() ?? "EN",
              style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.blueAccent, fontSize: 13),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down_rounded, color: Colors.blueAccent, size: 20),
          ],
        ),
      ),
    );
  }
}