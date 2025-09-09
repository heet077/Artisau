// // lib/widgets/product_item_card.dart
// import 'package:aartisau/AR/view/camera_overlay_screen.dart';
// import 'package:aartisau/chat/view/chat_screen.dart';
// import 'package:aartisau/core/constants/color.dart';
// import 'package:aartisau/home/view/helpers/product_card_helper.dart';
// import 'package:aartisau/product/models/product_request_model.dart';
// import 'package:aartisau/product/view/estimate_bill.dart';
// import 'package:aartisau/profile/models/user_model.dart';
// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';

// class ProductItemCard extends StatelessWidget {
//   final ProductRequest item;
//   final VoidCallback? onTap;
//   final VoidCallback? onEstimateTap;
//   final UserModel user;
//   final CameraDescription camera;

//   const ProductItemCard({
//     Key? key,
//     required this.item,
//     this.onTap,
//     this.onEstimateTap,
//     required this.user,
//     required this.camera,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final hasEstimate = ProductCardHelper.hasEstimate(item);

//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 20),
//         decoration: BoxDecoration(
//           color: Color(0xFFFFFFFF),
//           borderRadius: BorderRadius.circular(24),
//           boxShadow: ProductCardHelper.getCardShadow(),
//           border: Border.all(
//             color: ModernColors.border,
//             width: 0.5,
//           ),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildContent(),
//             _buildFooter(context, hasEstimate),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildContent() {
//     return Padding(
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildProductInfo(),
//           const SizedBox(height: 20),
//           if (item.tags.isNotEmpty) ...[
//             _buildTags(),
//             const SizedBox(height: 20),
//           ],
//           _buildDetailsSection(),
//         ],
//       ),
//     );
//   }

//   Widget _buildProductInfo() {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildProductImage(),
//         const SizedBox(width: 16),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 item.title,
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.w700,
//                   color: ModernColors.textPrimary,
//                   height: 1.2,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 item.description,
//                 maxLines: 3,
//                 overflow: TextOverflow.ellipsis,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   color: ModernColors.textSecondary,
//                   height: 1.4,
//                 ),
//               ),
//               const SizedBox(height: 12),
//               _buildBudgetDisplay(),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildProductImage() {
//     return Container(
//       width: 110,
//       height: 110,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(20),
//         child: (item.images.isNotEmpty)
//             ? Image.network(
//                 item.images.first.url,
//                 fit: BoxFit.cover,
//                 errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
//               )
//             : _buildPlaceholderImage(),
//       ),
//     );
//   }

//   Widget _buildPlaceholderImage() {
//     final details =
//         ProductCardHelper.getPlaceholderDetails(item.title, item.category);

//     return Container(
//       color: details['color'],
//       child: Center(
//         child: Icon(
//           details['icon'],
//           size: 36,
//           color: details['iconColor'],
//         ),
//       ),
//     );
//   }

//   Widget _buildBudgetDisplay() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: ModernColors.success.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: ModernColors.success.withOpacity(0.2),
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             Icons.account_balance_wallet,
//             size: 16,
//             color: ModernColors.success,
//           ),
//           const SizedBox(width: 6),
//           Text(
//             item.budgetDisplay,
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               color: ModernColors.success,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTags() {
//     return Wrap(
//       spacing: 8,
//       runSpacing: 8,
//       children: item.tags
//           .map((tag) => Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: ModernColors.info.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(
//                     color: ModernColors.info.withOpacity(0.2),
//                   ),
//                 ),
//                 child: Text(
//                   tag,
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: ModernColors.info,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ))
//           .toList(),
//     );
//   }

