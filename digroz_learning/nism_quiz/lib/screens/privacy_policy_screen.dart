import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Premium color for Legal/Security items
    const Color legalColor = Color(0xFF6366F1); // Indigo tint

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Matches global surface color
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        title: const Text(
          "Privacy Policy",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: -0.3),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFF8FAFC),
        foregroundColor: Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.blueGrey.shade50, height: 1.5),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // 1. Hero Header Banner
              _buildHeroBanner(legalColor),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 2. Policy Sections
                    _buildPolicyCard(
                      icon: Icons.info_outline_rounded,
                      title: "1. Information We Collect",
                      content: "We collect information that you provide directly to us, such as when you create or modify your account, contact customer support, or otherwise communicate with us. This may include your name, email address, phone number, and profile picture.",
                      color: const Color(0xFF2563EB), // Primary Blue
                    ),
                    const SizedBox(height: 16),
                    
                    _buildPolicyCard(
                      icon: Icons.data_usage_rounded, 
                      title: "2. How We Use Information",
                      content: "We use the information we collect to provide, maintain, and improve our services, to develop new features, and to protect Digroz Learning and our users.",
                      color: const Color(0xFF10B981), // Emerald Green
                    ),
                    const SizedBox(height: 16),

                    // Structured Contact Section
                    _buildContactCard(),

                    const SizedBox(height: 40),
                    
                    // 3. Official Disclaimer Footer
                    Center(
                      child: Opacity(
                        opacity: 0.6,
                        child: Text(
                          "© 2026 Digroz Learning. All Rights Reserved.",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade700,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- PREMIUM HERO BANNER ---
  Widget _buildHeroBanner(Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Dynamic tilted background icon
          Positioned(
            right: -20,
            top: -20,
            child: Transform.rotate(
              angle: 0.2,
              child: Icon(Icons.privacy_tip_rounded, size: 120, color: Colors.white.withOpacity(0.08)),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: const Text(
                  "USER TRUST & SAFETY",
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Privacy Policy",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Last updated: May 13, 2026",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85), 
                  fontSize: 14, 
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- PREMIUM SECTION CARD ---
  Widget _buildPolicyCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.blueGrey.shade50, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // --- STRUCTURED CONTACT CARD ---
  Widget _buildContactCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.blueGrey.shade50, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.contact_support_rounded, color: Colors.orange, size: 22),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  "3. Contact Us",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            "If you have any questions about this Privacy Policy, please reach out to our support team:",
            style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          
          // Stylized Email Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blueGrey.shade50),
            ),
            child: const Row(
              children: [
                Icon(Icons.email_outlined, color: Colors.black54, size: 20),
                SizedBox(width: 12),
                Text("digroz59@gmail.com", style: TextStyle(fontWeight: FontWeight.w700, color: Colors.black87)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          
          // Stylized Website Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blueGrey.shade50),
            ),
            child: const Row(
              children: [
                Icon(Icons.language_rounded, color: Colors.black54, size: 20),
                SizedBox(width: 12),
                Text("learning.digroz.com", style: TextStyle(fontWeight: FontWeight.w700, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}