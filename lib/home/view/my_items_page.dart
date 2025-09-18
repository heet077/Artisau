import 'package:aartisau/core/services/shared_pref.dart';
import 'package:aartisau/enums/request_status.dart';
import 'package:aartisau/home/view/product_request_card.dart';
import 'package:aartisau/product/models/product_request_model.dart';
import 'package:aartisau/product/provider/product_provider.dart';
import 'package:aartisau/product/view/estimate_bill.dart';
import 'package:aartisau/profile/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:aartisau/core/constants/color.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:aartisau/home/view/widgets/image_source_selector.dart';
import 'package:aartisau/home/view/product_request_screen.dart';

class MyItemsPage extends StatefulWidget {
  const MyItemsPage({Key? key}) : super(key: key);

  @override
  State<MyItemsPage> createState() => _MyItemsPageState();
}

class _MyItemsPageState extends State<MyItemsPage> {
  bool _isLoading = false;
  UserModel? _user;
  // CameraDescription? _camera;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _user ??= await SharedPrefs.getUser();
    
    // Debug: Print user info
           // debugPrint("User loaded: ${_user?.id}");
           // debugPrint("User name: ${_user?.name}");
    
    await Provider.of<ProductProvider>(context, listen: false)
        .fetchUserRequests();
    
    // Debug: Check if requests were loaded
    // final productProvider = Provider.of<ProductProvider>(context, listen: false);
    // debugPrint("Requests loaded: ${productProvider.userRequests.length}");
    
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  // ignore: unused_element
  Future<void> _makePhoneCall(String number) async {
    // Request CALL_PHONE permission first
    var status = await Permission.phone.status;
    if (!status.isGranted) {
      status = await Permission.phone.request();
    }

    if (status.isGranted) {
      await FlutterPhoneDirectCaller.callNumber(number);
    } else {
      debugPrint("Phone call permission denied");
    }
  }

  /// Show error message using SnackBar
  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Handle loading state changes for image upload
  void _handleLoadingState(bool isLoading) {
    setState(() {
      _isUploading = isLoading;
    });
  }

  /// Handle errors from image selection/upload
  void _handleError(String error) {
    _showErrorMessage(error);
  }

  /// Handle selected images: upload then navigate to request screen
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

  /// Open the image source selection dialog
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
    final productProvider = Provider.of<ProductProvider>(context);
    final List<ProductRequest> requests = productProvider.userRequests;
    return Scaffold(
      // floatingActionButton: FloatingActionButton.extended(
      //   backgroundColor: AartisauColors.buttonColor,
      //   icon: const Icon(Icons.call, color: Colors.white),
      //   label: const Text('Call Us', style: TextStyle(color: Colors.white)),
      //   onPressed: () async {
      //     _makePhoneCall('+919116492511');
      //   },
      // ),
      backgroundColor: AartisauColors.background,
      appBar: AppBar(
        backgroundColor: AartisauColors.buttonColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: AartisauColors.brandWhite),
        title: const Text(
          'My Items',
          style: TextStyle(
            color: AartisauColors.brandWhite,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(color: AartisauColors.brandBlack),
            )
          : Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: RefreshIndicator(
                onRefresh: _loadData,
                child: requests.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 100),
                          Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.shopping_cart_outlined,
                                  size: 80,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'Your Cart is Empty',
                                  style: TextStyle(
                                    color: AartisauColors.blackText,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Start creating your custom products\nby sharing your ideas with us',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AartisauColors.greyText,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 30),
                                ElevatedButton(
                                  onPressed: _isUploading ? null : _showImageSourceDialog,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AartisauColors.buttonColor,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 32,
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'SHARE YOUR IDEA',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          16,
                          16,
                          120 + MediaQuery.of(context).padding.bottom,
                        ),
                        itemCount: requests.length,
                        itemBuilder: (context, index) {
                          final request = requests[index];

                          return GestureDetector(
                            onTap: () {
                              if (request.status ==
                                  RequestStatus.estimateProvided) {
                                final estimateStatus = request.id;

                                if (estimateStatus != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EstimateBillPage(
                                        estimateId: estimateStatus,
                                        user: _user!,
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                            // child: ProductItemCard(
                            //     item: request, user: _user!, camera: _camera!),
                            child: ProductRequestCard(
                              item: request,
                            ),
                          );
                        },
                      ),
              ),
            ),
    );
  }
}
