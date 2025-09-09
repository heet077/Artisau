// payment_service.dart
import 'dart:convert';
import 'dart:developer';
import 'package:aartisau/core/services/url.dart';
import 'package:aartisau/payment/provider/payment_provider.dart';
import 'package:aartisau/profile/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentService {
  late Razorpay _razorpay;

  void init(BuildContext context, String addressId, String orderId) {
    debugPrint("[PaymentService] Initializing Razorpay...");
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (response) async {
      debugPrint("[PaymentService] Payment success event triggered");
      log("[PaymentService] EVENT_PAYMENT_SUCCESS Response: \$response");
      await handlePaymentSuccess(response, addressId, orderId, context);
    });
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  Future<String> getPaymentId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('paymentId') ?? '';
  }

  Future<void> handlePaymentSuccess(
    PaymentSuccessResponse response,
    String addressId,
    String orderId,
    BuildContext context,
  ) async {
    debugPrint("[PaymentService] Payment Success:");
    debugPrint("  paymentId: \${response.paymentId}");
    debugPrint("  orderId: \${response.orderId}");
    debugPrint("  signature: \${response.signature}");

    final paymentProvider = PaymentProvider();
    var paymentId = paymentProvider.paymentId;
    paymentId ??= await getPaymentId();
    paymentProvider
        .verifyPayment(
      paymentId: paymentId ?? '',
      razorpayPaymentId: response.paymentId ?? '',
      razorpayOrderId: response.orderId ?? '',
      razorpaySignature: response.signature ?? '',
      addressId: addressId,
    )
        .then((_) {
      debugPrint("[PaymentService] Payment verification completed");
      paymentProvider.createOrder(paymentId: paymentId ?? '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment Successful: \${response.paymentId}")),
      );
    }).catchError((error) {
      debugPrint("[PaymentService] Error during payment verification: \$error");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment Verification Failed")),
      );
      paymentProvider.failurePayment(
        paymentId: paymentId ?? '',
        description: "Payment verification failed",
      );
    });
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint("[PaymentService] Payment Failed:");
    debugPrint("  Code: \${response.code}");
    debugPrint("  Message: \${response.message}");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint(
        "[PaymentService] External Wallet Selected: \${response.walletName}");
  }

  Future<void> startPayment(
    double amountInRupees, {
    required String razorpayOrderId,
    required String paymentId,
    required String addressId,
    required VoidCallback onPaymentComplete,
  }) async {
    debugPrint("[PaymentService] Starting payment of ₹\$amountInRupees");

    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString("user");

    if (userString == null) {
      debugPrint("[PaymentService] User not found in SharedPreferences");
      return;
    }

    final user = UserModel.fromJson(jsonDecode(userString));

    var options = {
      'key': razorpayKeyId,
      'amount': (amountInRupees * 100).toInt(), // Convert to paise
      'name': user.name,
      'description': 'Product Payment',
      'order_id': razorpayOrderId,
      'prefill': {
        'contact': user.phone ?? '0000000000',
        'email': user.email,
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      debugPrint("[PaymentService] Opening Razorpay with options: \$options");
      _razorpay.open(options);
    } catch (e) {
      debugPrint("[PaymentService] Razorpay open error: \$e");
    }
  }

  void dispose() {
    debugPrint("[PaymentService] Disposing Razorpay instance");
    _razorpay.clear();
  }
}
