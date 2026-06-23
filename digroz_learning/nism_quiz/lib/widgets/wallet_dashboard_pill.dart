import 'package:flutter/material.dart';
import 'shimmer_box.dart';

class WalletDashboardPill extends StatelessWidget {
  final bool isInitialLoading;
  final bool loadingWallet;
  final Map<String, dynamic> walletData;
  final VoidCallback onTap;

  const WalletDashboardPill({
    Key? key,
    required this.isInitialLoading,
    required this.loadingWallet,
    required this.walletData,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isInitialLoading) {
      return Padding(
        padding: const EdgeInsets.only(right: 16),
        child: ShimmerBox(width: 80, height: 35, borderRadius: BorderRadius.circular(20)),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.monetization_on_rounded, size: 18, color: Colors.amber),
              const SizedBox(width: 4),
              Text(
                loadingWallet ? "..." : "${walletData['gold'] ?? 0}",
                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 13),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                height: 14,
                width: 1.5,
                color: Colors.grey.shade300,
              ),
              const Icon(Icons.diamond_rounded, size: 18, color: Colors.blueAccent),
              const SizedBox(width: 4),
              Text(
                loadingWallet ? "..." : "${walletData['crystals'] ?? 0}",
                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}