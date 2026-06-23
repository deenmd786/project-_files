import 'package:flutter/material.dart';
import 'dart:async';
import 'package:share_plus/share_plus.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

// Services & Managers
import '../services/wallet_service.dart';
import '../manager/reward_ad_manager.dart';

// Sections
import './earn_free_section.dart';
import './store_section.dart';

// Modular Widgets
import '../widgets/balance_card.dart';
import '../widgets/wallet_tab_toggle.dart';
import '../widgets/wallet_skeleton.dart';
import '../widgets/transaction_overlay.dart';
import '../widgets/success_celebration_dialog.dart';
import '../widgets/referral_dialog.dart';

class WalletScreen extends StatefulWidget {
  final bool openStoreDirectly;

  const WalletScreen({
    Key? key,
    this.openStoreDirectly = false,
  }) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final WalletService _walletService = WalletService();
  final RewardAdManager _adManager = RewardAdManager();
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  late StreamSubscription<List<PurchaseDetails>> _subscription;
  List<ProductDetails> _products = [];
  Map<String, dynamic>? _walletData;
  
  bool _isStoreAvailable = true;
  
  // Loading States
  bool _isInitialLoading = true; 
  bool _isProcessingTransaction = false; 
  bool _isBalanceUpdating = false; 
  
  late bool _showTasksTab;
  bool _isDailyBonusAvailable = false;
  String _dailyBonusTimerText = "Checking...";
  Timer? _timer;

  final Set<String> _productIds = {
    'crystal_pack_49', 'crystal_pack_99', 'crystal_pack_149',
    'crystal_pack_249', 'crystal_pack_499'
  };

  @override
  void initState() {
    super.initState();
    _showTasksTab = !widget.openStoreDirectly;
    _initializeWallet();
    _adManager.loadRewardedAd();

    _subscription = _inAppPurchase.purchaseStream.listen(
      _listenToPurchaseUpdated,
      onDone: () => _subscription.cancel(),
      onError: (error) => debugPrint(error.toString()),
    );

    _loadProducts();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _subscription.cancel();
    super.dispose();
  }

  // --- Logic Methods ---
  Future<void> _initializeWallet() async {
    await _fetchWalletData(isInitialLoad: true);
    _checkDailyBonusStatus();
  }

  Future<void> _fetchWalletData({bool isInitialLoad = false}) async {
    if (isInitialLoad) setState(() => _isInitialLoading = true);
    else setState(() => _isBalanceUpdating = true);

    try {
      final data = await _walletService.getWalletData();
      if (mounted) setState(() { _walletData = data; _isInitialLoading = false; _isBalanceUpdating = false; });
    } catch (e) {
      if (mounted) setState(() { _isInitialLoading = false; _isBalanceUpdating = false; });
    }
  }

  Future<void> _checkDailyBonusStatus() async {
    try {
      final status = await _walletService.getDailyBonusStatus();
      if (mounted) {
        setState(() {
          _isDailyBonusAvailable = status['isAvailable'] ?? false;
          if (_isDailyBonusAvailable) {
            _dailyBonusTimerText = "Ready to Claim!";
          } else if (status['nextAvailableTime'] != null) {
            _startCountdown(DateTime.parse(status['nextAvailableTime']));
          }
        });
      }
    } catch (e) {
      setState(() => _dailyBonusTimerText = "Status error");
    }
  }