//   Widget _buildDetailsSection() {
//     return Column(
//       children: [
//         _buildInfoRow(Icons.category_outlined, 'Category', item.category),
//         _buildInfoRow(
//             Icons.schedule_outlined, 'Deadline', item.formattedDeadline),
//         _buildInfoRow(Icons.straighten, 'Dimensions', item.dimensionsDisplay),
//         if (item.notes != null)
//           _buildInfoRow(Icons.note_outlined, 'Notes', item.notes!),
//         if (item.adminNotes != null)
//           _buildInfoRow(Icons.admin_panel_settings_outlined, 'Admin Notes',
//               item.adminNotes!),
//         _buildInfoRow(
//             Icons.access_time_outlined, 'Created', item.formattedCreatedAt),
//       ],
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: ModernColors.textTertiary.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(
//               icon,
//               size: 16,
//               color: ModernColors.textTertiary,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: RichText(
//               text: TextSpan(
//                 style: const TextStyle(fontSize: 13, height: 1.4),
//                 children: [
//                   TextSpan(
//                     text: '$label: ',
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w600,
//                       color: ModernColors.textSecondary,
//                     ),
//                   ),
//                   TextSpan(
//                     text: value,
//                     style: const TextStyle(
//                       color: ModernColors.textSecondary,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildFooter(BuildContext context, bool hasEstimate) {
//     return Container(
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: ModernColors.secondaryBackground,
//         borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
//         border: Border(
//           top: BorderSide(
//             color: ModernColors.divider,
//             width: 1,
//           ),
//         ),
//       ),
//       child: Row(
//         children: [
//           if (hasEstimate) ...[
//             Expanded(
//               child: _buildEstimateButton(context),
//             ),
//             const SizedBox(width: 12),
//           ] else ...[
//             Expanded(
//               child: _buildProcessingIndicator(),
//             ),
//             const SizedBox(width: 12),
//           ],
//           Container(
//             decoration: BoxDecoration(
//               color: ModernColors.cardBackground,
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(
//                 color: ModernColors.border,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.04),
//                   blurRadius: 4,
//                   offset: const Offset(0, 1),
//                 ),
//               ],
//             ),
//             child: IconButton(
//               icon: const Icon(Icons.view_in_ar, size: 22),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => CameraOverlayScreen(
//                       camera: camera,
//                       imageUrl: item.images.isNotEmpty
//                           ? item.images.first.url
//                           : 'https://via.placeholder.com/250',
//                     ),
//                   ),
//                 );
//               },
//               style: IconButton.styleFrom(
//                 foregroundColor: ModernColors.info,
//                 padding: const EdgeInsets.all(12),
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           _buildChatButton(context),
//         ],
//       ),
//     );
//   }

//   Widget _buildEstimateButton(BuildContext context) {
//     return ElevatedButton.icon(
//       onPressed: onEstimateTap ??
//           () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => EstimateBillPage(
//                   estimateId: item.id!,
//                   user: user,
//                 ),
//               ),
//             );
//           },
//       icon: const Icon(Icons.receipt_long, size: 18),
//       label: const Text(
//         'View Estimate',
//         style: TextStyle(fontWeight: FontWeight.w600),
//       ),
//       style: ElevatedButton.styleFrom(
//         backgroundColor: ModernColors.info,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         padding: const EdgeInsets.symmetric(vertical: 14),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16),
//         ),
//       ),
//     );
//   }

//   Widget _buildProcessingIndicator() {
//     return Container(
//       alignment: Alignment.center,
//       padding: const EdgeInsets.symmetric(vertical: 14),
//       decoration: BoxDecoration(
//         color: ModernColors.error.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: ModernColors.error.withOpacity(0.3),
//         ),
//       ),
//       child: Text(
//         'Pending...',
//         style: TextStyle(
//           fontSize: 14,
//           color: ModernColors.error,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }

//   Widget _buildChatButton(BuildContext context) {
//     return item.chatId != null
//         ? Container(
//             decoration: BoxDecoration(
//               color: ModernColors.cardBackground,
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(
//                 color: ModernColors.border,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.04),
//                   blurRadius: 4,
//                   offset: const Offset(0, 1),
//                 ),
//               ],
//             ),
//             child: IconButton(
//               icon: const Icon(Icons.chat_bubble_outline, size: 20),
//               onPressed: () {
//                 debugPrint("Chat Button Pressed ChatId: ${item.chatId}");
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => ChatScreen(
//                       chatId: item.chatId!,
//                       chatTitle: item.title!,
//                     ),
//                   ),
//                 );
//               },
//               style: IconButton.styleFrom(
//                 foregroundColor: ModernColors.textPrimary,
//                 padding: const EdgeInsets.all(12),
//               ),
//             ),
//           )
//         : const SizedBox.shrink();
//   }
// }
