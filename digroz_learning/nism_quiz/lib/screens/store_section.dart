import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../widgets/task_tile.dart';

class StoreSection extends StatelessWidget {
  final bool isStoreAvailable;
  final List<ProductDetails> products;
  final bool isBalanceUpdating; 
  final VoidCallback onExchangeGold;
  final Function(String) onBuyProduct;

  const StoreSection({
    Key? key,
    required this.isStoreAvailable,
    required this.products,
    required this.isBalanceUpdating,
    required this.onExchangeGold,
    required this.onBuyProduct,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildExchangeCard(),
        const SizedBox(height: 32),
        
        // --- Section Header ---
        const Text(
          "Crystal Shop", 
          style: TextStyle(
            fontSize: 20, 
            fontWeight: FontWeight.w800, 
            letterSpacing: -0.5,
            color: Colors.black87,
          )
        ),
        const SizedBox(height: 16),
        
        // --- Store State Logic ---
        if (!isStoreAvailable)
          _buildUnavailableState()
        else if (products.isEmpty)
          _buildLoadingState()
        else
          ...products.map((product) {
            // Map product IDs to crystal counts for the UI display
            int crystalCount = 0;
            if (product.id == 'crystal_pack_49') crystalCount = 7;
            else if (product.id == 'crystal_pack_99') crystalCount = 17;
            else if (product.id == 'crystal_pack_149') crystalCount = 27;
            else if (product.id == 'crystal_pack_249') crystalCount = 48;
            else if (product.id == 'crystal_pack_499') crystalCount = 100;

            return Padding(
              padding: const EdgeInsets.only(bottom: 4.0), // Spacing between tiles
              child: TaskTile(
                title: "$crystalCount Crystals",
                subtitle: "Price: ${product.price}",
                buttonLabel: "Buy",
                icon: Icons.diamond,
                iconColor: Colors.blueAccent, 
                isEnabled: !isBalanceUpdating, 
                onTap: () => onBuyProduct(product.id),
              ),
            );
          }).toList(),
      ],
    );
  }

  // --- PREMIUM UI WIDGETS ---

  Widget _buildExchangeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // Modern soft gradient
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      // FIXED: Removed the nested Row and used Expanded for the text
      child: Row(
        children: [
          // 1. Icon
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.sync_rounded, color: Colors.blueAccent, size: 24),
          ),
          const SizedBox(width: 12),
          
          // 2. Text Content (Wrapped in Expanded to prevent pixel breaking)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Exchange Shop", 
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.black87)
                ),
                const SizedBox(height: 4),
                Text(
                  "500 Gold = 1 Crystal", 
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w600)
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 8),

          // 3. Action Button
          ElevatedButton(
            onPressed: isBalanceUpdating ? null : onExchangeGold,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              // Slightly reduced horizontal padding to ensure it fits on very small phones
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: isBalanceUpdating 
                ? const SizedBox(
                    height: 18, 
                    width: 18, 
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)
                  )
                : const Text("Exchange", style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(60.0),
        child: Column(
          children: [
            const CircularProgressIndicator(color: Colors.blueAccent, strokeWidth: 3),
            const SizedBox(height: 24),
            Text(
              "Syncing with Google Play...", 
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15, fontWeight: FontWeight.w600)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnavailableState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32.0),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Icon(Icons.storefront_outlined, size: 54, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            "Store Unavailable",
            style: TextStyle(color: Colors.grey.shade800, fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Text(
            "We couldn't connect to the Play Store.\nPlease check your account or internet.",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}