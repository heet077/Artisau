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
    12,
        (index) => 'assets/home/${index + 1}.jpg',
  );

  int _currentImageIndex = 0;
  int _currentPage = 0;
  Timer? _timer;
  bool _isUploading = false;
  PageController? _pageController;
  bool _imagesPrecached = false;

  @override
  void initState() {
    super.initState();
    final int initial = (imagePaths.length * 1000);
    _currentPage = initial;
    _pageController ??= PageController(initialPage: initial);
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
          duration: const Duration(milliseconds: 2400), // smoother & longer
          curve: Curves.easeInOutCubicEmphasized, // buttery smooth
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

  // Inside build method
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    final bool isSmallScreen = screenHeight < 700 || screenWidth < 360;
    final double responsiveBottomPadding =
    isSmallScreen ? 100 : 120 + MediaQuery.of(context).padding.bottom;
    final double logoSize = screenWidth * 0.15; // dynamic logo size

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
              padding: EdgeInsets.only(bottom: responsiveBottomPadding),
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
                        SizedBox(height: isSmallScreen ? 0 : 10),

                        /// LOGO + TITLE + TAGLINE
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/icons/logo.png',
                              height: logoSize,
                            ),
                            const SizedBox(width: 6),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'AARTISAU',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: logoSize * 0.8  ,
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.0,
                                  ),
                                ),
                                Text(
                                  "Handcrafted ~ Handcrafted",
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.85),
                                    fontSize: screenWidth * 0.025,
                                    fontWeight: FontWeight.w300,
                                    letterSpacing: 0.7,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        )
                      ],
                    ),
                  ),

                  /// inside build → after logo section

                  /// space after logo (increased to push things down more)
                  SizedBox(height: screenHeight * 0.055), // ⬅️ increased spacing

// Image Slider
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final double boxSize = screenWidth * 0.82; // balanced size
                      return Container(
                        width: boxSize,
                        height: boxSize,
                        margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: PageView.builder(
                            controller: _pageController!,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: null,
                            onPageChanged: (index) {
                              setState(() {
                                _currentPage = index;
                                _currentImageIndex = index % imagePaths.length;
                              });
                            },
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
                      );
                    },
                  ),

                  /// space after image box (increased)
                  SizedBox(height: screenHeight * 0.01), // ⬅️ more spacing

// Scan Icon
                  GestureDetector(
                    onTap: _isUploading ? null : _showImageSourceDialog,
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        // color: Colors.black87,
                      ),
                      padding: EdgeInsets.all(isSmallScreen ? 12 : 14),
                      child: Image.asset(
                        'assets/icons/scan.png',
                        width: screenWidth * 0.12,
                        height: screenWidth * 0.12,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  /// space after scan icon
                  SizedBox(height: screenHeight * 0.02), // ⬅️ more spacing

// Share Your Idea Button
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.10),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C2C2C),
                        padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.12,
                            vertical: screenHeight * 0.01),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                        minimumSize: Size(double.infinity, screenHeight * 0.06),
                      ),
                      onPressed: _isUploading ? null : _showImageSourceDialog,
                      child: Text(
                        'SHARE YOUR IDEA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.060,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),

                  /// space after button
                  SizedBox(height: screenHeight * 0.04), // ⬅️ more spacing

// Bottom tagline
                  Text(
                    'Created by you, Crafted by us',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: screenWidth * 0.050,
                      height: 1.0,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.3,
                    ),
                  ),


                  SizedBox(height: screenHeight * 0.03),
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
