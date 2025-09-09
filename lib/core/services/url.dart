//path: lib/core/services/url.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

final String authUrl = dotenv.env['AUTH_URL']!;
final String userUrl = dotenv.env['USER_URL']!;
final String productUrl = dotenv.env['PRODUCT_URL']!;
final String estimateUrl = dotenv.env['ESTIMATE_URL']!;
final String requestUrl = dotenv.env['REQUEST_URL']!;
final String paymentUrl = dotenv.env['PAYMENT_URL']!;
final String orderUrl = dotenv.env['ORDER_URL']!;
final String chatUrl = dotenv.env['CHAT_URL']!;
final String baseUrl = dotenv.env['BASE_URL']!;
final String razorpayKeyId = dotenv.env['RAZORPAY_KEY_ID']!;
final String razorpayKeySecret = dotenv.env['RAZORPAY_KEY_SECRET']!;
final String razorpayWebhookSecret = dotenv.env['RAZORPAY_WEBHOOK_SECRET']!;