import 'package:flutter/material.dart';

class ReferralDialog extends StatefulWidget {
  final Function(String) onClaim;

  const ReferralDialog({Key? key, required this.onClaim}) : super(key: key);

  @override
  State<ReferralDialog> createState() => _ReferralDialogState();
}

class _ReferralDialogState extends State<ReferralDialog> {
  final TextEditingController _referralController = TextEditingController();

  @override
  void dispose() {
    _referralController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text("Redeem Referral Code", style: TextStyle(fontWeight: FontWeight.w800)),
      content: TextField(
        controller: _referralController,
        decoration: InputDecoration(
          hintText: "Enter code here", 
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
          )
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel", style: TextStyle(color: Colors.grey))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
          ),
          onPressed: () {
            final text = _referralController.text.trim();
            if (text.isEmpty) return;
            Navigator.pop(context);
            widget.onClaim(text);
          },
          child: const Text("Claim"),
        ),
      ],
    );
  }
}