import 'package:aartisau/chat/view/chat_screen.dart';
import 'package:aartisau/enums/request_status.dart';
import 'package:aartisau/home/view/helpers/product_card_helper.dart';
import 'package:aartisau/home/view/update_product_request_screen.dart';
import 'package:aartisau/product/models/product_request_model.dart';
import 'package:flutter/material.dart';

class ProductRequestCard extends StatelessWidget {
  final ProductRequest item;

  const ProductRequestCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Row(
        children: [
          // Product Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              item.images.first.url,
              height: 120,
              width: 120,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),

          // Details
          Expanded(
            child: Container(
              height: 120,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    offset: const Offset(0, 4),
                    blurRadius: 4,
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Title & Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: ProductCardHelper.getStatusColor(item.status),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item.status.asString,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ],
                  ),

                  // Description
                  Text(
                    item.description,
                    style: const TextStyle(fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Actions Row
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      // Edit Button
                      if (item.id != null)
                        _actionButton(
                          icon: Icons.edit,
                          label: "Edit",
                          color: Colors.blue,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UpdateProductRequestScreen(
                                request: item,
                                imagePaths:
                                    item.images.map((e) => e.url).toList(),
                                requestId: item.id!,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(width: 12),

                      // Chat Button (if chatId available)
                      if (item.chatId != null)
                        _actionButton(
                          icon: Icons.chat_bubble_outline,
                          label: "Chat",
                          color: Colors.green,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(
                                chatId: item.chatId!,
                                chatTitle: item.title,
                              ),
                            ),
                          ),
                        ),
                      const Spacer(),

                      // Price (responsive: scales down to avoid overflow)
                      if (_hasEstimate(item))
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              "₹${item.estimateAmount ?? '0.00'}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.green,
                              ),
                            ),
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
    );
  }

  static bool _hasEstimate(ProductRequest item) =>
      item.status == RequestStatus.estimateProvided ||
      item.status.asString == "estimate_provided";

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
