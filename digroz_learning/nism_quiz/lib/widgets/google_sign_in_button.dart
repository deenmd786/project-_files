import 'package:flutter/material.dart';

enum LoginState { idle, processing, success }

class GoogleSignInButton extends StatelessWidget {
  final LoginState loginState;
  final VoidCallback onPressed;

  const GoogleSignInButton({
    Key? key,
    required this.loginState,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: loginState == LoginState.success 
                ? Colors.green.withOpacity(0.2) 
                : Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: loginState == LoginState.success ? Colors.green : Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0, 
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: loginState == LoginState.success ? Colors.transparent : Colors.grey.shade200,
            )
          ),
        ),
        onPressed: onPressed,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: _buildButtonContent(),
        ),
      ),
    );
  }

  Widget _buildButtonContent() {
    switch (loginState) {
      case LoginState.processing:
        return const Row(
          key: ValueKey('processing'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 22, 
              width: 22, 
              child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF2563EB))
            ),
            SizedBox(width: 14),
            Text("Securely signing in...", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF2563EB))),
          ],
        );
      case LoginState.success:
        return const Row(
          key: ValueKey('success'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 26),
            SizedBox(width: 10),
            Text("Success!", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        );
      case LoginState.idle:
        return Row(
          key: const ValueKey('idle'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/google_logo.png', height: 24),
            const SizedBox(width: 14),
            const Text(
              "Continue with Google", 
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black87)
            ),
          ],
        );
    }
  }
}