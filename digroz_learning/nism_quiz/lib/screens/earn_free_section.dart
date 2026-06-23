import 'package:flutter/material.dart';
import '../widgets/task_tile.dart';

class EarnFreeSection extends StatelessWidget {
  final Map<String, dynamic>? walletData;
  final bool isDailyBonusAvailable;
  final String dailyBonusTimerText;
  final bool isBalanceUpdating;
  final VoidCallback onClaimDailyBonus;
  final VoidCallback onWatchVideo;
  final VoidCallback onShareApp;
  final VoidCallback onRedeemReferral;

  const EarnFreeSection({
    Key? key,
    required this.walletData,
    required this.isDailyBonusAvailable,
    required this.dailyBonusTimerText,
    required this.isBalanceUpdating,
    required this.onClaimDailyBonus,
    required this.onWatchVideo,
    required this.onShareApp,
    required this.onRedeemReferral,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool hasClaimed = walletData?['hasClaimedReferral'] ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Premium Section Header ---
        const Text(
          "Earn Free Gold", 
          style: TextStyle(
            fontSize: 20, 
            fontWeight: FontWeight.w800, 
            letterSpacing: -0.5,
            color: Colors.black87,
          )
        ),
        const SizedBox(height: 16),
        
        // --- Task List ---
        TaskTile(
          title: "Daily Bonus",
          subtitle: dailyBonusTimerText,
          buttonLabel: isDailyBonusAvailable ? "Claim +50" : "Wait",
          icon: Icons.calendar_today_rounded, // Modern rounded icon
          iconColor: Colors.orange.shade600, // Custom vibrant color
          isEnabled: isDailyBonusAvailable && !isBalanceUpdating,
          onTap: onClaimDailyBonus,
        ),
        
        TaskTile(
          title: "Watch Video",
          subtitle: "Watch a short ad to earn",
          buttonLabel: "Watch +50",
          icon: Icons.play_circle_fill_rounded,
          iconColor: Colors.redAccent, // YouTube-style red for video tasks
          isEnabled: !isBalanceUpdating, 
          onTap: onWatchVideo,
        ),
        
        TaskTile(
          title: "Share App",
          subtitle: "Share and earn 100 Gold!",
          buttonLabel: "Share Link",
          icon: Icons.share_rounded,
          iconColor: Colors.green.shade600, // WhatsApp/Sharing style green
          isEnabled: !isBalanceUpdating,
          onTap: onShareApp,
        ),
        
        if (!hasClaimed)
          TaskTile(
            title: "Redeem Referral",
            subtitle: "Enter code to get 100 Gold",
            buttonLabel: "Redeem",
            icon: Icons.card_giftcard_rounded,
            iconColor: Colors.purpleAccent, // Premium gift style
            isEnabled: !isBalanceUpdating,
            onTap: onRedeemReferral,
          ),
      ],
    );
  }
}