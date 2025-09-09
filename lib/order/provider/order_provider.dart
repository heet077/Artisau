import 'dart:convert';
import 'dart:developer';
import 'package:aartisau/order/models/order_tracking_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/url.dart';
import '../models/order_model.dart';

class OrderProvider with ChangeNotifier {
  List<OrderModel> _userOrders = [];
  OrderModel? _selectedOrder;
  OrderTracking? _trackingDetails;
  bool isLoading = false;

  List<OrderModel> get userOrders => _userOrders;
  OrderModel? get selectedOrder => _selectedOrder;
  OrderTracking? get trackingDetails => _trackingDetails;

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<void> fetchUserOrders(
      {String? status, int page = 1, int limit = 10}) async {
    isLoading = true;
    notifyListeners();
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$orderUrl/my-orders');
      final res = await http.get(uri, headers: headers);
      debugPrint("[OrderProvider] Fetching user orders from: $uri");
      debugPrint("[OrderProvider] Response status: ${res.statusCode}");
      log("[OrderProvider] Response body: ${res.body}");
      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        _userOrders = (body['data']['orders'] as List)
            .map((e) => OrderModel.fromJson(e))
            .toList();
      } else {
        print("Failed to fetch user orders: ${res.body}");
      }
    } catch (e) {
      print("Exception in fetchUserOrders: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchOrderDetails(String orderId) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$orderUrl/$orderId');
      final res = await http.get(uri, headers: headers);
      debugPrint("[OrderProvider] fetchOrderDetails from: $uri");
      debugPrint("[OrderProvider] Response status: ${res.statusCode}");
      log("[OrderProvider] fetchOrderDetails Response body: ${res.body}");

      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = json.decode(res.body);
        _selectedOrder = OrderModel.fromJson(body['data']);
      } else {
        print("Failed to fetch order details: ${res.body}");
      }
    } catch (e) {
      print("Exception in fetchOrderDetails: $e");
    }
    notifyListeners();
  }

  Future<void> fetchOrderTracking(String orderId) async {
    debugPrint("[OrderTracking] Fetching tracking details for order: $orderId");
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$orderUrl/$orderId/tracking');
      final res = await http.get(uri, headers: headers);
      debugPrint("[OrderTracking] fetchOrderTracking from: $uri");
      debugPrint("[OrderTracking] Response status: ${res.statusCode}");
      log("[OrderTracking] fetchOrderTracking Response body: ${res.body}");
      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        _trackingDetails = body['data'];
      } else {
        print("Failed to fetch tracking: ${res.body}");
      }
    } catch (e) {
      print("Exception in fetchOrderTracking: $e");
    }
    notifyListeners();
  }

  Future<bool> cancelOrder(String orderId, String reason) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$orderUrl/$orderId/cancel');
      final res = await http.put(
        uri,
        headers: headers,
        body: jsonEncode({'reason': reason}),
      );

      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        _selectedOrder = OrderModel.fromJson(body['data']);
        await fetchUserOrders(); // Refresh
        return true;
      } else {
        print("Failed to cancel order: ${res.body}");
      }
    } catch (e) {
      print("Exception in cancelOrder: $e");
    }
    return false;
  }
  Future<void> trackOrder(String orderId) async {
  debugPrint("[OrderProvider] Tracking order: $orderId");
  try {
    final headers = await _getHeaders();
    final uri = Uri.parse('$orderUrl/$orderId/tracking');

    final res = await http.get(uri, headers: headers);

    debugPrint("[OrderProvider] trackOrder Response Status: ${res.statusCode}");
    log("[OrderProvider] trackOrder Response Body: ${res.body}");

    if (res.statusCode == 200) {
      final body = json.decode(res.body);
      _trackingDetails = OrderTracking.fromJson(body['data']);
    } else {
      _trackingDetails = null;
      print("Failed to track order: ${res.body}");
    }
  } catch (e) {
    _trackingDetails = null;
    print("Exception in trackOrder: $e");
  }
  notifyListeners();
}

}
