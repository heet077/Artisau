import 'package:aartisau/enums/request_status.dart';

// Helper function to safely parse RequestStatus
RequestStatus _parseStatus(dynamic statusValue) {
  try {
    if (statusValue is String) {
      return statusValue.toRequestStatus;
    }
    return RequestStatus.pending; // Default fallback
  } catch (e) {
    print('Error parsing status: $statusValue, error: $e');
    return RequestStatus.pending; // Default fallback
  }
}

class Estimate {
  final String? id;
  final double materialCost;
  final double laborCost;
  final List<dynamic> additionalCosts;
  final double subtotal;
  final double taxRate;
  final double taxAmount;
  final double totalAmount;
  final String currency;
  final String? estimatedDelivery;
  final String? validUntil;
  final RequestStatus status;
  final String? terms;
  final String? notes;
  final List<dynamic> attachments;
  final List<dynamic> revisions;
  final String? createdAt;
  final String? updatedAt;

  Estimate({
    this.id,
    required this.materialCost,
    required this.laborCost,
    required this.additionalCosts,
    required this.subtotal,
    required this.taxRate,
    required this.taxAmount,
    required this.totalAmount,
    required this.currency,
    this.estimatedDelivery,
    this.validUntil,
    required this.status,
    this.terms,
    this.notes,
    required this.attachments,
    required this.revisions,
    this.createdAt,
    this.updatedAt,
  });

