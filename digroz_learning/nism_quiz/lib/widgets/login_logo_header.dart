import 'package:flutter/material.dart';

class LoginLogoHeader extends StatelessWidget {
  const LoginLogoHeader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2563EB), Color(0xFF3B82F6), Color(0xFF60A5FA)],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2563EB).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ],
          ),
          child: Image.asset(
            'assets/images/logo_icon.png',
            width: 60,
            height: 60,
            fit: BoxFit.contain, 
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          "NISM All Series",
          style: TextStyle(
            fontSize: 32, 
            fontWeight: FontWeight.w800, 
            color: Colors.black87, 
            letterSpacing: -0.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            "by Digroz Learning",
            style: TextStyle(fontSize: 13, color: Color(0xFF2563EB), fontWeight: FontWeight.w700, letterSpacing: 0.5),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Master your certification exams with confidence.",
          style: TextStyle(fontSize: 16, color: Colors.black54, fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}