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
    10,
        (index) => 'assets/home/${index + 1}.jpg',
  );

  final double kDesignWidth = 393.0; // Reference width (e.g., iPhone 14 Pro)
  final double kDesignHeight = 852.0; // Reference height (e.g., iPhone 14 Pro)

  int _currentPage = 0;
  Timer? _timer;
  bool _isUploading = false;
  PageController? _pageController;
  bool _imagesPrecached = false;

  double getProportionalSize(double size) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final scaleFactor = (screenWidth + screenHeight) / (kDesignWidth + kDesignHeight);
    return size * scaleFactor;
  }

  @override
  void initState() {
    super.initState();
    final int initial = (imagePaths.length * 1000);
    _currentPage = initial;
    _pageController ??= PageController(initialPage: initial);
    _startImageSlider();
    getNotificationPermission();
  }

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_imagesPrecached) {
      for (final path in imagePaths) {
        precacheImage(AssetImage(path), context);
      }
      _imagesPrecached = true;
    }
  }

  void _startImageSlider() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) return;
      final int nextPage = _currentPage + 1;
      final controller = _pageController;
      if (controller != null && controller.hasClients) {
        controller.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 2400),
          curve: Curves.easeInOutCubicEmphasized,
        );
        _currentPage = nextPage;
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController?.dispose();
    super.dispose();
  }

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

  void _handleLoadingState(bool isLoading) {
    setState(() {
      _isUploading = isLoading;
    });
  }

  void _handleError(String error) {
    _showErrorMessage(error);
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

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
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final safeAreaTop = MediaQuery.of(context).padding.top;
    final safeAreaBottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
      body: DefaultTextStyle.merge(
        style: const TextStyle(
          fontFamily: 'Helvetica Neue',
          fontFamilyFallback: ['Helvetica', 'Arial'],
        ),
        child: Stack(
          children: [
            /// Background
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

            /// Main Content
            Container(
              padding: EdgeInsets.only(top: safeAreaTop, bottom: safeAreaBottom),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  /// Notification Icon
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: EdgeInsets.only(right: getProportionalSize(24)),
                      child: IconButton(
                        iconSize: getProportionalSize(24),
                        icon: const Icon(
                          Icons.notifications_none,
                          color: AartisauColors.brandBlack,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  SizedBox(height: getProportionalSize(10)),
                  /// LOGO + TITLE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/icons/logo.png',
                        height: getProportionalSize(70.0),
                      ),
                      SizedBox(width: getProportionalSize(6)),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'AARTISAU',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: getProportionalSize(47.0),
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w400,
                                height: 1.0,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                left: getProportionalSize(58.0),
                              ),
                              child: Row( // Changed from Text to Row
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Handrafted",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: getProportionalSize(9.8),
                                      fontWeight: FontWeight.w300,
                                      letterSpacing: 0.9,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(width: getProportionalSize(4)), // Spacing before tilda image
                                  Image.asset(
                                    'assets/logos/tilda.png', // Your tilda image
                                    height: getProportionalSize(9.8 * 1.2), // Match text height
                                    fit: BoxFit.contain,
                                  ),
                                  SizedBox(width: getProportionalSize(4)), // Spacing after tilda image
                                  Text(
                                    "Handcrafted",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: getProportionalSize(9.8),
                                      fontWeight: FontWeight.w300,
                                      letterSpacing: 0.9,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: getProportionalSize(30)),
                  /// Image slider
                  Expanded(
                    child: Container(
                      width: screenWidth * 0.85,
                      margin: EdgeInsets.symmetric(
                        horizontal: getProportionalSize(20),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(getProportionalSize(16)),
                        child: PageView.builder(
                          controller: _pageController!,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final int realIndex = index % imagePaths.length;
                            return Image.asset(
                              imagePaths[realIndex],
                              fit: BoxFit.cover,
                              width: double.infinity,
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: getProportionalSize(20)),
                  /// Scan Icon
                  GestureDetector(
                    onTap: _isUploading ? null : _showImageSourceDialog,
                    child: Image.asset(
                      'assets/icons/scan.png',
                      width: getProportionalSize(47.0),
                      height: getProportionalSize(47.0),
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(height: getProportionalSize(20)),
                  /// Share Idea button
                  Container(
                    width: screenWidth * 0.85,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C2C2C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(getProportionalSize(12)),
                        ),
                        elevation: 0,
                        minimumSize: Size(
                          double.infinity,
                          getProportionalSize(50.0),
                        ),
                      ),
                      onPressed: _isUploading ? null : _showImageSourceDialog,
                      child: Text(
                        'SHARE YOUR IDEA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: getProportionalSize(23.5),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: getProportionalSize(20)),
                  /// Tagline
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: getProportionalSize(30),
                    ),
                    child: Text(
                      'Created by you, Crafted by us',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: getProportionalSize(19.65),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  SizedBox(height: getProportionalSize(10)),
                ],
              ),
            ),

            /// Loading Overlay
            if (_isUploading)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AartisauColors.brandWhite,
                        ),
                      ),
                      SizedBox(height: getProportionalSize(16)),
                      Text(
                        'Uploading images...',
                        style: TextStyle(
                          color: AartisauColors.brandWhite,
                          fontSize: getProportionalSize(16),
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