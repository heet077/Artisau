import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// duplicate removed
import 'package:aartisau/product/provider/product_provider.dart';
import 'package:aartisau/product/models/product_request_model.dart';
import 'package:aartisau/enums/request_status.dart';
import 'package:provider/provider.dart';
import 'package:aartisau/core/constants/color.dart';
import '../provider/order_provider.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    final provider = Provider.of<OrderProvider>(context, listen: false);
    provider.fetchOrderDetails(widget.orderId);
    provider.trackOrder(widget.orderId);
  }

  double _getOrderProgress(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 0.15;
      case 'confirmed':
        return 0.30;
      case 'in_production':
        return 0.50;
      case 'ready_for_shipping':
        return 0.65;
      case 'shipped':
        return 0.85;
      case 'delivered':
        return 1.0;
      case 'cancelled':
        return 1.0;
      default:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        final provider = Provider.of<OrderProvider>(context, listen: false);
        provider.fetchOrderDetails(widget.orderId);
        provider.trackOrder(widget.orderId);
      },
      child: Scaffold(
        backgroundColor: AartisauColors.background,
        appBar: AppBar(
          backgroundColor: AartisauColors.buttonColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Order Details',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          centerTitle: true,
        ),
        body: Consumer<OrderProvider>(
          builder: (context, provider, child) {
            final order = provider.selectedOrder;
            // final tracking = provider.trackingDetails; // reserved for future use

            if (order == null) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.purple),
                ),
              );
            }

            final progress = _getOrderProgress(order.orderStatus);
            final progressPercentage = (progress * 100).toInt();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Summary Section
                  _buildInfoRow('Order ID', order.orderId),
                  const SizedBox(height: 16),
                  _buildInfoRow(
                      'Date',
                      DateFormat('dd MMM yyyy, hh:mm a').format(
                          (order.timeline.isNotEmpty
                                  ? order.timeline.first.timestamp
                                  : DateTime.now())
                              .toLocal())),
                  const SizedBox(height: 16),
                  _buildInfoRow('Items', order.orderItems.length.toString()),
                  const SizedBox(height: 16),
                  _buildInfoRow('Total',
                      '₹${order.pricing.totalAmount.toStringAsFixed(2)}'),

                  const SizedBox(height: 40),

                  // Order Status Section
                  const Text(
                    'Order Status',
                    style: TextStyle(
                      color: AartisauColors.brandBlack,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(),
                      Text(
                        '$progressPercentage%',
                        style: const TextStyle(
                          color: AartisauColors.blackText,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Progress Bar
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: AartisauColors.borderGrey,
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: order.orderStatus == 'cancelled'
                              ? Colors.red
                              : AartisauColors.buttonColor,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                  order.orderStatus == 'cancelled'
                      ? const Text(
                          'Order Cancelled',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      : Text(
                          order.orderStatus.toUpperCase(),
                          style: const TextStyle(
                            color: AartisauColors.blackText,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                  if (order.delivery?.estimatedDeliveryDate != null)
                    Text(
                      'Estimated Delivery: ${order.delivery!.estimatedDeliveryDate!.toLocal()}',
                      style: TextStyle(
                        color: AartisauColors.greyText,
                        fontSize: 14,
                      ),
                    ),

                  const SizedBox(height: 40),

                  // Order Items Section
                  ...order.orderItems.asMap().entries.map((entry) {
                    final item = entry.value;
                    // Try to resolve an image URL for the item. Prefer item.imageUrl; otherwise
                    // look up the related product request's first image if available.
                    String? resolvedImageUrl = item.imageUrl;
                    if ((resolvedImageUrl == null || resolvedImageUrl.isEmpty) && order.productRequest != null) {
                      try {
                        final productProvider = Provider.of<ProductProvider>(context, listen: false);
                        final List<ProductRequest> requests = productProvider.userRequests;
                        final matched = requests.firstWhere((r) => r.id == order.productRequest, orElse: () => ProductRequest(
                          id: null,
                          requestId: null,
                          user: null,
                          title: '',
                          description: '',
                          category: '',
                          specifications: Specification(dimensions: null, material: null, color: null, weight: null, customRequirements: null),
                          budget: const {},
                          deadline: '',
                          priority: '',
                          tags: const [],
                          images: const [],
                          status: RequestStatus.pending,
                        ));
                        if (matched.images.isNotEmpty) {
                          resolvedImageUrl = matched.images.first.url;
                        }
                      } catch (_) {}
                    }
                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      child: Row(
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: resolvedImageUrl != null && resolvedImageUrl.isNotEmpty
                                  ? Image.network(
                                      resolvedImageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.shopping_bag_outlined,
                                        color: Colors.grey,
                                        size: 32,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.shopping_bag_outlined,
                                      color: Colors.grey,
                                      size: 32,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    color: AartisauColors.brandBlack,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.description,
                                  style: TextStyle(
                                    color: AartisauColors.greyText,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Quantity: ${item.quantity}',
                                  style: TextStyle(
                                    color: AartisauColors.greyText,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 30),

                  // Shipping Information Section
                  const Text(
                    'Shipping Information',
                    style: TextStyle(
                      color: AartisauColors.brandBlack,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Wrap long address to prevent overflow
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delivery Address',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          order.shippingAddress != null
                              ? '${order.shippingAddress!.snapshot.street}, ${order.shippingAddress!.snapshot.city}, ${order.shippingAddress!.snapshot.state} - ${order.shippingAddress!.snapshot.pincode}'
                              : 'Address not available',
                          style: const TextStyle(
                            color: AartisauColors.blackText,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 20),

                  // if (tracking != null && tracking.trackingNumber != null)
                  //   _buildInfoRow('Tracking Number', tracking.trackingNumber!)
                  // else
                  //   _buildInfoRow('Tracking Number', '1Z12345E6789012345'),

                  const SizedBox(height: 40),

                  // Support Section
                  const Text(
                    'Support',
                    style: TextStyle(
                      color: AartisauColors.brandBlack,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildSupportOption('Contact Customer Service'),
                  const SizedBox(height: 16),
                  _buildSupportOption('View FAQs'),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AartisauColors.greyText,
            fontSize: 16,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AartisauColors.brandBlack,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSupportOption(String title) {
    return GestureDetector(
      onTap: () {
        // Handle support option tap
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening $title...'),
            backgroundColor: const Color(0xFF8B5CF6),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
