import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

class LoginTermsDisclaimer extends StatefulWidget {
  final ValueChanged<bool> onAcceptedChanged;

  const LoginTermsDisclaimer({Key? key, required this.onAcceptedChanged}) : super(key: key);

  @override
  State<LoginTermsDisclaimer> createState() => _LoginTermsDisclaimerState();
}

class _LoginTermsDisclaimerState extends State<LoginTermsDisclaimer> {
  bool _acceptedTerms = false;
  bool _isDisclaimerExpanded = false;

  final String _termsText = "Welcome to Digroz Learning. By using this app, you agree to our standard terms of service. Your account is for personal use only.";
  final String _privacyText = "We collect basic profile information solely to personalize your experience. We do not sell your data to third parties.";
  final String _longDisclaimerText = """
IMPORTANT LEGAL NOTICE AND DISCLAIMER OF LIABILITY
By checking the agreement box, you legally bind yourself to these terms.
Ensure you have read and understood all policies regarding data usage, 
account sharing, and mock test limitations.
""";

  void _showPolicyDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          elevation: 10,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black87),
          ),
          content: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Text(
              content,
              style: const TextStyle(color: Colors.black54, height: 1.6, fontSize: 15),
            ),
          ),
          actionsPadding: const EdgeInsets.only(right: 16, bottom: 16),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Understood", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blueGrey.shade100, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 24,
                width: 24,
                child: Checkbox(
                  value: _acceptedTerms,
                  onChanged: (value) {
                    setState(() => _acceptedTerms = value ?? false);
                    widget.onAcceptedChanged(_acceptedTerms);
                  },
                  side: BorderSide(color: Colors.blueGrey.shade300, width: 1.5),
                  activeColor: const Color(0xFF2563EB), 
                  checkColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.5),
                        children: [
                          const TextSpan(text: "I agree to the "),
                          TextSpan(
                            text: "Terms",
                            style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                            recognizer: TapGestureRecognizer()..onTap = () => _showPolicyDialog(context, "Terms & Conditions", _termsText),
                          ),
                          const TextSpan(text: " and "),
                          TextSpan(
                            text: "Privacy Policy",
                            style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                            recognizer: TapGestureRecognizer()..onTap = () => _showPolicyDialog(context, "Privacy Policy", _privacyText),
                          ),
                          const TextSpan(text: "."),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        setState(() {
                          _isDisclaimerExpanded = !_isDisclaimerExpanded;
                        });
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "View Legal Disclaimer",
                            style: TextStyle(
                              color: Colors.black45,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _isDisclaimerExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                            color: Colors.black45,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutBack,
            child: SizedBox(
              height: _isDisclaimerExpanded ? null : 0,
              child: Padding(
                padding: const EdgeInsets.only(top: 16.0, left: 38.0), 
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _longDisclaimerText,
                    style: const TextStyle(
                      color: Colors.black54, 
                      fontSize: 11, 
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}