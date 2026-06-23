// api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = "https://nism-backend.vercel.app/api";

  // Get token from SharedPreferences
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("jwt_token");
  }

  // Headers with auth token
  static Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Handle response
  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized - Please login again');
    } else {
      throw Exception('Server error: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> getUserData() async {
    try {
      print("📡 [ApiService] Fetching user data from /auth/me");
      
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: await _getHeaders(),
      );
      
      print("📡 [ApiService] User data response: ${response.statusCode}");
      print("📦 [ApiService] Raw Body: '${response.body}'"); 

      if (response.statusCode == 200) {
        if (response.body.isEmpty || response.body == "null") {
           print("❌ [ApiService] Backend returned empty/null data!");
           throw Exception("User data is empty");
        }

        final data = jsonDecode(response.body);
        
        if (data == null) {
           throw Exception("Parsed JSON is null");
        }

        print("✅ [ApiService] User data received: ${data['name']}");
        return Map<String, dynamic>.from(data);
      } else {
        print("❌ [ApiService] Failed to get user data: ${response.body}");
        throw Exception('Failed to get user data');
      }
    } catch (e) {
      print("❌ [ApiService] Error in getUserData: $e");
      rethrow;
    }
  }

  // Get wallet data
  static Future<Map<String, dynamic>> getWalletData() async {
    final response = await http.get(
      Uri.parse('$baseUrl/wallet'),
      headers: await _getHeaders(),
    );
    return _handleResponse(response);
  }

  // Add gold
  static Future<Map<String, dynamic>> addGold(int amount) async {
    final response = await http.post(
      Uri.parse('$baseUrl/wallet/gold/add'),
      headers: await _getHeaders(),
      body: json.encode({'amount': amount}),
    );
    return _handleResponse(response);
  }

  // Exchange gold for crystals
  static Future<Map<String, dynamic>> exchangeGoldForCrystals(int goldAmount) async {
    final response = await http.post(
      Uri.parse('$baseUrl/wallet/exchange'),
      headers: await _getHeaders(),
      body: json.encode({'goldAmount': goldAmount}),
    );
    return _handleResponse(response);
  }

  // Unlock test
  static Future<Map<String, dynamic>> unlockTest(String testId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/wallet/tests/unlock'),
      headers: await _getHeaders(),
      body: json.encode({'testId': testId}),
    );
    return _handleResponse(response);
  }

  // Check if test is unlocked
  static Future<Map<String, dynamic>> checkTestUnlocked(String testId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/wallet/tests/$testId/status'),
      headers: await _getHeaders(),
    );
    return _handleResponse(response);
  }

  // --- NEW GOOGLE PLAY BILLING METHOD ---

  // Send success details to backend for verification and gold reward
  // --- NEW GOOGLE PLAY BILLING METHOD ---

  static Future<Map<String, dynamic>> verifyGooglePlayPurchase({
  required String productId,
  required String purchaseToken,
}) async {
  final response = await http.post(
    Uri.parse('$baseUrl/wallet/google-play/verify'),
    headers: await _getHeaders(),
    body: json.encode({
      'productId': productId,
      'purchaseToken': purchaseToken,
    }),
  );
  return _handleResponse(response);
}

}