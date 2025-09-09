class OrderModel {
  final String id;
  final String orderId;
  final String orderStatus;
  final List<OrderTimeline> timeline;
  final List<OrderItem> orderItems;
  final Pricing pricing;
  final Delivery? delivery;
  final String? cancellationReason;
  final String? productRequest; // to help resolve images

  // new optional fields
  final UserInfo? userInfo;
  final ShippingAddress? shippingAddress;
  final Payment? payment;

  OrderModel({
    required this.id,
    required this.orderId,
    required this.orderStatus,
    required this.timeline,
    required this.orderItems,
    required this.pricing,
    this.delivery,
    this.cancellationReason,
    this.userInfo,
    this.shippingAddress,
    this.payment,
    this.productRequest,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['_id'],
      orderId: json['orderId'] ??
          'ORD-${json['_id'].substring(json['_id'].length - 8).toUpperCase()}',
      orderStatus: json['orderStatus'],
      timeline: (json['timeline'] as List)
          .map((e) => OrderTimeline.fromJson(e))
          .toList(),
      orderItems: (json['orderItems'] as List)
          .map((e) => OrderItem.fromJson(e))
          .toList(),
      pricing: Pricing.fromJson(json['pricing']),
      delivery:
          json['delivery'] != null ? Delivery.fromJson(json['delivery']) : null,
      cancellationReason: json['cancellationReason'],
      userInfo:
          json['userInfo'] != null ? UserInfo.fromJson(json['userInfo']) : null,
      shippingAddress: json['shippingAddress'] != null
          ? ShippingAddress.fromJson(json['shippingAddress'])
          : null,
      payment:
          json['payment'] != null ? Payment.fromJson(json['payment']) : null,
      productRequest: json['productRequest'],
    );
  }
}

class UserInfo {
  final String name;
  final String phone;
  final String email;

  UserInfo({
    required this.name,
    required this.phone,
    required this.email,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
    );
  }
}

class ShippingSnapshot {
  final String street;
  final String city;
  final String state;
  final String pincode;

  ShippingSnapshot({
    required this.street,
    required this.city,
    required this.state,
    required this.pincode,
  });

  factory ShippingSnapshot.fromJson(Map<String, dynamic> json) {
    return ShippingSnapshot(
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
    );
  }
}

class ShippingAddress {
  final ShippingSnapshot snapshot;
  final String addressId;

  ShippingAddress({
    required this.snapshot,
    required this.addressId,
  });

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    return ShippingAddress(
      snapshot: ShippingSnapshot.fromJson(json['snapshot']),
      addressId: json['addressId'] ?? '',
    );
  }
}

class Payment {
  final String method;
  final String status;
  final DateTime? paidAt;

  Payment({
    required this.method,
    required this.status,
    this.paidAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      method: json['method'] ?? '',
      status: json['status'] ?? '',
      paidAt: json['paidAt'] != null ? DateTime.tryParse(json['paidAt']) : null,
    );
  }
}

class OrderTimeline {
  final String status;
  final String? note;
  final DateTime timestamp;

  OrderTimeline({
    required this.status,
    required this.timestamp,
    this.note,
  });

  factory OrderTimeline.fromJson(Map<String, dynamic> json) {
    return OrderTimeline(
      status: json['status'],
      note: json['note'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class OrderItem {
  final String name;
  final String description;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? imageUrl;

  OrderItem({
    required this.name,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.imageUrl,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      quantity: json['quantity'] ?? 1,
      unitPrice: (json['unitPrice'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'] ?? json['image'] ?? json['thumbnail'] ?? null,
    );
  }
}

class Pricing {
  final double subtotal;
  final double taxRate;
  final double taxAmount;
  final double discount;
  final double shippingCharges;
  final double totalAmount;

  Pricing({
    required this.subtotal,
    required this.taxRate,
    required this.taxAmount,
    required this.discount,
    required this.shippingCharges,
    required this.totalAmount,
  });

  factory Pricing.fromJson(Map<String, dynamic> json) {
    return Pricing(
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      taxRate: (json['taxRate'] ?? 0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      shippingCharges: (json['shippingCharges'] ?? 0).toDouble(),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
    );
  }
}

class Delivery {
  final DateTime? estimatedDeliveryDate;
  final DateTime? actualDeliveryDate;
  final String? trackingNumber;
  final String? courier;

  Delivery({
    this.estimatedDeliveryDate,
    this.actualDeliveryDate,
    this.trackingNumber,
    this.courier,
  });

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      estimatedDeliveryDate: json['estimatedDeliveryDate'] != null
          ? DateTime.tryParse(json['estimatedDeliveryDate'])
          : null,
      actualDeliveryDate: json['actualDeliveryDate'] != null
          ? DateTime.tryParse(json['actualDeliveryDate'])
          : null,
      trackingNumber: json['trackingNumber'],
      courier: json['courier'],
    );
  }
}
