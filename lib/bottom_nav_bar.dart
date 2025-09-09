import 'package:aartisau/home/view/my_items_page.dart';
import 'package:aartisau/home/view/product_request_screen.dart';
import 'package:aartisau/home/view/widgets/image_source_selector.dart';
import 'package:aartisau/order/view/order_list_page.dart';
import 'package:aartisau/product/provider/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:aartisau/home/view/home_screen.dart';
import 'package:aartisau/profile/view/profile_screen.dart';
import 'package:aartisau/core/constants/color.dart';
import 'package:provider/provider.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({Key? key}) : super(key: key);

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _selectedIndex = 0;
  bool _isUploading = false;

  final List<Widget> _screens = [
    const HomeScreen(),
    const MyItemsPage(),
    const OrderListScreen(),
    const ProfileScreen(),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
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
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/background.svg',
              fit: BoxFit.cover,
              alignment: Alignment.topLeft,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.22)),
          ),
          _screens[_selectedIndex],
          // Loading overlay for scanner uploads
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
      bottomNavigationBar: SizedBox(
        height: 100, // Increased height to accommodate floating button
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Bottom Navigation Container
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 15,
                      spreadRadius: 0,
                      offset: const Offset(0, -2),
                    ),
                  ],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavItem(Icons.home_outlined, Icons.home, 0, "Home"),
                    _buildNavItem(Icons.shopping_cart_outlined,
                        Icons.shopping_cart, 1, "Cart"),
                    const SizedBox(width: 80), // Wider gap for floating button
                    _buildNavItem(
                        Icons.favorite_border, Icons.favorite, 2, "Orders"),
                    _buildNavItem(Icons.account_circle_outlined,
                        Icons.account_circle, 3, "Profile"),
                  ],
                ),
              ),
            ),
            // Floating Scanner Button
            Positioned(
              bottom: 25, // Proper floating position
              child: GestureDetector(
                onTap: _isUploading ? null : _showImageSourceDialog,
                child: Container(
                  height: 70,
                  width: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: _isUploading
                          ? [Colors.grey, Colors.grey.withOpacity(0.8)]
                          : [
                              AartisauColors.buttonColor,
                              AartisauColors.buttonColor.withOpacity(0.8),
                            ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _isUploading
                            ? Colors.grey.withOpacity(0.3)
                            : AartisauColors.buttonColor.withOpacity(0.3),
                        blurRadius: 15,
                        spreadRadius: 0,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: _isUploading
                      ? const CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeWidth: 3,
                        )
                      : const Icon(
                          Icons.qr_code_scanner,
                          color: Colors.white,
                          size: 32,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 20)
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
      IconData unselectedIcon, IconData selectedIcon, int index, String label) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? selectedIcon : unselectedIcon,
              size: 28,
              color: isSelected ? AartisauColors.buttonColor : Colors.grey[500],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color:
                    isSelected ? AartisauColors.buttonColor : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
