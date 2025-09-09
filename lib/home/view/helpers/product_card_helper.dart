// product_card_helper.dart
import 'package:aartisau/enums/request_status.dart';
import 'package:aartisau/product/models/product_request_model.dart';
import 'package:flutter/material.dart';

class ProductCardHelper {
  // Status color mapping with improved color palette
  static Color getStatusColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.underReview:
        return const Color(0xFF077FCE); // Modern blue
      case RequestStatus.draft:
        return const Color(0xFF9E9E9E); // Neutral grey
      case RequestStatus.accepted:
        return const Color(0xFF4CAF50); // Success green
      case RequestStatus.pending:
        return const Color(0xFFFF9800); // Warm orange
      case RequestStatus.estimateProvided:
        return const Color(0xFF077FCE); // Modern blue
      case RequestStatus.rejected:
        return const Color(0xFFF44336); // Error red
      case RequestStatus.cancelled:
        return const Color(0xFF607D8B); // Blue grey
      default:
        return const Color(0xFFBDBDBD);
    }
  }

  // Status icon mapping
  static IconData getStatusIcon(RequestStatus status) {
    switch (status) {
      case RequestStatus.underReview:
        return Icons.pending_actions;
      case RequestStatus.draft:
        return Icons.edit_note;
      case RequestStatus.accepted:
        return Icons.check_circle;
      case RequestStatus.pending:
        return Icons.schedule;
      case RequestStatus.estimateProvided:
        return Icons.receipt_long;
      case RequestStatus.rejected:
        return Icons.cancel;
      case RequestStatus.cancelled:
        return Icons.block;
      default:
        return Icons.info_outline;
    }
  }

  // Priority color mapping with softer tones
  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFE57373); // Soft red
      case 'medium':
        return const Color(0xFFFFB74D); // Soft orange
      case 'low':
        return const Color(0xFF81C784); // Soft green
      default:
        return const Color(0xFF90A4AE); // Blue grey
    }
  }

  // Get priority background color (lighter variant)
  static Color getPriorityBackgroundColor(String priority) {
    return getPriorityColor(priority).withOpacity(0.1);
  }

  // Get priority border color
  static Color getPriorityBorderColor(String priority) {
    return getPriorityColor(priority).withOpacity(0.3);
  }

  // Placeholder image color and icon based on category
  static Map<String, dynamic> getPlaceholderDetails(
      String title, String category) {
    final lowerTitle = title.toLowerCase();
    final lowerCategory = category.toLowerCase();

    // Check title first, then category
    if (lowerTitle.contains('chair') || lowerCategory.contains('seating')) {
      return {
        'color': const Color(0xFFFFF3E0), // Light orange
        'icon': Icons.chair_outlined,
        'iconColor': const Color(0xFFFF8F00),
      };
    } else if (lowerTitle.contains('table') ||
        lowerCategory.contains('table')) {
      return {
        'color': const Color(0xFFF3E5F5), // Light purple
        'icon': Icons.table_restaurant_outlined,
        'iconColor': const Color(0xFF7B1FA2),
      };
    } else if (lowerTitle.contains('sofa') ||
        lowerTitle.contains('couch') ||
        lowerCategory.contains('furniture')) {
      return {
        'color': const Color(0xFFE8F5E8), // Light green
        'icon': Icons.weekend_outlined,
        'iconColor': const Color(0xFF2E7D32),
      };
    } else if (lowerCategory.contains('decor') ||
        lowerCategory.contains('decoration')) {
      return {
        'color': const Color(0xFFFCE4EC), // Light pink
        'icon': Icons.palette_outlined,
        'iconColor': const Color(0xFFC2185B),
      };
    } else if (lowerCategory.contains('lighting')) {
      return {
        'color': const Color(0xFFFFF8E1), // Light yellow
        'icon': Icons.lightbulb_outline,
        'iconColor': const Color(0xFFF57F17),
      };
    } else {
      return {
        'color': const Color(0xFFF5F5F5), // Light grey
        'icon': Icons.category_outlined,
        'iconColor': const Color(0xFF616161),
      };
    }
  }

  // Format status text for display
  static String formatStatusText(RequestStatus status) {
    return status
        .toString()
        .split('.')
        .last
        .replaceAllMapped(
          RegExp(r'([A-Z])'),
          (match) => ' ${match.group(0)}',
        )
        .trim()
        .toUpperCase();
  }

  // Check if item has estimate
  static bool hasEstimate(ProductRequest item) {
    return item.status.asString == "estimate_provided" ||
        item.status == RequestStatus.estimateProvided;
  }

  // Get card shadow
  static List<BoxShadow> getCardShadow() {
    return [
      BoxShadow(
        color: Colors.black.withOpacity(0.04),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
      BoxShadow(
        color: Colors.black.withOpacity(0.08),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];
  }

  // Modern color palette
}

class ModernColors {
  static const Color primaryBackground = Color(0xFFFFFFFF);
  static const Color secondaryBackground = Color(0xFFF8FAFC);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
}
