// lib/providers/auth_provider.dart

import 'dart:convert';
import 'package:aartisau/core/services/shared_pref.dart';
import 'package:aartisau/core/services/notification_service.dart';
import 'package:aartisau/profile/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aartisau/core/services/url.dart';

class AuthProvider with ChangeNotifier {
  String? _accessToken;
  String? _refreshToken;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  bool get isAuthenticated => _accessToken != null;

  // Send OTP
  Future<bool> sendOtp(String countryCode, String mobile) async {
    debugPrint("url: $authUrl/auth/send-otp");
    final url = Uri.parse('$authUrl/auth/send-otp');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "country_code": countryCode,
          "mobile": mobile.trim(),
        }),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint("Send OTP failed: ${response.body}");
        return false;
      }
    } catch (e) {
      debugPrint("Send OTP Error: $e");
      return false;
    }
  }

  // Verify OTP
  Future<bool> verifyOtp({
    required String countryCode,
    required String mobile,
    required String otp,
  }) async {
    final url = Uri.parse('$authUrl/auth/verify-otp');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "mobile": mobile.trim(),
          "country_code": countryCode,
          "otp": otp,
        }),
      );

      final responseData = jsonDecode(response.body);
      debugPrint("OTP Verification url: $url");
      debugPrint("OTP Verification request: ${jsonEncode({
            "mobile": mobile.trim(),
            "country_code": countryCode,
            "otp": otp,
          })}");
      debugPrint("Response Data: $responseData");

      if (response.statusCode == 200 && responseData['success'] == true) {
        final tokens = responseData['tokens'];
        _accessToken = tokens['accessToken'];
        _refreshToken = tokens['refreshToken'];

        await SharedPrefs.saveTokens(_accessToken!, _refreshToken!);

        final userJson = responseData['user'];
        if (userJson != null) {
          final user = UserModel.fromJson(userJson);
          await SharedPrefs.saveUser(user);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_id', userJson['id']);
          debugPrint("User saved: ${user.toJson()}");
        }

        // Register FCM token after successful login
        _registerFCMTokenAfterLogin();

        notifyListeners();
        return responseData['isNewUser'] ?? false;
      } else {
        // Throwing error instead of returning false
        throw Exception(responseData['message'] ?? 'OTP verification failed');
      }
    } catch (e) {
      debugPrint("OTP Verification Error: $e");
      throw Exception('Failed to verify OTP: ${e.toString()}');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      final url = Uri.parse('$authUrl/logout');

      if (_accessToken != null) {
        await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_accessToken',
          },
        );
      }
    } catch (e) {
      debugPrint("Logout API Error: $e");
    } finally {
      // Clear tokens regardless of API call success
      _accessToken = null;
      _refreshToken = null;

      // Clear from SharedPreferences
      await SharedPrefs.clearTokens();

      notifyListeners();
    }
  }

  // Load      from SharedPreferences
  Future<void> tryAutoLogin() async {
    try {
      _accessToken = await SharedPrefs.getAccessToken();
      _refreshToken = await SharedPrefs.getRefreshToken();

      debugPrint(
          "Auto login - Access Token: ${_accessToken != null ? 'Found' : 'Not found'}");
      debugPrint(
          "Auto login - Refresh Token: ${_refreshToken != null ? 'Found' : 'Not found'}");
      // If access     is null, we cannot proceed
      if (_accessToken == null) {
        debugPrint("No access      found, clearing tokens.");
        await _clearInvalidTokens();
      }
      if (_accessToken != null) {
        return;
      }

      notifyListeners();
    } catch (e) {
      debugPrint("Auto login error: $e");
      await _clearInvalidTokens();
      notifyListeners();
    }
  }

  // Clear invalid tokens
  Future<void> _clearInvalidTokens() async {
    _accessToken = null;
    _refreshToken = null;
    await SharedPrefs.clearTokens();
  }

  // Register FCM token after successful login
  Future<void> _registerFCMTokenAfterLogin() async {
    try {
      final notificationService = NotificationService();
      final token = await notificationService.getFCMToken();
      if (token != null) {
        debugPrint("FCM Token obtained after login: $token");
        // Note: The actual registration with your backend will be handled by the NotificationProvider
        // when the user navigates to the home screen or when explicitly called
      }
    } catch (e) {
      debugPrint("Error getting FCM token after login: $e");
    }
  }

  // Refresh     method (implement if your API supports it)
  Future<bool> refreshAccessToken() async {
    if (_refreshToken == null) return false;

    try {
      final url = Uri.parse('$authUrl/auth/refresh');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "refreshToken": _refreshToken,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          final tokens = responseData['tokens'];
          _accessToken = tokens['accessToken'];
          _refreshToken = tokens['refreshToken'];

          await SharedPrefs.saveTokens(_accessToken!, _refreshToken!);
          notifyListeners();
          return true;
        }
      }
    } catch (e) {
      debugPrint("Token refresh error: $e");
    }

    return false;
  }
}
