// lib/features/notification/provider/notification_provider.dart

import 'dart:convert';
import 'dart:io';
import 'package:aartisau/notification/models/notification_model.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationProvider with ChangeNotifier {
  static const String _baseUrl =
      "https://api.mememotions.com/notify/api/notifications/fcm/register";

  bool _isLoading = false;
  String? _errorMessage;
  bool _isRegistered = false;
  List<NotificationModel> _notifications = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isRegistered => _isRegistered;
  List<NotificationModel> get notifications => _notifications;

  Future<Map<String, dynamic>> _getDeviceInfo() async {
    final deviceInfoPlugin = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfoPlugin.androidInfo;
      return {
        "deviceId": androidInfo.id,
        "platform": "android",
        "appVersion": "1.0.0", // TODO: fetch dynamically
        "osVersion": "Android ${androidInfo.version.release}",
        "deviceModel": androidInfo.model,
        "deviceName": androidInfo.device,
      };
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfoPlugin.iosInfo;
      return {
        "deviceId": iosInfo.identifierForVendor ?? "",
        "platform": "ios",
        "appVersion": "1.0.0", // TODO: fetch dynamically
        "osVersion": "${iosInfo.systemName} ${iosInfo.systemVersion}",
        "deviceModel": iosInfo.utsname.machine,
        "deviceName": iosInfo.name,
      };
    }
    return {};
  }

  /// Registers FCM token only if not already registered
  Future<void> registerFcmToken(String fcmToken) async {
    final prefs = await SharedPreferences.getInstance();
    final alreadyRegistered = prefs.getBool('is_fcm_registered') ?? false;

    // If already registered, skip API call
    if (alreadyRegistered) {
      debugPrint("✅ FCM token already registered, skipping API call.");
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    _isRegistered = false;
    notifyListeners();

    try {
      final accessToken = prefs.getString('access_token');
      if (accessToken == null) {
        throw Exception("Access token not found in SharedPreferences");
      }

      final deviceInfo = await _getDeviceInfo();

      final body = {
        "token": fcmToken,
        if (deviceInfo.isNotEmpty) "deviceInfo": deviceInfo,
      };

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: jsonEncode(body),
      );
      debugPrint("Registering FCM token at $_baseUrl");
      debugPrint("Request body FCM: ${jsonEncode(body)}");
      debugPrint("Response FCM body: ${response.body}");
      if (response.statusCode == 200 || response.statusCode == 201) {
        _isRegistered = true;
        await prefs.setBool('is_fcm_registered', true);
        debugPrint("🎯 FCM token registered successfully");
      } else {
        final respData = jsonDecode(response.body);
        throw Exception(respData['message'] ?? 'Failed to register FCM token');
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNotifications({int page = 1, int limit = 20}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('access_token');
      if (accessToken == null) {
        throw Exception("Access token not found");
      }

      final response = await http.get(
        Uri.parse(
            "https://api.mememotions.com/notify/api/notifications/user?page=$page&limit=$limit"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );
      debugPrint("Fetch Notification response: ${response.body}");
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['success'] == true) {
          final List<dynamic> list = jsonData['data']['notifications'] ?? [];
          _notifications =
              list.map((e) => NotificationModel.fromJson(e)).toList();
        } else {
          throw Exception("Failed to fetch notifications");
        }
      } else {
        throw Exception("API Error: ${response.statusCode}");
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
