import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/estimate_model.dart';
import 'package:aartisau/core/services/url.dart';

class EstimateProvider with ChangeNotifier {
  EstimateModel? _estimate;
  bool _isLoading = false;

  EstimateModel? get estimate => _estimate;
  bool get isLoading => _isLoading;
  final String estimateApi = "$estimateUrl/estimates/request";

  Future<void> fetchEstimate(String productId) async {
    _isLoading = true;
    notifyListeners();

    final url = Uri.parse("$estimateApi/$productId");
    debugPrint("Fetching estimate from: $url");
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    try {
      final res = await http.get(url, headers: {
        'Authorization': 'Bearer $token',
      });
      debugPrint("Estimate Response status: ${res.statusCode}");
      log("Estimate Response body: ${res.body}");

      if (res.statusCode == 200) {
        final data = json.decode(res.body)['data'];
        _estimate = EstimateModel.fromJson(data);
      } else {
        throw Exception("Failed to load estimate");
      }
    } catch (e) {
      print("Error fetching estimate: $e");
    }

    _isLoading = false;
    notifyListeners();
  }
}
