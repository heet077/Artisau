import 'package:aartisau/chat/provider/chat_provider.dart';
import 'package:aartisau/notification/provider/notification_provider.dart';
import 'package:aartisau/order/provider/order_provider.dart';
import 'package:aartisau/product/provider/product_provider.dart';
import 'package:aartisau/splash_screen.dart';
import 'package:aartisau/profile/view/profile_screen.dart';
import 'package:aartisau/core/services/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
// Providers
import 'package:aartisau/auth/provider/auth_provider.dart';
import 'package:aartisau/profile/provider/user_provider.dart';
import 'package:aartisau/product/provider/estimate_provider.dart';
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling background message: ${message.messageId}");
}
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  // Initialize notification service
  await NotificationService().initialize();
  
  // Load environment variables
  try {
    await dotenv.load();
  } catch (e) {
    debugPrint("Could not load .env file: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => EstimateProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        title: 'AartiSau',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.grey,
          fontFamily: 'Roboto',
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        routes: {
          '/profile': (context) => const ProfileScreen(),
        },
        home: SplashScreen(),
      ),
    );
  }
}