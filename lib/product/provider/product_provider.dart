import 'dart:convert';
import 'package:aartisau/enums/request_status.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aartisau/core/services/url.dart';
import 'package:aartisau/core/services/shared_pref.dart';
import 'package:aartisau/product/models/product_request_model.dart';
import 'package:http_parser/http_parser.dart';

class ProductProvider with ChangeNotifier {
  final String _baseUrl = requestUrl;

  bool _isLoading = false;
  String? _error;
  String? _success;

  List<ProductRequest> _userRequests = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get success => _success;
  List<ProductRequest> get userRequests => _userRequests;
  Future<Map<String, dynamic>?> uploadImages(List<String> imagePaths) async {
    _isLoading = true;
    _error = null;
    _success = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        _error = "No token found";
        _isLoading = false;
        notifyListeners();
        return null;
      }

      final uri = Uri.parse("$_baseUrl/upload-images");
      final request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Bearer $token';

      // Add multiple images to 'images' field
      for (var path in imagePaths) {
        if (path.isNotEmpty) {
          final file = await http.MultipartFile.fromPath(
            'images',
            path,
            filename: path.split('/').last,
            contentType:
                _getMediaType(path), // Optional: sets correct MIME type
          );
          request.files.add(file);
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint("Upload Images Response: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        _success = decoded['message'] ?? 'Images uploaded successfully';

        final String requestId =
            decoded['data']['id'] ?? decoded['data']['_id'];
        final List images = decoded['data']['images'];

        _isLoading = false;
        notifyListeners();

        return {
          'requestId': requestId,
          'images': images,
        };
      } else {
        final body = jsonDecode(response.body);
        _error = body['message'] ?? 'Failed to upload images';
      }
    } catch (e) {
      _error = 'Something went wrong: $e';
    }

    _isLoading = false;
    notifyListeners();
    return null;
  }

  /// Optional: Set correct MIME type based on extension
  MediaType? _getMediaType(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'webp':
        return MediaType('image', 'webp');
      default:
        return null;
    }
  }

  Future<void> createProductRequest(
      ProductRequest request, String requestId) async {
    _isLoading = true;
    _error = null;
    _success = null;
    notifyListeners();

    debugPrint("Creating product request using PUT and raw JSON...");

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        _error = "No token found";
        _isLoading = false;
        notifyListeners();
        debugPrint("No token found in SharedPreferences.");
        return;
      }
      debugPrint("URL for product request: $_baseUrl/$requestId");

      var uri = Uri.parse('$_baseUrl/$requestId');

      // Prepare JSON body
      final Map<String, dynamic> requestBody = {
        "title": request.title,
        "description": request.description,
        "category": request.category,
        "deadline": request.deadline,
        "priority": request.priority,
        "status": request.status.asString.toLowerCase(),
        "tags": request.tags,
        "specifications": request.specifications,
        "budget": request.budget,
      };

      debugPrint("JSON body: ${jsonEncode(requestBody)}");

      final response = await http.put(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint("Response status: ${response.statusCode}");
      debugPrint("Response body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        _success = 'Request submitted successfully';
        debugPrint("Product request submitted successfully.");
      } else {
        final body = jsonDecode(response.body);
        _error = body['message'] ?? 'Failed to create request';
        debugPrint("Error response: $_error");
      }
    } catch (e) {
      _error = 'Something went wrong: $e';
      debugPrint("Exception occurred: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchUserRequests() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      final userId = prefs.getString('user_id');
      
             // Debug info
             debugPrint("Token exists: ${token != null}");
             debugPrint("User ID from prefs: $userId");
      
      // Try to get user ID from UserModel if not found in prefs
      String? finalUserId = userId;
      if (finalUserId == null) {
        final userModel = await SharedPrefs.getUser();
        finalUserId = userModel?.id;
             // debugPrint("User ID from UserModel: $finalUserId");
      }

      if (finalUserId == null) {
        _error = 'User ID not found in SharedPreferences or UserModel';
        // debugPrint("ERROR: No user ID found anywhere");
        _isLoading = false;
        notifyListeners();
        return;
      }

      final url = '$_baseUrl/user/$finalUserId';
      // debugPrint("Fetching requests from: $url");

      final response = await http
          .get(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 12));
        
        // debugPrint("Response status: ${response.statusCode}");
        // debugPrint("Response body: ${response.body}");

        if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded['data'] != null && decoded['data']['requests'] != null) {
          final List data = decoded['data']['requests'];
          _userRequests = data.map((e) => ProductRequest.fromJson(e)).toList();
          // debugPrint("Successfully loaded ${_userRequests.length} requests");
        } else {
          // debugPrint("No requests data found in response");
          _userRequests = [];
        }
      } else {
        final body = jsonDecode(response.body);
        _error = body['message'] ?? 'Failed to load user requests';
        // debugPrint("API Error: $_error");
      }
    } on TimeoutException {
      _error = 'Request timed out. Pull to refresh.';
    } catch (e) {
      _error = 'Something went wrong: $e';
      // debugPrint("Exception: $e");
    }

    _isLoading = false;
    notifyListeners();
  }
  Future<void> updateProductRequest(ProductRequest request, String requestId) async {
  _isLoading = true;
  _error = null;
  _success = null;
  notifyListeners();

  debugPrint("Updating product request with PUT...");

  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      _error = "No token found";
      _isLoading = false;
      notifyListeners();
      debugPrint("No token found in SharedPreferences.");
      return;
    }

    final uri = Uri.parse("$_baseUrl/$requestId");
    debugPrint("PUT URL: $uri");

    // Build request body based on your sample payload
    final Map<String, dynamic> requestBody = {
      "title": request.title,
      "description": request.description,
      "category": request.category,
      "quantity": request.quantity,
      "specifications": request.specifications,
      "budget": request.budget,
      "deadline": request.deadline,
      "priority": request.priority,
      "tags": request.tags,
      "status": request.status.asString.toLowerCase(),
    };

    debugPrint("PUT body: ${jsonEncode(requestBody)}");

    final response = await http.put(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(requestBody),
    );

    debugPrint("Response status: ${response.statusCode}");
    debugPrint("Response body: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      _success = 'Request updated successfully';
      debugPrint("✅ Request updated successfully.");
    } else {
      final body = jsonDecode(response.body);
      _error = body['message'] ?? 'Failed to update request';
      debugPrint("❌ Update failed: $_error");
    }
  } catch (e) {
    _error = 'Something went wrong: $e';
    debugPrint("Exception during update: $e");
  }

  _isLoading = false;
  notifyListeners();
}

}
