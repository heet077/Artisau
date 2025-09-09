import 'dart:async';
import 'package:aartisau/core/constants/color.dart';
import 'package:aartisau/home/view/product_request_screen.dart';
import 'package:aartisau/home/view/widgets/image_source_selector.dart';
import 'package:aartisau/notification/provider/notification_provider.dart';
import 'package:aartisau/notification/view/notification_screen.dart';
import 'package:aartisau/product/provider/product_provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> imagePaths = List.generate(
    38,
        (index) => 'assets/home_images/homeimage${index + 1}.jpg',
  );

  int _currentImageIndex = 0;
  Timer? _timer;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _startImageSlider();
    getNotificationPermission();
  }

  /// Request notification permission and print FCM token
  Future<void> getNotificationPermission() async {
    try {
      final messaging = FirebaseMessaging.instance;
      String? token = await messaging.getToken();
      print("FCM Token: $token");
      final notifProvider =
      Provider.of<NotificationProvider>(context, listen: false);
      if (token == null) {
        print("Failed to get FCM token");
        return;
      }
      notifProvider.registerFcmToken(token);
    } catch (e) {
      print("Error getting notification permission or token: $e");
    }
  }

  void _startImageSlider() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        _currentImageIndex = (_currentImageIndex + 1) % imagePaths.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Handle selected images and upload them
  Future<void> _handleSelectedImages(List<String> imagePaths) async {
    try {
      final provider = Provider.of<ProductProvider>(context, listen: false);
      final result = await provider.uploadImages(imagePaths);

      if (result != null) {
        final requestId = result['requestId'];
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductRequestScreen(
              imagePaths: imagePaths,
              requestId: requestId,
            ),
          ),
        );
      } else {
        _showErrorMessage(provider.error ?? "Upload failed");
      }
    } catch (e) {
      _showErrorMessage('Upload error: $e');
    }
  }

  /// Handle loading state changes
  void _handleLoadingState(bool isLoading) {
    setState(() {
      _isUploading = isLoading;
    });
  }

  /// Handle errors
  void _handleError(String error) {
    _showErrorMessage(error);
  }

  /// Show error message using SnackBar
  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Show the image source selection dialog
  void _showImageSourceDialog() {
    ImageSourceSelector.showImageSourceDialog(
      context,
      onImagesSelected: _handleSelectedImages,
      onLoadingStateChanged: _handleLoadingState,
      onError: _handleError,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Add enough bottom padding so content is not hidden behind the custom
    // bottom navigation bar and floating action button on smaller devices.
    final double _responsiveBottomPadding = 120 + MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: DefaultTextStyle.merge(
        style: const TextStyle(
          fontFamily: 'Helvetica Neue',
          fontFamilyFallback: ['Helvetica', 'Arial'],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: SvgPicture.asset(
                'assets/background.svg',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.22),
              ),
            ),
            SingleChildScrollView(
              padding: EdgeInsets.only(bottom: _responsiveBottomPadding),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.notifications_none,
                                color: AartisauColors.brandBlack,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                    const NotificationScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),

                        /// LOGO + TITLE + TAGLINE
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Logo + Title Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/icons/logo.png',
                                  height: 65,
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'AARTISAU',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 44,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Tagline - Centered below title
                            Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    "Handrafted",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Image.asset(
                                    'assets/logos/tilda.png',
                                    height: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    "Handcrafted",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    height: MediaQuery.of(context).size.height * 0.36,
                    margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      image: DecorationImage(
                        image: AssetImage(imagePaths[_currentImageIndex]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _isUploading ? null : _showImageSourceDialog,
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black87,
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Image.asset(
                        'assets/icons/scan.png',
                        width: 44,
                        height: 44,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0XFF262525),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 48, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _isUploading ? null : _showImageSourceDialog,
                    child: const Text(
                      'SHARE YOUR IDEA',
                      style: TextStyle(
                        color: AartisauColors.brandWhite,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Created by you, Crafted by us',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AartisauColors.brandWhite,
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            // Loading overlay
            if (_isUploading)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AartisauColors.brandWhite,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Uploading images...',
                        style: TextStyle(
                          color: AartisauColors.brandWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
