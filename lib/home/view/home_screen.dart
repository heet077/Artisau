import 'dart:async';

import 'package:aartisau/core/constants/color.dart';
import 'package:aartisau/core/services/notification_service.dart';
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

  // Design constants
  static const double kDesignWidth = 393.0;
  static const double kDesignHeight = 852.0;

  int _currentPage = 0;
  Timer? _timer;
  bool _isUploading = false;
  PageController? _pageController;
  bool _imagesPrecached = false;

  // Improved responsive sizing that considers both width and height
  double getResponsiveSize(double size) {
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final double screenWidth = mediaQuery.size.width;
    final double screenHeight = mediaQuery.size.height;

    // Calculate scale factors for both dimensions
    final double widthScale = screenWidth / kDesignWidth;
    final double heightScale = screenHeight / kDesignHeight;

    // Use the smaller scale factor to ensure content fits properly
    final double scale = widthScale < heightScale ? widthScale : heightScale;

    return size * scale;
  }

  // Text-specific scaling that considers text scale factor
  double getResponsiveTextSize(double size) {
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final double screenWidth = mediaQuery.size.width;
    final double textScaleFactor = mediaQuery.textScaleFactor.clamp(0.8, 1.3);

    // Base scaling on width
    final double scale = screenWidth / kDesignWidth;

    // Apply text scale factor for accessibility
    return size * scale * textScaleFactor;
  }

  // Icon-specific scaling
  double getResponsiveIconSize(double size) {
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final double screenWidth = mediaQuery.size.width;

    // Icons should scale with width but have reasonable bounds
    final double scale = (screenWidth / kDesignWidth).clamp(0.8, 1.5);

    return size * scale;
  }

  // Padding/margin scaling
  double getResponsiveSpacing(double spacing) {
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final double screenWidth = mediaQuery.size.width;
    final double screenHeight = mediaQuery.size.height;

    // Use average of width and height scaling for spacing
    final double widthScale = screenWidth / kDesignWidth;
    final double heightScale = screenHeight / kDesignHeight;
    final double scale = (widthScale + heightScale) / 2;

    return spacing * scale;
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
      final notificationService = NotificationService();
      String? token = await notificationService.getFCMToken();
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
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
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
                      padding: EdgeInsets.only(right: getResponsiveSpacing(24)),
                      child: IconButton(
                        iconSize: getResponsiveIconSize(24),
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

                  SizedBox(height: getResponsiveSpacing(10)),

                  /// LOGO + TITLE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/icons/logo.png',
                        height: getResponsiveSize(70.0),
                      ),
                      SizedBox(width: getResponsiveSpacing(6)),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'AARTISAU',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: getResponsiveTextSize(47.0),
                                letterSpacing: getResponsiveSpacing(1.5),
                                fontWeight: FontWeight.w400,
                                height: 1.0,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                left: getResponsiveSpacing(50.0),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Handrafted",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: getResponsiveTextSize(9.8),
                                      fontWeight: FontWeight.w300,
                                      letterSpacing: getResponsiveSpacing(0.9),
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(width: getResponsiveSpacing(4)),
                                  Image.asset(
                                    'assets/logos/tilda.png',
                                    height: getResponsiveSize(9.8 * 1.2),
                                    fit: BoxFit.contain,
                                  ),
                                  SizedBox(width: getResponsiveSpacing(4)),
                                  Text(
                                    "Handcrafted",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: getResponsiveTextSize(9.8),
                                      fontWeight: FontWeight.w300,
                                      letterSpacing: getResponsiveSpacing(0.9),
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

                  SizedBox(height: getResponsiveSpacing(30)),

                  /// Image slider
                  Expanded(
                    child: Container(
                      width: screenWidth * 0.85,
                      margin: EdgeInsets.symmetric(
                        horizontal: getResponsiveSpacing(20),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(getResponsiveSpacing(16)),
                        child: PageView.builder(
                          controller: _pageController!,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final int realIndex = index % imagePaths.length;
                            return Transform.scale(
                              scale: 1.05, // Slightly zoom in the image
                              alignment: Alignment.center,
                              child: Image.asset(
                                imagePaths[realIndex],
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: getResponsiveSpacing(20)),

                  /// Scan Icon
                  GestureDetector(
                    onTap: _isUploading ? null : _showImageSourceDialog,
                    child: Image.asset(
                      'assets/icons/scan.png',
                      width: getResponsiveSize(47.0),
                      height: getResponsiveSize(47.0),
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(height: getResponsiveSpacing(20)),

                  /// Share Idea button
                  Container(
                    width: screenWidth * 0.85,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C2C2C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(getResponsiveSpacing(12)),
                        ),
                        elevation: 0,
                        minimumSize: Size(
                          double.infinity,
                          getResponsiveSize(50.0),
                        ),
                      ),
                      onPressed: _isUploading ? null : _showImageSourceDialog,
                      child: Text(
                        'SHARE YOUR IDEA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: getResponsiveTextSize(23.5),
                          fontWeight: FontWeight.w600,
                          letterSpacing: getResponsiveSpacing(1.0),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: getResponsiveSpacing(20)),

                  /// Tagline
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: getResponsiveSpacing(30),
                    ),
                    child: Text(
                      'Created by you, Crafted by us',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: getResponsiveTextSize(19.65),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  SizedBox(height: getResponsiveSpacing(10)),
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
                      SizedBox(height: getResponsiveSpacing(16)),
                      Text(
                        'Uploading images...',
                        style: TextStyle(
                          color: AartisauColors.brandWhite,
                          fontSize: getResponsiveTextSize(16),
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