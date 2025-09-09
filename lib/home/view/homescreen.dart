// import 'package:aartisau/home/view/my_items_page.dart';
// import 'package:aartisau/home/view/my_orders.dart';
// import 'package:aartisau/home/view/product_request_screen.dart';
// import 'package:aartisau/product/models/product_request_model.dart';
// import 'package:aartisau/product/provider/product_provider.dart';
// import 'package:aartisau/profile/provider/user_provider.dart';
// import 'package:aartisau/profile/view/profile_screen.dart';
// import 'package:aartisau/utils/common_widgets/app_header.dart';
// import 'package:aartisau/utils/image_utils/image_utils.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';
// import 'package:aartisau/utils/image_utils/convert_image.dart';
// import 'package:provider/provider.dart';

// class HomeScreen extends StatefulWidget {
//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   @override
//   void initState() {
//     super.initState();

//     // Delay provider calls until after the first frame
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       Provider.of<UserProvider>(context, listen: false).fetchUserProfile();
//       Provider.of<ProductProvider>(context, listen: false).fetchUserRequests();
//     });
//   }

//   final ImagePicker _picker = ImagePicker();

//   Future<void> _pickImage(ImageSource source) async {
//     try {
//       List<XFile> images = [];

//       if (source == ImageSource.gallery) {
//         images = await _picker.pickMultiImage();
//       } else if (source == ImageSource.camera) {
//         final XFile? captured =
//             await _picker.pickImage(source: ImageSource.camera);
//         if (captured != null) images.add(captured);
//       }

//       if (images.isNotEmpty) {
//         final compressedImages = await Future.wait(images.map((e) async {
//           final originalFile = File(e.path);
//           return await ImageUtils.compressAndConvertToJpeg(originalFile);
//         }));

//         final imagePaths = compressedImages.map((f) => f.path).toList();

//         // Upload to backend
//         final provider = Provider.of<ProductProvider>(context, listen: false);
//         final result = await provider.uploadImages(imagePaths);

//         if (result != null) {
//           final String requestId = result['requestId'];
//           final List uploadedImages = result['images'];

//           // Navigate to ProductRequestScreen with requestId
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => ProductRequestScreen(
//                 imagePaths: imagePaths,
//               ),
//             ),
//           );
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(provider.error ?? "Upload failed")),
//           );
//         }
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error picking image(s): $e')),
//       );
//     }
//   }

//   void _showImageSourceDialog() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (context) => Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//         ),
//         padding: EdgeInsets.all(20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 40,
//               height: 4,
//               decoration: BoxDecoration(
//                 color: Colors.grey[300],
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//             SizedBox(height: 20),
//             Text(
//               'Add Your Custom Product',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.grey[800],
//               ),
//             ),
//             SizedBox(height: 20),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 _buildImageSourceOption(
//                   icon: Icons.camera_alt,
//                   label: 'Camera',
//                   onTap: () {
//                     Navigator.pop(context);
//                     _pickImage(ImageSource.camera);
//                   },
//                 ),
//                 _buildImageSourceOption(
//                   icon: Icons.photo_library,
//                   label: 'Gallery',
//                   onTap: () {
//                     Navigator.pop(context);
//                     _pickImage(ImageSource.gallery);
//                   },
//                 ),
//               ],
//             ),
//             SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildImageSourceOption({
//     required IconData icon,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           color: Colors.orange[50],
//           borderRadius: BorderRadius.circular(15),
//           border: Border.all(color: Colors.orange[200]!),
//         ),
//         child: Column(
//           children: [
//             Icon(icon, size: 30, color: Colors.orange[700]),
//             SizedBox(height: 8),
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w500,
//                 color: Colors.orange[700],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final recentOrders = Provider.of<ProductProvider>(context).userRequests;
//     final isLoading = Provider.of<ProductProvider>(context).isLoading;

