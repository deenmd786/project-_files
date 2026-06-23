import 'package:flutter/material.dart';

class UnlockTestDialog extends StatelessWidget {
  final String testName;
  final int currentCrystals;
  final Color themeColor;
  final VoidCallback onConfirm;

  const UnlockTestDialog({
    Key? key,
    required this.testName,
    required this.currentCrystals,
    required this.themeColor,
    required this.onConfirm,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: themeColor.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.lock_open_rounded, size: 40, color: Color(0xFF3B82F6)),
            ),
            const SizedBox(height: 20),
            const Text("Unlock Premium Test", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.black87)),
            const SizedBox(height: 12),
            Text(
              "Would you like to unlock '$testName'?",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 24),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Current Balance", style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                      Text("$currentCrystals 💎", style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black87)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Test Cost", style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                      const Text("- 5 💎", style: TextStyle(fontWeight: FontWeight.w800, color: Colors.redAccent)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: Colors.grey.shade300),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Remaining Balance", style: TextStyle(fontWeight: FontWeight.w700, color: Colors.black87)),
                      Text("${currentCrystals - 5} 💎", style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF3B82F6))),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 28),
            
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm();
                    }, 
                    child: const Text("Confirm"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}