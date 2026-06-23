import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WalletService {
  static const String baseUrl = 'https://nism-backend.vercel.app/api'; 
  
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token'); 
  }

  Future<Map<String, String>?> _getHeaders() async {
    final token = await _getToken();
    if (token == null) return null;
    
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  // 1. Get Wallet Data
  Future<Map<String, dynamic>> getWalletData() async {
    final headers = await _getHeaders();
    if (headers == null) return {'gold': 0, 'crystals': 0, 'unlockedTests': [], 'referralCode': '', 'hasClaimedReferral': false};

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/wallet'),
        headers: headers,
      );
      print('Wallet Response Status: ${response.statusCode}');
      print('Wallet Response Body: ${response.body}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        return {
          'gold': data['gold'] ?? 0,
          'crystals': data['crystals'] ?? 0,
          'unlockedTests': data['unlocked_tests'] ?? data['unlockedTests'] ?? [],
          'referralCode': data['referralCode'] ?? '',
          'hasClaimedReferral': data['hasClaimedReferral'] ?? false, // ✅ NEW: Fetches claim status
        };
      }
    } catch (e) {
      debugPrint("❌ Error fetching wallet: $e");
      print('Wallet Catch Error: $e');
    }
    
    return {'gold': 0, 'crystals': 0, 'unlockedTests': [], 'referralCode': '', 'hasClaimedReferral': false};
  }

  // 2. Add Gold (Ads)
  Future<bool> addGold(int amount) async {
    final headers = await _getHeaders();
    if (headers == null) return false;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/wallet/gold/add'),
        headers: headers,
        body: json.encode({'amount': amount}),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("❌ Error adding gold: $e");
      return false;
    }
  }

  // 🛡️ NEW: Check Daily Bonus Status
  Future<Map<String, dynamic>> getDailyBonusStatus() async {
    final headers = await _getHeaders();
    if (headers == null) return {'isAvailable': false};

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/wallet/daily-bonus/status'), 
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint("❌ Error checking daily bonus: $e");
    }
    return {'isAvailable': false};
  }

  // 🛡️ NEW: Claim Daily Bonus
  Future<bool> claimDailyBonus() async {
    final headers = await _getHeaders();
    if (headers == null) return false;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/wallet/daily-bonus/claim'), 
        headers: headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("❌ Error claiming daily bonus: $e");
      return false;
    }
  }

  // 🎁 NEW: Claim Referral Code
  Future<bool> claimReferralCode(String code) async {
    final headers = await _getHeaders();
    if (headers == null) return false;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/wallet/claim-referral'), // Make sure this matches your Express router path!
        headers: headers,
        body: json.encode({'code': code}),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("❌ Error claiming referral code: $e");
      return false;
    }
  }

  // 3. Exchange Gold for Crystals
  Future<bool> exchangeGoldForCrystals(int goldCost) async {
    final headers = await _getHeaders();
    if (headers == null) return false;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/wallet/exchange'),
        headers: headers,
        body: json.encode({'goldAmount': goldCost}), 
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("❌ Error exchanging gold: $e");
    }
    return false;
  }

  // 4. Unlock Test
  Future<bool> unlockTest(String testId) async {
    final headers = await _getHeaders();
    if (headers == null) return false;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/wallet/tests/unlock'),
        headers: headers,
        body: json.encode({'testId': testId}),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("❌ Error unlocking test: $e");
    }
    return false;
  }

  // 5. Verify Google Play Purchase
  // 5. Verify Google Play Purchase
  Future<bool> verifyGooglePlayPurchase({
    required String productId,
    required String purchaseToken,
    required String orderId,
    // 🔥 REMOVED: crystalReward parameter is gone
  }) async {
    final headers = await _getHeaders();
    if (headers == null) return false;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/wallet/google-play/verify'),
        headers: headers,
        body: json.encode({
          'productId': productId,
          'purchaseToken': purchaseToken,
          'orderId': orderId, 
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("❌ Error verifying Google Play payment: $e");
    }
    return false;
  }
}