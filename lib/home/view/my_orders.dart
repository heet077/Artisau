// import 'package:aartisau/product/models/estimate_model.dart';
// import 'package:aartisau/product/models/product_request_model.dart';
// import 'package:aartisau/product/provider/estimate_provider.dart';
// import 'package:aartisau/product/provider/product_provider.dart';
// import 'package:aartisau/product/view/estimate_bill.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// class MyOrdersPage extends StatelessWidget {
//   const MyOrdersPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final requestProvider = Provider.of<ProductProvider>(context);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("My Orders"),
//         centerTitle: true,
//         backgroundColor: Colors.orange[600],
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: RefreshIndicator(
//         onRefresh: () => requestProvider.fetchUserRequests(),
//         child: requestProvider.isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : requestProvider.userRequests.isEmpty
//                 ? const Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.inbox_outlined,
//                             size: 64, color: Colors.grey),
//                         SizedBox(height: 16),
//                         Text(
//                           "No requests found",
//                           style: TextStyle(fontSize: 18, color: Colors.grey),
//                         ),
//                       ],
//                     ),
//                   )
//                 : ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: requestProvider.userRequests.length,
//                     itemBuilder: (context, index) {
//                       final request = requestProvider.userRequests[index];
//                       return _buildOrderCard(context, request);
//                     },
//                   ),
//       ),
//     );
//   }

//   Widget _buildOrderCard(BuildContext context, ProductRequest order) {
//     Color statusColor = _getStatusColor(order.status);
//     Color statusBgColor = _getStatusBackgroundColor(order.status);

//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       elevation: 3,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: InkWell(
//         onTap: () => _showOrderDetails(context, order),
//         borderRadius: BorderRadius.circular(16),
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header Row - Title and Status
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           order.title,
//                           style: const TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.black87,
//                           ),
//                         ),
//                         const SizedBox(height: 6),
//                         Row(
//                           children: [
//                             Icon(Icons.category,
//                                 size: 16, color: Colors.grey[600]),
//                             const SizedBox(width: 6),
//                             Text(
//                               order.category.toUpperCase(),
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.grey[600],
//                                 fontWeight: FontWeight.w600,
//                                 letterSpacing: 0.5,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Container(
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                     decoration: BoxDecoration(
//                       color: statusBgColor,
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(color: statusColor.withOpacity(0.3)),
//                     ),
//                     child: Text(
//                       order.status.replaceAll('_', ' ').toUpperCase(),
//                       style: TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.bold,
//                         color: statusColor,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 16),

//               // Description
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.grey[50],
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.grey[200]!),
//                 ),
//                 child: Text(
//                   order.description,
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.grey[700],
//                     height: 1.4,
//                   ),
//                   maxLines: 3,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),

//               const SizedBox(height: 16),

//               // Specifications Row
//               if (order.specifications.isNotEmpty) ...[
//                 const Text(
//                   'Specifications',
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Wrap(
//                   spacing: 8,
//                   runSpacing: 8,
//                   children: [
//                     if (order.specifications['material'] != null)
//                       _buildSpecChip(Icons.build_outlined, 'Material',
//                           order.specifications['material']),
//                     if (order.specifications['color'] != null)
//                       _buildSpecChip(Icons.palette_outlined, 'Color',
//                           order.specifications['color']),
//                     if (order.dimensionsDisplay.isNotEmpty)
//                       _buildSpecChip(
//                           Icons.straighten, 'Size', order.dimensionsDisplay),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//               ],

//               // Tags
//               if (order.tags.isNotEmpty) ...[
//                 const Text(
//                   'Tags',
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Wrap(
//                   spacing: 6,
//                   runSpacing: 6,
//                   children: order.tags
//                       .take(4)
//                       .map((tag) => Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 10, vertical: 6),
//                             decoration: BoxDecoration(
//                               color: Colors.blue[50],
//                               borderRadius: BorderRadius.circular(16),
//                               border: Border.all(color: Colors.blue[200]!),
//                             ),
//                             child: Text(
//                               tag,
//                               style: TextStyle(
//                                 fontSize: 11,
//                                 color: Colors.blue[700],
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ))
//                       .toList(),
//                 ),
//                 const SizedBox(height: 16),
//               ],

//               // Budget and Priority Row
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.green[50],
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.green[200]!),
//                 ),
//                 child: Row(
//                   children: [
//                     // Budget
//                     Expanded(
//                       child: Row(
//                         children: [
//                           Icon(Icons.account_balance_wallet_outlined,
//                               size: 16, color: Colors.green[700]),
//                           const SizedBox(width: 6),
//                           Text(
//                             'Budget: ',
//                             style: TextStyle(
//                               fontSize: 12,
//                               color: Colors.grey[600],
//                             ),
//                           ),
//                           Text(
//                             order.budgetDisplay,
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.green[700],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),

