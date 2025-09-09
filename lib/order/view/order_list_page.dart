import 'package:aartisau/core/constants/color.dart';
import 'package:aartisau/order/models/order_model.dart';
import 'package:aartisau/order/provider/order_provider.dart';
import 'package:aartisau/order/view/order_details_page.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<OrderProvider>(context, listen: false).fetchUserOrders());
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OrderProvider>(context);
    final orders = provider.userOrders;

    return Scaffold(
        backgroundColor: AartisauColors.background,
        appBar: AppBar(
          backgroundColor: AartisauColors.buttonColor,
          elevation: 0.5,
          title: const Text(
            'My Orders',
            style: TextStyle(
              color: AartisauColors.brandWhite,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true
        ),
        body: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : orders.isEmpty
                ? const Center(child: Text("No orders found."))
                : RefreshIndicator(
                    onRefresh: () async {
                      await Provider.of<OrderProvider>(context, listen: false)
                          .fetchUserOrders();
                    },
                    child: ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        120 + MediaQuery.of(context).padding.bottom,
                      ),
                      itemCount: orders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return _OrderCard(order: order);
                      },
                    ),
                  ),
      );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final user = order.userInfo;
    final address = order.shippingAddress?.snapshot;
    final payment = order.payment;
    final orderDate =
        order.timeline.isNotEmpty ? order.timeline.first.timestamp : null;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailScreen(orderId: order.id),
          ),
        );
      },
      child: IntrinsicHeight(
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            decoration: BoxDecoration(
              color: _statusColor(order.orderStatus),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
          ),
          const SizedBox(width: 0),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AartisauColors.brandWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AartisauColors.borderGrey),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          order.orderId,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AartisauColors.brandBlack,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor(order.orderStatus).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _statusColor(order.orderStatus)),
                        ),
                        child: Text(
                          order.orderStatus.replaceAll('_', ' ').toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _statusColor(order.orderStatus),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
            /// Item list
            ...order.orderItems.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AartisauColors.blackText,
                          ),
                        ),
                      ),
                      Text(
                        "x${item.quantity}",
                        style: const TextStyle(
                          fontSize: 14,
                          color: AartisauColors.blackText,
                        ),
                      ),
                    ],
                  ),
                )),

            const SizedBox(height: 8),

            /// Order Date
            if (orderDate != null)
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 14, color: AartisauColors.greyText),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('dd MMM yyyy, hh:mm a').format(orderDate.toLocal()),
                    style: const TextStyle(fontSize: 13, color: AartisauColors.greyText),
                  ),
                ],
              ),

            /// Order Status
            const SizedBox(height: 6),
            // status chip already shown in header

            /// User Info
            if (user != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 14, color: AartisauColors.greyText),
                  const SizedBox(width: 6),
                  Text(user.name, style: const TextStyle(fontSize: 13, color: AartisauColors.greyText)),
                  const SizedBox(width: 12),
                  const Icon(Icons.phone_outlined, size: 14, color: AartisauColors.greyText),
                  const SizedBox(width: 6),
                  Text(user.phone, style: const TextStyle(fontSize: 13, color: AartisauColors.greyText)),
                ],
              ),
            ],

            /// Shipping Address
            if (address != null) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: AartisauColors.greyText),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      "${address.street}, ${address.city}, ${address.state} - ${address.pincode}",
                      style: const TextStyle(fontSize: 13, color: AartisauColors.greyText),
                    ),
                  ),
                ],
              ),
            ],

            /// Payment Info
            if (payment != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.payment_outlined, size: 14, color: AartisauColors.greyText),
                  const SizedBox(width: 6),
                  Text("${payment.method} (${payment.status})", style: const TextStyle(fontSize: 13, color: AartisauColors.greyText)),
                ],
              ),
            ],

            const SizedBox(height: 12),

            const Divider(color: AartisauColors.borderGrey),

            /// Total
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AartisauColors.buttonColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: AartisauColors.brandBlack,
                    ),
                  ),
                  Text(
                    "₹${order.pricing.totalAmount.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AartisauColors.buttonColor,
                    ),
                  ),
                ],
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

Color _statusColor(String status) {
  final normalized = status.toLowerCase();
  if (normalized.contains('delivered') || normalized.contains('completed')) {
    return Colors.green;
  }
  if (normalized.contains('shipp') || normalized.contains('out_for')) {
    return Colors.orange;
  }
  if (normalized.contains('cancel')) {
    return Colors.red;
  }
  return AartisauColors.buttonColor;
}