//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.white,
//         title: AppHeader(name: 'Aartisau'),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.notifications_outlined, color: Colors.grey[600]),
//             onPressed: () {
//               debugPrint("Notifications tapped");
//               Provider.of<UserProvider>(context, listen: false)
//                   .fetchUserProfile();
//               // Provider.of<ProductProvider>(context, listen: false)
//               //     .fetchUserRequests();
//             },
//           ),
//           IconButton(
//             icon: Icon(Icons.person_outline, color: Colors.grey[600]),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => ProfileScreen(),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//       body: RefreshIndicator(
//         onRefresh: () async {
//           // await Provider.of<UserProvider>(context, listen: false)
//           //     .fetchUserProfile();
//           await Provider.of<ProductProvider>(context, listen: false)
//               .fetchUserRequests();
//         },
//         child: SingleChildScrollView(
//           physics: AlwaysScrollableScrollPhysics(),
//           child: Padding(
//             padding: EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Welcome Section
//                 Container(
//                   width: double.infinity,
//                   padding: EdgeInsets.all(24),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [Colors.orange[400]!, Colors.orange[600]!],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Welcome to Aartisau!',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 24,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       SizedBox(height: 8),
//                       Text(
//                         'Turn your ideas into beautiful handmade products',
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.9),
//                           fontSize: 16,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 SizedBox(height: 30),

//                 // Main Action Button
//                 Container(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: _showImageSourceDialog,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.orange[600],
//                       foregroundColor: Colors.white,
//                       padding: EdgeInsets.symmetric(vertical: 20),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(15),
//                       ),
//                       elevation: 2,
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.add_a_photo, size: 24),
//                         SizedBox(width: 12),
//                         Text(
//                           'Create Custom Product',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 SizedBox(height: 30),

//                 // Quick Actions
//                 Text(
//                   'Quick Actions',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.grey[800],
//                   ),
//                 ),
//                 SizedBox(height: 15),

//                 Row(
//                   children: [
//                     Expanded(
//                       child: _buildQuickActionCard(
//                         icon: Icons.history,
//                         title: 'My Orders',
//                         subtitle: 'Track your requests',
//                         color: Colors.blue,
//                         onTap: () {
//                           // Navigator.push(
//                           //   context,
//                           //   MaterialPageRoute(
//                           //       builder: (_) => const MyOrdersPage()),
//                           // );
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (context) => MyItemsPage(
//                                 user: Provider.of<UserProvider>(context,
//                                         listen: false)
//                                     .user!,
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                     SizedBox(width: 15),
//                     Expanded(
//                       child: _buildQuickActionCard(
//                         icon: Icons.favorite_outline,
//                         title: 'Favorites',
//                         subtitle: 'Saved products',
//                         color: Colors.pink,
//                         onTap: () {},
//                       ),
//                     ),
//                   ],
//                 ),

//                 SizedBox(height: 30),

//                 // Recent Orders Section
//                 if (isLoading)
//                   Center(
//                     child: Padding(
//                       padding: EdgeInsets.symmetric(vertical: 20),
//                       child: CircularProgressIndicator(
//                         valueColor:
//                             AlwaysStoppedAnimation<Color>(Colors.orange[600]!),
//                       ),
//                     ),
//                   )
//                 else if (recentOrders.isNotEmpty) ...[
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'Recent Orders',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.grey[800],
//                         ),
//                       ),
//                       TextButton(
//                         onPressed: () {
//                           // Navigate to full orders list
//                         },
//                         child: Text(
//                           'View All',
//                           style: TextStyle(color: Colors.orange[600]),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 15),
//                   _buildRecentOrders(recentOrders),
//                 ] else ...[
//                   // Empty state when no orders
//                   Container(
//                     width: double.infinity,
//                     padding: EdgeInsets.all(24),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(15),
//                       border: Border.all(color: Colors.grey[200]!),
//                     ),
//                     child: Column(
//                       children: [
//                         Icon(
//                           Icons.shopping_bag_outlined,
//                           size: 48,
//                           color: Colors.grey[400],
//                         ),
//                         SizedBox(height: 12),
//                         Text(
//                           'No Orders Yet',
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.grey[600],
//                           ),
//                         ),
//                         SizedBox(height: 4),
//                         Text(
//                           'Start creating your first custom product',
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.grey[500],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],

//                 SizedBox(height: 30),

