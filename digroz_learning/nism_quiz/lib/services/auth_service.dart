import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // 👇 PASTE YOUR WEB CLIENT ID HERE 👇
  static const String _webClientId = "809290997485-4dvl7ac9ts51jqgnap522j5mmeqsposl.apps.googleusercontent.com";

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
    serverClientId: _webClientId, 
  );

  final String baseUrl = "https://nism-backend.vercel.app";

  // ✅ ADDED: Optional referralCode parameter
  Future<String?> signInWithGoogle({String? referralCode}) async {
    try {
      print("🚀 [AuthService] Starting Google Sign-In...");
      
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        print("❌ [AuthService] User cancelled Google Sign-In");
        return null;
      }

      print("✅ [AuthService] Google user selected: ${googleUser.email}");

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final String? idToken = googleAuth.idToken;
      
      if (idToken == null) {
        print("❌ [AuthService] Failed to get ID Token from Google.");
        return null;
      }

      print("✅ [AuthService] Got Google ID Token");

      // ✅ ADDED: Prepare the body data to include the referral code if it exists
      final Map<String, dynamic> bodyData = {
        "token": idToken,
      };

      if (referralCode != null && referralCode.isNotEmpty) {
        bodyData["referredByCode"] = referralCode;
        print("🎁 [AuthService] Including referral code: $referralCode");
      }
      
      final response = await http.post(
        Uri.parse("$baseUrl/api/auth/google"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode(bodyData), // ✅ Send the updated body
      );

      print("📡 [AuthService] Backend response status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String jwtToken = data["token"];
        
        print("✅ [AuthService] Got JWT token from backend");

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("jwt_token", jwtToken);
        
        if (data.containsKey('user')) {
          await prefs.setString("user_data", jsonEncode(data['user']));
        }

        return jwtToken;
      } else {
        print("❌ [AuthService] Backend error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("❌ [AuthService] Google Sign In Error: $e");
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove("jwt_token");
      await prefs.remove("user_data");
      
      await _googleSignIn.signOut();
      print("✅ [AuthService] Sign out complete");
    } catch (e) {
      print("❌ [AuthService] Sign out error: $e");
    }
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwt_token");
    return token != null;
  }

  Future<Map<String, dynamic>?> getUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString("user_data");
      
      if (userDataString != null) {
        return jsonDecode(userDataString);
      }
    } catch (e) {
      print("❌ [AuthService] Error getting user data: $e");
    }
    return null;
  }
}