  void _startCountdown(DateTime targetTime) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      if (now.isAfter(targetTime)) {
        timer.cancel();
        _checkDailyBonusStatus();
      } else if (mounted) {
        final remaining = targetTime.difference(now);
        setState(() => _dailyBonusTimerText = "Next in: ${remaining.inHours}h ${remaining.inMinutes % 60}m ${remaining.inSeconds % 60}s");
      }
    });
  }

  Future<void> _handleClaimDailyBonus() async {
    setState(() => _isBalanceUpdating = true);
    bool success = await _walletService.claimDailyBonus();
    if (success) {
      await _fetchWalletData(isInitialLoad: false);
      _checkDailyBonusStatus();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Success! Daily Reward Claimed! 💰"), backgroundColor: Colors.green));
    } else {
      setState(() => _isBalanceUpdating = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Daily bonus already claimed or failed."), backgroundColor: Colors.red));
    }
  }

  Future<void> _exchangeGoldForCrystal() async {
    int currentGold = _walletData?['gold'] ?? 0;
    if (currentGold < 500) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Not enough Gold!"), backgroundColor: Colors.red));
      return;
    }
    
    setState(() => _isBalanceUpdating = true);
    bool success = await _walletService.exchangeGoldForCrystals(500); 
    if (success) {
      await _fetchWalletData(isInitialLoad: false); 
      if (mounted) _showSuccessCelebration("1", "Crystal"); 
    } else {
      setState(() => _isBalanceUpdating = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Exchange failed. Please try again."), backgroundColor: Colors.red));
    }
  }

  void _handleShareApp() {
    String myCode = _walletData?['referralCode'] ?? "CODE123";
    Share.share("Hey! Use my referral code $myCode on NISM All Series Prep to get 100 Free Gold Coins! Download here: https://nismprep.com/download");
  }

  void _showReferralDialog() {
    showDialog(
      context: context,
      builder: (context) => ReferralDialog(
        onClaim: (code) async {
          setState(() => _isProcessingTransaction = true);
          bool success = await _walletService.claimReferralCode(code);
          setState(() => _isProcessingTransaction = false);
          
          if (success) {
            await _fetchWalletData();
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Success! +100 Gold! 🎉"), backgroundColor: Colors.green));
          } else {
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid code."), backgroundColor: Colors.red));
          }
        },
      ),
    );
  }

  // --- Purchase Logic ---
  Future<void> _loadProducts() async {
    final bool isAvailable = await _inAppPurchase.isAvailable();
    if (!isAvailable) {
      setState(() => _isStoreAvailable = false);
      return;
    }
    final response = await _inAppPurchase.queryProductDetails(_productIds);
    setState(() {
      _isStoreAvailable = true;
      _products = response.productDetails..sort((a, b) => a.rawPrice.compareTo(b.rawPrice));
    });
  }

  void _buyProduct(String productId) {
    setState(() => _isProcessingTransaction = true); 
    final productDetails = _products.firstWhere((p) => p.id == productId);
    _inAppPurchase.buyConsumable(purchaseParam: PurchaseParam(productDetails: productDetails), autoConsume: true);
  }

  Future<void> _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) async {
    for (final purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        setState(() => _isProcessingTransaction = true);
      } 
      else if (purchaseDetails.status == PurchaseStatus.error || purchaseDetails.status == PurchaseStatus.canceled) {
        setState(() => _isProcessingTransaction = false);
        if (purchaseDetails.pendingCompletePurchase) await _inAppPurchase.completePurchase(purchaseDetails);
      }
      else if (purchaseDetails.status == PurchaseStatus.purchased || purchaseDetails.status == PurchaseStatus.restored) {
        bool isVerified = await _walletService.verifyGooglePlayPurchase(
          productId: purchaseDetails.productID,
          purchaseToken: purchaseDetails.verificationData.serverVerificationData,
          orderId: purchaseDetails.purchaseID ?? "order_${DateTime.now().millisecondsSinceEpoch}",
        );

        if (isVerified) {
          await _fetchWalletData();
          String crystalsAdded = {"crystal_pack_49": "7", "crystal_pack_99": "17", "crystal_pack_149": "27", "crystal_pack_249": "48", "crystal_pack_499": "100"}[purchaseDetails.productID] ?? "some";
          if (mounted) _showSuccessCelebration(crystalsAdded, "Crystals");
        }
        if (purchaseDetails.pendingCompletePurchase) await _inAppPurchase.completePurchase(purchaseDetails);
        setState(() => _isProcessingTransaction = false);
      }
    }
  }

  void _showSuccessCelebration(String amount, String unit) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Success",
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: Opacity(opacity: anim1.value, child: SuccessCelebrationDialog(amount: amount, unit: unit)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final int gold = _walletData?['gold'] ?? 0;
    final int crystals = _walletData?['crystals'] ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("My Wallet", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded, color: Colors.black54), onPressed: _fetchWalletData)],
      ),
      body: Stack(
        children: [
          _isInitialLoading
              ? const WalletSkeleton()
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          BalanceCard(title: "Gold Coins", value: gold, icon: Icons.monetization_on_rounded, color: Colors.amber.shade600, isUpdating: _isBalanceUpdating),
                          const SizedBox(width: 16),
                          BalanceCard(title: "Crystals", value: crystals, icon: Icons.diamond_rounded, color: Colors.blueAccent, isUpdating: _isBalanceUpdating),
                        ],
                      ),
                      const SizedBox(height: 24),
                      WalletTabToggle(
                        showTasksTab: _showTasksTab,
                        onTabChanged: (val) => setState(() => _showTasksTab = val),
                      ),
                      const SizedBox(height: 24),
                      _showTasksTab
                          ? EarnFreeSection(
                              walletData: _walletData,
                              isDailyBonusAvailable: _isDailyBonusAvailable,
                              dailyBonusTimerText: _dailyBonusTimerText,
                              isBalanceUpdating: _isBalanceUpdating,
                              onClaimDailyBonus: _handleClaimDailyBonus, 
                              onWatchVideo: () => _adManager.showRewardedAd(() => _walletService.addGold(50).then((_) => _fetchWalletData())),
                              onShareApp: _handleShareApp,
                              onRedeemReferral: _showReferralDialog,
                            )
                          : StoreSection(
                              isStoreAvailable: _isStoreAvailable,
                              products: _products,
                              onExchangeGold: _exchangeGoldForCrystal, 
                              isBalanceUpdating: _isBalanceUpdating,
                              onBuyProduct: _buyProduct,
                            ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
          if (_isProcessingTransaction) const TransactionOverlay(),
        ],
      ),
    );
  }
}