//                     // Priority
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 8, vertical: 4),
//                       decoration: BoxDecoration(
//                         color:
//                             _getPriorityColor(order.priority).withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(
//                           color: _getPriorityColor(order.priority)
//                               .withOpacity(0.3),
//                         ),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(
//                             _getPriorityIcon(order.priority),
//                             size: 14,
//                             color: _getPriorityColor(order.priority),
//                           ),
//                           const SizedBox(width: 4),
//                           Text(
//                             order.priority.toUpperCase(),
//                             style: TextStyle(
//                               fontSize: 11,
//                               color: _getPriorityColor(order.priority),
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 16),

//               // Request ID and Dates Row
//               Row(
//                 children: [
//                   // Request ID
//                   if (order.requestId != null) ...[
//                     Icon(Icons.confirmation_number_outlined,
//                         size: 14, color: Colors.grey[600]),
//                     const SizedBox(width: 4),
//                     Text(
//                       'ID: ${order.requestId!}',
//                       style: TextStyle(
//                         fontSize: 11,
//                         color: Colors.grey[600],
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                   ],

//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Icon(Icons.access_time_outlined,
//                                 size: 12, color: Colors.grey[600]),
//                             const SizedBox(width: 4),
//                             Flexible(
//                               child: Text(
//                                 'Created: ${order.formattedCreatedAt}',
//                                 style: TextStyle(
//                                   fontSize: 10,
//                                   color: Colors.grey[600],
//                                 ),
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 2),
//                         Row(
//                           children: [
//                             Icon(Icons.event_outlined,
//                                 size: 12, color: Colors.grey[600]),
//                             const SizedBox(width: 4),
//                             Flexible(
//                               child: Text(
//                                 'Deadline: ${order.formattedDeadline}',
//                                 style: TextStyle(
//                                   fontSize: 10,
//                                   color: Colors.grey[600],
//                                 ),
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),

//               // Show Estimate Button if estimate is provided
//               if (order.status.toLowerCase() == 'estimate_provided') ...[
//                 const SizedBox(height: 16),
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton.icon(
//                     onPressed: () {
//                       if (order.id == null) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content:
//                                 Text("No estimate available for this order."),
//                           ),
//                         );
//                         return;
//                       }
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => EstimateBillPage(
//                             estimateId: order.id!,
//                           ),
//                         ),
//                       );
//                     },
//                     icon: const Icon(Icons.receipt_long_outlined, size: 18),
//                     label: const Text("View Estimate"),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.deepPurple,
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       elevation: 2,
//                     ),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSpecChip(IconData icon, String label, String value) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.grey[100],
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey[300]!),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 14, color: Colors.grey[600]),
//           const SizedBox(width: 6),
//           Text(
//             '$label: ',
//             style: TextStyle(
//               fontSize: 11,
//               color: Colors.grey[600],
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 11,
//               color: Colors.grey[800],
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'completed':
//       case 'delivered':
//       case 'accepted':
//         return Colors.green;
//       case 'under_review':
//       case 'estimate_provided':
//         return Colors.blue;
//       case 'pending':
//         return Colors.orange;
//       case 'cancelled':
//       case 'rejected':
//         return Colors.red;
//       default:
//         return Colors.grey;
//     }
//   }

//   Color _getStatusBackgroundColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'completed':
//       case 'delivered':
//       case 'accepted':
//         return Colors.green[100]!;
//       case 'under_review':
//       case 'estimate_provided':
//         return Colors.blue[100]!;
//       case 'pending':
//         return Colors.orange[100]!;
//       case 'cancelled':
//       case 'rejected':
//         return Colors.red[100]!;
//       default:
//         return Colors.grey[100]!;
//     }
//   }

//   IconData _getPriorityIcon(String priority) {
//     switch (priority.toLowerCase()) {
//       case 'urgent':
//         return Icons.warning_amber_outlined;
//       case 'high':
//         return Icons.keyboard_double_arrow_up;
//       case 'medium':
//         return Icons.remove;
//       case 'low':
//         return Icons.keyboard_double_arrow_down;
//       default:
//         return Icons.remove;
//     }
//   }

//   Color _getPriorityColor(String priority) {
//     switch (priority.toLowerCase()) {
//       case 'urgent':
//         return Colors.red;
//       case 'high':
//         return Colors.orange;
//       case 'medium':
//         return Colors.blue;
//       case 'low':
//         return Colors.green;
//       default:
//         return Colors.grey;
//     }
//   }

//   void _showOrderDetails(BuildContext context, ProductRequest order) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) => DraggableScrollableSheet(
//         initialChildSize: 0.8,
//         maxChildSize: 0.95,
//         minChildSize: 0.5,
//         expand: false,
//         builder: (context, scrollController) => OrderDetailsSheet(
//           order: order,
//           scrollController: scrollController,
//         ),
//       ),
//     );
//   }
// }