  factory Estimate.fromJson(Map<String, dynamic> json) {
    return Estimate(
      id: json['_id'] ?? json['id'],
      materialCost: (json['materialCost'] ?? 0).toDouble(),
      laborCost: (json['laborCost'] ?? 0).toDouble(),
      additionalCosts: json['additionalCosts'] ?? [],
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      taxRate: (json['taxRate'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      currency: json['currency'] ?? '',
      estimatedDelivery: json['estimatedDelivery'],
      validUntil: json['validUntil'],
      status: _parseStatus(json['status']),
      terms: json['terms'],
      notes: json['notes'],
      attachments: json['attachments'] ?? [],
      revisions: json['revisions'] ?? [],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'materialCost': materialCost,
      'laborCost': laborCost,
      'additionalCosts': additionalCosts,
      'subtotal': subtotal,
      'taxRate': taxRate,
      'taxAmount': taxAmount,
      'totalAmount': totalAmount,
      'currency': currency,
      'estimatedDelivery': estimatedDelivery,
      'validUntil': validUntil,
      'status': status,
      'terms': terms,
      'notes': notes,
      'attachments': attachments,
      'revisions': revisions,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class ProductRequest {
  final String? id;
  final String? requestId;
  final String? user;
  final String title;
  final String description;
  final String category;
  final Specification specifications;
  final Map<String, dynamic> budget;
  final String deadline;
  final String priority;
  final List<String> tags;
  final List<ProductImage> images;
  final RequestStatus status;
  final String? notes;
  final String? adminNotes;
  final List<StatusHistory> statusHistory;
  final String? createdAt;
  final String? updatedAt;
  final String? estimateId;
  final String? assignedTo;
  final String? chatId;
  final double? estimateAmount; // Added
  final int? quantity;

  ProductRequest({
    this.id,
    this.requestId,
    this.user,
    required this.title,
    required this.description,
    required this.category,
    required this.specifications,
    required this.budget,
    required this.deadline,
    required this.priority,
    required this.tags,
    required this.images,
    required this.status,
    this.notes,
    this.adminNotes,
    this.statusHistory = const [],
    this.createdAt,
    this.updatedAt,
    this.estimateId,
    this.assignedTo,
    this.chatId,
    this.estimateAmount,
    this.quantity,
  });

  factory ProductRequest.fromJson(Map<String, dynamic> json) {
    List<String> parsedTags = [];
    if (json['tags'] != null) {
      for (var tag in json['tags']) {
        if (tag is String && tag.startsWith('[') && tag.endsWith(']')) {
          try {
            parsedTags.addAll(
              tag
                  .substring(1, tag.length - 1)
                  .split(',')
                  .map((e) => e.replaceAll('"', '').trim()),
            );
          } catch (_) {
            parsedTags.add(tag);
          }
        } else {
          parsedTags.add(tag.toString());
        }
      }
    }

    List<ProductImage> parsedImages = [];
    if (json['images'] != null) {
      parsedImages = List<Map<String, dynamic>>.from(json['images'])
          .map((img) => ProductImage.fromJson(img))
          .toList();
    }

    return ProductRequest(
      id: json['_id'] ?? json['id'],
      requestId: json['requestId'],
      user: json['user'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      specifications: Specification.fromJson(json['specifications'] ?? {}),
      budget: Map<String, dynamic>.from(json['budget'] ?? {}),
      deadline: json['deadline'] ?? '',
      priority: json['priority'] ?? '',
      tags: parsedTags,
      images: parsedImages,
      status: _parseStatus(json['status']),
      notes: json['notes'],
      adminNotes: json['adminNotes'],
      statusHistory: (json['statusHistory'] as List<dynamic>?)
              ?.map((e) => StatusHistory.fromJson(e))
              .toList() ??
          [],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      estimateId: json['estimateId'] is Map<String, dynamic>
          ? json['estimateId']['_id']
          : json['estimateId'],
      assignedTo: json['assignedTo'],
      chatId: json['chatId'],
      estimateAmount: json.containsKey('estimateAmount')
          ? json['estimateAmount'].toDouble()
          : null,
      quantity: json['quantity'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'requestId': requestId,
      'user': user,
      'title': title,
      'description': description,
      'category': category,
      'specifications': specifications,
      'budget': budget,
      'deadline': deadline,
      'priority': priority,
      'tags': tags,
      'images': images.map((e) => e.toJson()).toList(),
      'status': status,
      'notes': notes,
      'adminNotes': adminNotes,
      'statusHistory': statusHistory.map((e) => e.toJson()).toList(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'estimateId': estimateId,
      'assignedTo': assignedTo,
      'chatId': chatId,
      'estimateAmount': estimateAmount,
      'quantity': quantity,
    };
  }
}

class StatusHistory {
  final String status;
  final String changedAt;
  final String? id;

  StatusHistory({
    required this.status,
    required this.changedAt,
    this.id,
  });

  factory StatusHistory.fromJson(Map<String, dynamic> json) {
    return StatusHistory(
      status: json['status'] ?? '',
      changedAt: json['changedAt'] ?? '',
      id: json['_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'changedAt': changedAt,
      '_id': id,
    };
  }
}

class ProductImage {
  final String url;
  final String publicId;
  final String? id;

  ProductImage({
    required this.url,
    required this.publicId,
    this.id,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      url: json['url'] ?? '',
      publicId: json['publicId'] ?? '',
      id: json['_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'publicId': publicId,
      '_id': id,
    };
  }
}

class Specification {
  final Dimensions? dimensions;
  final String? material;
  final String? color;
  final double? weight;
  final String? customRequirements;

  Specification({
    this.dimensions,
    this.material,
    this.color,
    this.weight,
    this.customRequirements,
  });

  factory Specification.fromJson(Map<String, dynamic> json) {
    return Specification(
      dimensions: Dimensions.fromJson(json['dimensions'] ?? {}),
      material: json['material'] ?? '',
      color: json['color'] ?? '',
      weight: (json['weight'] ?? 0).toDouble(),
      customRequirements: json['customRequirements'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dimensions': dimensions?.toJson(),
      'material': material,
      'color': color,
      'weight': weight,
      'customRequirements': customRequirements,
    };
  }
}

class Dimensions {
  final double length;
  final double width;
  final double height;
  final String unit;

  Dimensions({
    required this.length,
    required this.width,
    required this.height,
    this.unit = 'cm',
  });

  factory Dimensions.fromJson(Map<String, dynamic> json) {
    return Dimensions(
      length: (json['length'] ?? 0).toDouble(),
      width: (json['width'] ?? 0).toDouble(),
      height: (json['height'] ?? 0).toDouble(),
      unit: json['unit'] ?? 'cm',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'length': length,
      'width': width,
      'height': height,
      'unit': unit,
    };
  }
}
