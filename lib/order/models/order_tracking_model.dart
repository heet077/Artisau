class OrderTracking {
  final String orderId;
  final String currentStatus;
  final List<TimelineEntry> timeline;
  final Delivery? delivery;

  OrderTracking({
    required this.orderId,
    required this.currentStatus,
    required this.timeline,
    this.delivery,
  });

  factory OrderTracking.fromJson(Map<String, dynamic> json) {
    return OrderTracking(
      orderId: json['orderId'],
      currentStatus: json['currentStatus'],
      timeline: (json['timeline'] as List)
          .map((e) => TimelineEntry.fromJson(e))
          .toList(),
      delivery: json['delivery'] != null && json['delivery'].isNotEmpty
          ? Delivery.fromJson(json['delivery'])
          : null,
    );
  }
}

class TimelineEntry {
  final String status;
  final String timestamp;
  final String? note;
  final String? updatedBy;
  final String id;

  TimelineEntry({
    required this.status,
    required this.timestamp,
    this.note,
    this.updatedBy,
    required this.id,
  });

  factory TimelineEntry.fromJson(Map<String, dynamic> json) {
    return TimelineEntry(
      status: json['status'],
      timestamp: json['timestamp'],
      note: json['note'],
      updatedBy: json['updatedBy'],
      id: json['_id'],
    );
  }
}

class Delivery {
  // Add delivery fields if available
  Delivery();

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery();
  }
}
