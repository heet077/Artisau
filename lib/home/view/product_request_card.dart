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
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 360;
        const double cardHeight = 100; // consistent height for image and details (non-narrow)

        final Widget image = ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: isNarrow
              ? AspectRatio(
                  aspectRatio: 1.6, // wider banner-like image on small screens
                  child: Image.network(
                    item.images.first.url,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade300,
                      alignment: Alignment.center,
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                )
              : Image.network(
                  item.images.first.url,
                  height: cardHeight,
                  width: cardHeight,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: cardHeight,
                    width: cardHeight,
                    color: Colors.grey.shade300,
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
        );

        final Widget details = Container(
          padding: const EdgeInsets.all(8),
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
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontSize: isNarrow ? 14 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: isNarrow ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: ProductCardHelper.getStatusColor(item.status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.status.asString,
                      style: TextStyle(color: Colors.white, fontSize: isNarrow ? 9 : 9),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 2),
              if (isNarrow)
                Text(
                  item.description,
                  style: TextStyle(fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )
              else
                Flexible(
                  child: Text(
                    item.description,
                    style: const TextStyle(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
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
                                  imagePaths: item.images.map((e) => e.url).toList(),
                                  requestId: item.id!,
                                ),
                              ),
                            ),
                          ),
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
                      ],
                    ),
                  ),
                  if (_hasEstimate(item))
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          "₹${item.estimateAmount ?? '0.00'}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isNarrow ? 14 : 15,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );

        if (isNarrow) {
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                image,
                const SizedBox(height: 12),
                details,
              ],
            ),
          );
        }

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              image,
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: cardHeight,
                  child: details,
                ),
              ),
            ],
          ),
        );
      },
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
