// lib/user/provider/user_provider.dart
import 'dart:convert';
import 'dart:async';
import 'dart:developer';
import 'package:aartisau/core/services/shared_pref.dart';
import 'package:aartisau/profile/models/address_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aartisau/core/services/url.dart';
import 'package:aartisau/profile/models/user_model.dart';

class UserProvider with ChangeNotifier {
  final String _profileUrl = '$userUrl/users/profile';

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserModel? _user;
  UserModel? get user => _user;

  String? _error;
  String? get error => _error;

  Future<void> fetchUserProfile() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        debugPrint("No token found in SharedPreferences");
        _error = "No token found";
        _isLoading = false;
        notifyListeners();
        return;
      }

      debugPrint("Token found: $token");
      final response = await http
          .get(
            Uri.parse(_profileUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 12));

      debugPrint("Fetching user profile from $_profileUrl");
      log("User profile body: ${response.body}");
      debugPrint("Response status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final userData = data['data'];

        _user = UserModel.fromJson(userData);
        SharedPrefs.saveUser(_user!);
        // Save user ID to SharedPreferences
        await prefs.setString('user_id', userData['user_id']);
        debugPrint("Saved user_id: ${userData['user_id']}");

        _error = null;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Failed to fetch user profile';
      }
    } on TimeoutException {
      _error = 'Request timed out. Please try again.';
    } catch (e) {
      _error = 'Something went wrong: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateUserProfile(UserModel updatedUser) async {
    debugPrint("Updating user profile with: ${updatedUser.toJson()}");
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      debugPrint("Token for update: $token");

      if (token == null) {
        _error = "No token found";
        _isLoading = false;
        notifyListeners();
        return;
      }

      final response = await http.put(
        Uri.parse(_profileUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(updatedUser.toJson()),
      );

      debugPrint("Updating user profile at $_profileUrl");
      debugPrint("Update profile body: ${jsonEncode(updatedUser.toJson())}");
      debugPrint("Response status: ${response.statusCode}");
      debugPrint("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final userData = responseData['data'];

        // Save user ID in SharedPreferences
        await prefs.setString('user_id', userData['id']);
        debugPrint("Saved user ID: ${userData['id']}");

        // Parse user data into model
        _user = UserModel.fromJson(userData);
        _error = null;
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Failed to update profile';
      }
    } catch (e) {
      _error = 'Something went wrong: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addUserAddress(AddressModel address) async {
    _isLoading = true;
    notifyListeners();

    final String addAddressUrl = '$userUrl/users/addresses';

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        _error = "No token found";
        _isLoading = false;
        notifyListeners();
        return;
      }

      final response = await http.post(
        Uri.parse(addAddressUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(address.toJson()),
      );

      debugPrint("Adding address at $addAddressUrl");
      debugPrint("Address body: ${jsonEncode(address.toJson())}");
      debugPrint("Response status: ${response.statusCode}");
      debugPrint("Response body: ${response.body}");

      if (response.statusCode == 201 || response.statusCode == 200) {
        _error = null;
        // Refresh profile immediately so UI updates without leaving the screen
        await fetchUserProfile();
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Failed to add address';
      }
    } catch (e) {
      _error = 'Something went wrong: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteUserAddress(String addressId) async {
    _isLoading = true;
    notifyListeners();

    final String deleteAddressUrl = '$userUrl/users/addresses/$addressId';

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        _error = "No token found";
        _isLoading = false;
        notifyListeners();
        return;
      }

      final response = await http.delete(
        Uri.parse(deleteAddressUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint("Deleting address at $deleteAddressUrl");
      debugPrint("Response status: ${response.statusCode}");
      debugPrint("Response body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        _error = null;
        await fetchUserProfile();
      } else {
        final errorData = jsonDecode(response.body);
        _error = errorData['message'] ?? 'Failed to delete address';
      }
    } catch (e) {
      _error = 'Something went wrong: $e';
    }

    _isLoading = false;
    notifyListeners();
  }
}