//                 // Categories
//                 Text(
//                   'Popular Categories',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.grey[800],
//                   ),
//                 ),
//                 SizedBox(height: 15),

//                 Container(
//                   height: 120,
//                   child: ListView(
//                     scrollDirection: Axis.horizontal,
//                     children: [
//                       _buildCategoryCard(
//                           'Furniture', Icons.chair, Colors.brown),
//                       _buildCategoryCard(
//                           'Jewelry', Icons.diamond, Colors.purple),
//                       _buildCategoryCard('Art', Icons.palette, Colors.green),
//                       _buildCategoryCard('Decor', Icons.home_work, Colors.blue),
//                       _buildCategoryCard(
//                           'Clothing', Icons.checkroom, Colors.pink),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildQuickActionCard({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(15),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.withOpacity(0.1),
//               spreadRadius: 1,
//               blurRadius: 5,
//               offset: Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               padding: EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Icon(icon, color: color, size: 24),
//             ),
//             SizedBox(height: 12),
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.grey[800],
//               ),
//             ),
//             SizedBox(height: 4),
//             Text(
//               subtitle,
//               style: TextStyle(
//                 fontSize: 12,
//                 color: Colors.grey[600],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildRecentOrders(List<ProductRequest> orders) {
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: NeverScrollableScrollPhysics(),
//       itemCount: orders.length > 3 ? 3 : orders.length, // Show only recent 3
//       itemBuilder: (context, index) {
//         final order = orders[index];
//         return _buildOrderCard(order);
//       },
//     );
//   }

//   Widget _buildOrderCard(ProductRequest order) {
//     // Get status color based on order status
//     Color statusColor = Colors.orange;
//     Color statusBgColor = Colors.orange[100]!;

//     if (order.status.toLowerCase() == 'completed' ||
//         order.status.toLowerCase() == 'delivered') {
//       statusColor = Colors.green;
//       statusBgColor = Colors.green[100]!;
//     } else if (order.status.toLowerCase() == 'in progress' ||
//         order.status.toLowerCase() == 'processing') {
//       statusColor = Colors.blue;
//       statusBgColor = Colors.blue[100]!;
//     } else if (order.status.toLowerCase() == 'cancelled') {
//       statusColor = Colors.red;
//       statusBgColor = Colors.red[100]!;
//     }

//     return Container(
//       margin: EdgeInsets.only(bottom: 12),
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             spreadRadius: 1,
//             blurRadius: 5,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           // Order Image/Icon
//           Container(
//             width: 60,
//             height: 60,
//             decoration: BoxDecoration(
//               color: Colors.orange[100],
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: order.images.isNotEmpty
//                 ? ClipRRect(
//                     borderRadius: BorderRadius.circular(10),
//                     child: Image.network(
//                       order.images.first.url,
//                       fit: BoxFit.cover,
//                     ),
//                   )
//                 : Icon(
//                     Icons.handyman,
//                     color: Colors.orange[600],
//                     size: 30,
//                   ),
//           ),
//           SizedBox(width: 16),
//           // Order Details
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   order.title,
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.grey[800],
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 SizedBox(height: 4),
//                 Text(
//                   order.category,
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//                 SizedBox(height: 8),
//                 Row(
//                   children: [
//                     Container(
//                       padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                       decoration: BoxDecoration(
//                         color: statusBgColor,
//                         borderRadius: BorderRadius.circular(6),
//                       ),
//                       child: Text(
//                         order.status,
//                         style: TextStyle(
//                           fontSize: 10,
//                           fontWeight: FontWeight.w500,
//                           color: statusColor,
//                         ),
//                       ),
//                     ),
//                     Spacer(),
//                     Text(
//                       "₹${order.budget['amount']?.toString() ?? '0'}",
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.grey[800],
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCategoryCard(String title, IconData icon, Color color) {
//     return Container(
//       margin: EdgeInsets.only(right: 12),
//       width: 100,
//       child: Column(
//         children: [
//           Container(
//             width: 70,
//             height: 70,
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(15),
//             ),
//             child: Icon(icon, color: color, size: 30),
//           ),
//           SizedBox(height: 8),
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//               color: Colors.grey[700],
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }
// }