// class OrderDetailsSheet extends StatelessWidget {
//   final ProductRequest order;
//   final ScrollController scrollController;

//   const OrderDetailsSheet({
//     Key? key,
//     required this.order,
//     required this.scrollController,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Handle bar
//           Center(
//             child: Container(
//               width: 40,
//               height: 4,
//               decoration: BoxDecoration(
//                 color: Colors.grey[300],
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//           ),
//           const SizedBox(height: 20),

//           // Header
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   order.title,
//                   style: const TextStyle(
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: MyOrdersPage()._getStatusBackgroundColor(order.status),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   order.status.toUpperCase(),
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.bold,
//                     color: MyOrdersPage()._getStatusColor(order.status),
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 20),

//           Expanded(
//             child: ListView(
//               controller: scrollController,
//               children: [
//                 // Basic Info
//                 _buildSection('Basic Information', [
//                   _buildDetailRow('Request ID', order.requestId ?? 'N/A'),
//                   _buildDetailRow('Category', order.category.toUpperCase()),
//                   _buildDetailRow('Priority', order.priority.toUpperCase()),
//                   _buildDetailRow('Budget', order.budgetDisplay),
//                 ]),

//                 // Description
//                 _buildSection('Description', [
//                   Text(
//                     order.description,
//                     style: const TextStyle(fontSize: 16),
//                   ),
//                 ]),

//                 // Specifications
//                 if (order.specifications.isNotEmpty)
//                   _buildSection('Specifications', [
//                     if (order.dimensionsDisplay.isNotEmpty)
//                       _buildDetailRow('Dimensions', order.dimensionsDisplay),
//                     if (order.specifications['material'] != null)
//                       _buildDetailRow(
//                           'Material', order.specifications['material']),
//                     if (order.specifications['color'] != null)
//                       _buildDetailRow('Color', order.specifications['color']),
//                     if (order.specifications['weight'] != null)
//                       _buildDetailRow(
//                           'Weight', '${order.specifications['weight']} kg'),
//                     if (order.specifications['customRequirements'] != null &&
//                         order.specifications['customRequirements']
//                             .toString()
//                             .isNotEmpty)
//                       _buildDetailRow('Custom Requirements',
//                           order.specifications['customRequirements']),
//                   ]),

//                 // Tags
//                 if (order.tags.isNotEmpty)
//                   _buildSection('Tags', [
//                     Wrap(
//                       spacing: 8,
//                       runSpacing: 8,
//                       children: order.tags
//                           .map((tag) => Chip(
//                                 label: Text(tag),
//                                 backgroundColor: Colors.blue[50],
//                                 labelStyle: TextStyle(color: Colors.blue[700]),
//                               ))
//                           .toList(),
//                     ),
//                   ]),

//                 // Dates
//                 _buildSection('Timeline', [
//                   _buildDetailRow('Created', order.formattedCreatedAt),
//                   _buildDetailRow('Deadline', order.formattedDeadline),
//                   if (order.updatedAt != null)
//                     _buildDetailRow('Last Updated', order.formattedCreatedAt),
//                 ]),

//                 // Notes
//                 if (order.notes != null && order.notes!.isNotEmpty)
//                   _buildSection('Notes', [
//                     Text(
//                       order.notes!,
//                       style: const TextStyle(fontSize: 16),
//                     ),
//                   ]),

//                 // Status History
//                 if (order.statusHistory != null &&
//                     order.statusHistory!.isNotEmpty)
//                   _buildSection('Status History', [
//                     ...order.statusHistory!
//                         .map((history) => Container(
//                               margin: const EdgeInsets.only(bottom: 8),
//                               padding: const EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 color: Colors.grey[50],
//                                 borderRadius: BorderRadius.circular(8),
//                                 border: Border.all(color: Colors.grey[200]!),
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     history['status']
//                                             ?.toString()
//                                             .toUpperCase() ??
//                                         '',
//                                     style: const TextStyle(
//                                         fontWeight: FontWeight.bold),
//                                   ),
//                                   if (history['comment'] != null)
//                                     Text(history['comment']),
//                                   Text(
//                                     history['changedAt'] ?? '',
//                                     style: TextStyle(
//                                         fontSize: 12, color: Colors.grey[600]),
//                                   ),
//                                 ],
//                               ),
//                             ))
//                         .toList(),
//                   ]),

//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSection(String title, List<Widget> children) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: const TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 12),
//         ...children,
//         const SizedBox(height: 20),
//       ],
//     );
//   }

//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 120,
//             child: Text(
//               '$label:',
//               style: TextStyle(
//                 fontWeight: FontWeight.w500,
//                 color: Colors.grey[700],
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: const TextStyle(fontSize: 16),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
