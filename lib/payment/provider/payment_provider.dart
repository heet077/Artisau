import 'dart:convert';
import 'package:aartisau/core/services/url.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PaymentProvider with ChangeNotifier {
  bool isVerifying = false;
  bool _isCreating = false;
  String? verificationMessage;
  String? razorpayOrderId;
  String? paymentId;

  Future<void> verifyPayment({
    required String paymentId,
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required String addressId,
  }) async {
    isVerifying = true;
    verificationMessage = null;
    notifyListeners();

    debugPrint("[PaymentProvider] Starting payment verification...");
    debugPrint("  paymentId: $paymentId");
    debugPrint("  razorpayPaymentId: $razorpayPaymentId");
    debugPrint("  razorpayOrderId: $razorpayOrderId");
    debugPrint("  razorpaySignature: $razorpaySignature");
    debugPrint("  addressId: $addressId");

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        debugPrint("[PaymentProvider] Auth token not found");
        throw Exception("Authentication token not found");
      }

      final url = Uri.parse("$paymentUrl/verify");
      debugPrint("[PaymentProvider] Sending POST to $url");

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "paymentId": paymentId,
          "razorpayPaymentId": razorpayPaymentId,
          "razorpayOrderId": razorpayOrderId,
          "razorpaySignature": razorpaySignature,
          "addressId": addressId,
        }),
      );

      debugPrint("[PaymentProvider] Response status: ${response.statusCode}");
      debugPrint("[PaymentProvider] Response body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        verificationMessage =
            data['message'] ?? "Payment Verified Successfully";
        debugPrint(
            "[PaymentProvider] Verification Success: $verificationMessage");
      } else {
        final error = jsonDecode(response.body);
        verificationMessage = error['message'] ?? "Payment verification failed";
        debugPrint(
            "[PaymentProvider] Verification Failed: $verificationMessage");
        await failurePayment(
          paymentId: paymentId,
          description: verificationMessage!,
        );
      }
    } catch (e) {
      verificationMessage = "Error: ${e.toString()}";
      debugPrint("[PaymentProvider] Exception: ${e.toString()}");
      await failurePayment(
        paymentId: paymentId,
        description: verificationMessage!,
      );
    } finally {
      isVerifying = false;
      notifyListeners();
      debugPrint("[PaymentProvider] Verification complete");
    }
  }

  Future<void> failurePayment({
    required String paymentId,
    required String description,
  }) async {
    // Guard: Do not attempt to report failure without a valid paymentId
    if (paymentId.isEmpty) {
      debugPrint(
          "[PaymentProvider] Skipping failure report because paymentId is empty.");
      Fluttertoast.showToast(msg: "Payment reference not found. Please try again.");
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      debugPrint("[PaymentProvider] Auth token not found");
      throw Exception("Authentication token not found");
    }

    final url = Uri.parse("$paymentUrl/failure");
    debugPrint("[PaymentProvider] Sending failure POST to $url");
    debugPrint(
        "[PaymentProvider] Body: { paymentId: $paymentId, error: { description: $description } }");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "paymentId": paymentId,
          "error": {
            "description": description,
          }
        }),
      );

      debugPrint(
          "[PaymentProvider] Failure Response Status: ${response.statusCode}");
      debugPrint("[PaymentProvider] Failure Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(msg: "Please try again");
        debugPrint("[PaymentProvider] Payment failure recorded successfully.");
      } else {
        debugPrint("[PaymentProvider] Failed to record payment failure.");
      }
    } catch (e) {
      debugPrint("[PaymentProvider] Exception while reporting failure: $e");
    }
  }

  Future<Map<String, dynamic>?> createPaymentOrder({
    required String estimateId,
    required String addressId,
  }) async {
    if (_isCreating) {
      debugPrint("[PaymentProvider] Skipping create; a create call is already in progress.");
      return null;
    }
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      debugPrint("[PaymentProvider] Auth token not found");
      throw Exception("Authentication token not found");
    }

    final url = Uri.parse("$paymentUrl/create");
    debugPrint("[PaymentProvider] Sending POST to $url");
    debugPrint("[PaymentProvder] Body: {"
        "estimateId: $estimateId, "
        "addressId: $addressId}");

    try {
      _isCreating = true;
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "estimateId": estimateId,
          "addressId": addressId,
        }),
      );

      debugPrint("[PaymentProvider] Response: ${response.statusCode}");
      debugPrint("[PaymentProvider] Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body)['data'];

        //Store required fields
        razorpayOrderId = data['razorpayOrderId'];
        paymentId = data['paymentId'];
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('razorpayOrderId', razorpayOrderId!);
        await prefs.setString('paymentId', paymentId!);
        debugPrint("[PaymentProvider] Order ID: $razorpayOrderId");
        debugPrint("[PaymentProvider] Payment ID: $paymentId");

        return data;
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        if (error['message'] == 'Payment already exists for this estimate') {
          final existingPaymentId = paymentId ?? '';
          if (existingPaymentId.isNotEmpty) {
            failurePayment(
              paymentId: existingPaymentId,
              description: "Payment already exists for this estimate",
            );
          } else {
            // We don't have a payment id to associate; notify and skip reporting
            Fluttertoast.showToast(msg: "An existing payment was found for this estimate.");
            debugPrint(
                "[PaymentProvider] Existing payment found but no paymentId cached; not reporting failure.");
          }
        } else {
          debugPrint("[PaymentProvider] Error: ${error['message']}");
        }
      } else {
        final error = jsonDecode(response.body);
        debugPrint("[PaymentProvider] Error: ${error['message']}");
      }
    } catch (e) {
      debugPrint("[PaymentProvider] Exception: $e");
    } finally {
      _isCreating = false;
    }

    return null;
  }

  Future<Map<String, String>?> loadCachedPaymentReferences() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedOrderId = prefs.getString('razorpayOrderId') ?? '';
    final cachedPaymentId = prefs.getString('paymentId') ?? '';
    if (cachedOrderId.isNotEmpty && cachedPaymentId.isNotEmpty) {
      razorpayOrderId = cachedOrderId;
      paymentId = cachedPaymentId;
      debugPrint('[PaymentProvider] Using cached refs: orderId=$cachedOrderId, paymentId=$cachedPaymentId');
      return {
        'razorpayOrderId': cachedOrderId,
        'paymentId': cachedPaymentId,
      };
    }
    return null;
  }

  Future<Map<String, String>?> ensurePaymentOrder({
    required String estimateId,
    required String addressId,
  }) async {
    // 1) Try cached
    final cached = await loadCachedPaymentReferences();
    if (cached != null) {
      return cached;
    }
    // 2) Create new
    final created = await createPaymentOrder(estimateId: estimateId, addressId: addressId);
    if (created != null) {
      return {
        'razorpayOrderId': razorpayOrderId ?? '',
        'paymentId': paymentId ?? '',
      };
    }
    return null;
  }

  Future<void> createOrder({String? paymentId}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      debugPrint("[PaymentProvider] Auth token not found");
      throw Exception("Authentication token not found");
    }

    final url = Uri.parse("$paymentUrl/create-order");
    debugPrint("[PaymentProvider] Sending POST to $url");
    debugPrint("[PaymentProvider] create order paymentId $paymentId");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "paymentId": paymentId,
        }),
      );

      debugPrint("[PaymentProvider] Response status: ${response.statusCode}");
      debugPrint("[PaymentProvider] Response body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        debugPrint("[PaymentProvider] Order Created: ${data['message']}");
        // You can handle order data here
      } else {
        final error = jsonDecode(response.body);
        debugPrint(
            "[PaymentProvider] Order Creation Failed: ${error['message']}");
      }
    } catch (e) {
      debugPrint("[PaymentProvider] Exception while creating order: $e");
    }
  }
}
