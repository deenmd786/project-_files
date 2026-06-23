import 'dart:ui';
import 'package:flutter/material.dart';

class SecureTransactionOverlay extends StatelessWidget {
  const SecureTransactionOverlay({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
        child: Container(
          color: Colors.black.withOpacity(0.3),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))
                ]
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Colors.blueAccent, strokeWidth: 3),
                  const SizedBox(height: 20),
                  Text(
                    "Processing Securely...",
                    style: TextStyle(
                      fontSize: 15, 
                      fontWeight: FontWeight.w700, 
                      color: Colors.grey.shade800,
                      decoration: TextDecoration.none
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}