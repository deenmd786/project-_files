import 'package:flutter/material.dart';

class LanguageDialog extends StatelessWidget {
  final Function(String) onLanguageSelected;

  const LanguageDialog({Key? key, required this.onLanguageSelected}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text("Select Medium", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Choose your preferred language for Notes and Quizzes.", textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.language, color: Colors.blueAccent),
            title: const Text("English", style: TextStyle(fontWeight: FontWeight.w700)),
            tileColor: Colors.blueAccent.withOpacity(0.05),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onTap: () => onLanguageSelected('en'),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.language, color: Colors.green),
            title: const Text("Hindi (हिंदी)", style: TextStyle(fontWeight: FontWeight.w700)),
            tileColor: Colors.green.withOpacity(0.05),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onTap: () => onLanguageSelected('hi'),
          ),
        ],
      ),
    );
  }
}